// PreCommitHook: блокирует коммиты с паролями, токенами, логинами, API-ключами.
// Правило: логины/пароли/токены НИКОГДА не в Git/GitHub — только в файл секретов вне репозитория.
//
// Анти-ложные срабатывания (проверено 29.09.2026):
//  - значение короче 8 символов не считается секретом;
//  - плейсхолдеры (... , ***, changeme, <...>, your_*) пропускаются;
//  - в .md совпадение внутри кавычек-кодовых (`` ` ``) считается примером документации
//    и пропускается: реальный секрет в документации так не оформляют;
//  - список исключений — файл pre-commit.allow.txt в корне репозитория
//    (строка = путь или префикс с '*' на конце; '#' и пустые строки игнорируются).
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Text.RegularExpressions;

namespace PreCommitHook
{
    class Program
    {
        const int MIN_VALUE_LEN = 8;      // короче — не секрет
        const string ALLOW_FILE = "pre-commit.allow.txt";

        // Паттерны секретов (регистронезависимые). Группа 1 — значение.
        static readonly Regex[] BlockPatterns = new[]
        {
            // ключ может закрываться кавычкой/скобкой: password = "…", ["password"] = "…", 'пароль': '…'
            new Regex("(?i)(?:password|пароль|passwd|pwd)\\s*[\"'\\]]*\\s*[=:]\\s*[\"']([^\"']{" + MIN_VALUE_LEN + ",})[\"']", RegexOptions.Compiled),
            new Regex("(?i)password_encrypted\\s*[:=]\\s*\"", RegexOptions.Compiled),
            new Regex("(?i)(?:api[_-]?key|api[_-]?token|access[_-]?token|token|bearer_token)\\s*[\"'\\]]*\\s*[=:]\\s*[\"']([^\"']{" + MIN_VALUE_LEN + ",})[\"']", RegexOptions.Compiled),
            new Regex("(?i)(?:secret[_-]?key|client[_-]?secret|client[_-]?id)\\s*[\"'\\]]*\\s*[=:]\\s*[\"']([^\"']{" + MIN_VALUE_LEN + ",})[\"']", RegexOptions.Compiled),
            new Regex("(?i)(?:login|логин|user_?name|учётн?ая[_ ]запись)\\s*[\"'\\]]*\\s*[=:]\\s*[\"']([^\"']{" + MIN_VALUE_LEN + ",})[\"']", RegexOptions.Compiled),
            // длинная «случайная» строка в кавычках
            new Regex("[\"']([A-Za-z0-9_\\-]{50,})[\"']", RegexOptions.Compiled),
            // заголовок авторизации
            new Regex("Bearer\\s+([A-Za-z0-9._-]{16,})", RegexOptions.Compiled),
        };

        static readonly HashSet<string> Placeholders = new(StringComparer.OrdinalIgnoreCase)
        {
            "changeme", "change_me", "redacted", "example", "sample", "dummy", "test",
            "password", "secret", "token", "apikey", "api_key", "your_password", "yourpassword",
            "your_token", "your_api_key", "none", "null", "todo", "xxx", "x", "***", "..."
        };

        static readonly HashSet<string> SkipExt = new(StringComparer.OrdinalIgnoreCase)
        {
            ".exe", ".dll", ".db", ".bin", ".png", ".jpg", ".jpeg", ".gif", ".ico",
            ".pdf", ".zip", ".tar", ".gz", ".pdb", ".cache", ".chm", ".dbf"
        };
        static readonly HashSet<string> SkipDirs = new() { ".git", "node_modules", "__pycache__", "bin", "obj" };

        static int Main(string[] args)
        {
            var allow = LoadAllowList();
            var violations = new List<(string file, int line, string snippet)>();

            foreach (var f in GetStagedFiles())
            {
                if (!ShouldCheck(f, allow)) continue;
                foreach (var (ln, snip) in CheckFile(f))
                    violations.Add((f, ln, snip));
            }

            if (violations.Count > 0)
            {
                Console.WriteLine("\nОШИБКА: обнаружены потенциальные секреты в staged-файлах!\n");
                Console.WriteLine("Правило: логины, пароли, токены, API-ключи НИКОГДА не попадают в Git/GitHub.");
                Console.WriteLine("Значения хранятся только в файле секретов, который исключён из git.\n");
                foreach (var (file, line, snip) in violations)
                    Console.WriteLine($"  {file}:{line}: {snip}...");
                Console.WriteLine("\nКоммит отменён. Перенеси секреты в файл секретов и закоммить без них.");
                Console.WriteLine($"Если совпадение ложное — добавь путь в {ALLOW_FILE} или замени значение плейсхолдером.");
                return 1;
            }
            return 0;
        }

        static List<string> GetStagedFiles()
        {
            var proc = Process.Start(new ProcessStartInfo
            {
                FileName = "git",
                Arguments = "diff --cached --name-only --diff-filter=ACMR",
                RedirectStandardOutput = true,
                UseShellExecute = false
            })!;
            string output = proc.StandardOutput.ReadToEnd();
            proc.WaitForExit();
            var list = new List<string>();
            foreach (var line in output.Split('\n'))
            {
                var f = line.Trim().Replace('/', Path.DirectorySeparatorChar);
                if (!string.IsNullOrEmpty(f)) list.Add(f);
            }
            return list;
        }

        static List<string> LoadAllowList()
        {
            var list = new List<string>();
            try
            {
                if (!File.Exists(ALLOW_FILE)) return list;
                foreach (var raw in File.ReadAllLines(ALLOW_FILE))
                {
                    var line = raw.Trim();
                    if (line.Length == 0 || line.StartsWith("#")) continue;
                    list.Add(line.Replace('/', Path.DirectorySeparatorChar));
                }
            }
            catch { /* список исключений необязателен */ }
            return list;
        }

        /// <summary>
        /// Сопоставление пути со строкой allow-списка.
        /// Без '*'/'?' — префикс пути (как раньше). С масками — glob:
        /// '**' — любая последовательность, '*' — любые символы кроме '\', '?' — один символ.
        /// </summary>
        static bool MatchesAllow(string filepath, string pattern)
        {
            string f = filepath.Replace('/', Path.DirectorySeparatorChar);
            string p = pattern;
            if (p.IndexOf('*') < 0 && p.IndexOf('?') < 0)
                return f.StartsWith(p, StringComparison.OrdinalIgnoreCase);

            var rx = new System.Text.StringBuilder("^");
            for (int i = 0; i < p.Length; i++)
            {
                char c = p[i];
                if (c == '*')
                {
                    if (i + 1 < p.Length && p[i + 1] == '*') { rx.Append(".*"); i++; }
                    else rx.Append(@"[^\\]*");
                }
                else if (c == '?') rx.Append(@"[^\\]");
                else rx.Append(Regex.Escape(c.ToString()));
            }
            rx.Append('$');
            return Regex.IsMatch(f, rx.ToString(), RegexOptions.IgnoreCase);
        }

        static bool ShouldCheck(string filepath, List<string> allow)
        {
            foreach (var a in allow)
                if (MatchesAllow(filepath, a)) return false;
            var ext = Path.GetExtension(filepath).ToLowerInvariant();
            if (SkipExt.Contains(ext)) return false;
            var parts = filepath.Split(Path.DirectorySeparatorChar, '/');
            foreach (var p in parts) if (SkipDirs.Contains(p)) return false;
            if (filepath.Contains("local_secrets", StringComparison.OrdinalIgnoreCase)) return false;
            if (filepath.Equals(ALLOW_FILE, StringComparison.OrdinalIgnoreCase)) return false;
            return File.Exists(filepath);
        }

        static bool IsPlaceholder(string value)
        {
            if (string.IsNullOrEmpty(value)) return true;
            if (Placeholders.Contains(value.Trim())) return true;
            var v = value.Trim();
            if (v.Length > 1 && v.StartsWith("<") && v.EndsWith(">")) return true;
            if (v.StartsWith("your_", StringComparison.OrdinalIgnoreCase)) return true;
            // только точки/звёздочки/дефисы/подчёркивания/пробелы — маска, а не значение
            bool mask = true;
            foreach (var c in v)
                if (!".*-_ xX".Contains(c)) { mask = false; break; }
            return mask;
        }

        static List<(int line, string snippet)> CheckFile(string filepath)
        {
            string content;
            try { content = File.ReadAllText(filepath); }
            catch { return new List<(int, string)>(); }
            bool isDoc = string.Equals(Path.GetExtension(filepath), ".md", StringComparison.OrdinalIgnoreCase);
            var hits = new List<(int, string)>();
            foreach (var p in BlockPatterns)
                foreach (Match m in p.Matches(content))
                {
                    // значение из группы 1, если группа есть
                    string value = m.Groups.Count > 1 ? m.Groups[1].Value : m.Value;
                    if (m.Groups.Count > 1 && IsPlaceholder(value)) continue;

                    int line = 1;
                    for (int i = 0; i < m.Index; i++) if (content[i] == '\n') line++;

                    int lineStart = m.Index;
                    while (lineStart > 0 && content[lineStart - 1] != '\n') lineStart--;
                    int lineEnd = m.Index + m.Length;
                    while (lineEnd < content.Length && content[lineEnd] != '\n') lineEnd++;
                    var lineText = content.Substring(lineStart, lineEnd - lineStart);

                    // подстановки вида ${VAR} / {env:VAR} / {file:...} — не секрет
                    if (lineText.Contains("${") || lineText.Contains("{env:") || lineText.Contains("{file:")) continue;
                    // пример в документации: совпадение внутри кавычек-кодов
                    if (isDoc && lineText.IndexOf('`') >= 0 && lineText.IndexOf('`') < m.Index - lineStart) continue;

                    var snip = m.Value.Trim();
                    if (snip.Length > 40) snip = snip.Substring(0, 40);
                    hits.Add((line, snip));
                }
            return hits;
        }
    }
}
