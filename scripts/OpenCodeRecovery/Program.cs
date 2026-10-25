using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;

// OpenCodeRecovery — система восстановления рабочего состояния GUI OpenCode.
//
// Режимы:
//   capture           — сохранить ТЕКУЩИЕ конфиги как «эталонные» (known-good).
//                       Выполнять ПЕРЕД любым изменением конфигов OpenCode.
//   restore           — восстановить эталонные конфиги + перезапустить OpenCode.
//   restore --no-restart — только восстановить файлы (без перезапуска).
//   status            — сравнить текущие конфиги с эталоном.
//
// Эталон: C:\AIS\AI\Prod\scripts\OpenCodeRecovery\known-good\
class Program
{
    const string BaseDir = @"C:\AIS\AI\Prod\scripts\OpenCodeRecovery";
    static readonly string KnownGood = Path.Combine(BaseDir, "known-good");
    static readonly string Manifest = Path.Combine(KnownGood, "manifest.json");
    static readonly string LogFile = Path.Combine(KnownGood, "recovery.log");

    const string OpenCodeExe = @"C:\Users\vchaga\AppData\Local\Programs\@opencodedesktop\OpenCode.exe";
    const string CliExe = @"C:\Users\vchaga\AppData\Roaming\ai.opencode.desktop\cli\2.0.24\opencode-cli.exe";

    static readonly (string Name, string Target)[] Targets = new[]
    {
        ("opencode.global.jsonc",     Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile), @".config\opencode\opencode.jsonc")),
        ("opencode.prod.copy.jsonc",  @"C:\AIS\AI\Prod\.config\opencode\opencode.jsonc"),
        ("opencode.prod.jsonc",       @"C:\AIS\AI\Prod\opencode.jsonc"),
    };

    static int Main(string[] args)
    {
        string mode = args.Length > 0 ? args[0].ToLowerInvariant() : "restore";
        bool noRestart = args.Any(a => a.Equals("--no-restart", StringComparison.OrdinalIgnoreCase));
        try
        {
            Directory.CreateDirectory(KnownGood);
            switch (mode)
            {
                case "capture": return Capture();
                case "restore": return Restore(noRestart);
                case "status":  return Status();
                case "check":   return Check();
                default:
                    Console.WriteLine("usage: OpenCodeRecovery capture|restore|status [--no-restart]");
                    return 3;
            }
        }
        catch (Exception ex)
        {
            Log("FATAL: " + ex);
            Console.WriteLine("ОШИБКА: " + ex.Message);
            Console.WriteLine("Нажмите Enter...");
            Console.ReadLine();
            return 1;
        }
    }

    static int Capture()
    {
        var sb = new StringBuilder();
        sb.AppendLine("{\n  \"captured\": \"" + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + "\",\n  \"files\": [");
        var items = new List<string>();
        foreach (var (name, target) in Targets)
        {
            if (!File.Exists(target)) { Console.WriteLine("пропуск (нет файла): " + target); continue; }
            string content = File.ReadAllText(target);
            if (!IsValidJsonc(content, out string err)) { Console.WriteLine("ВНИМАНИЕ: текущий конфиг невалиден (" + err + "): " + target); }
            string dst = Path.Combine(KnownGood, name);
            File.WriteAllText(dst, content, new UTF8Encoding(false)); // UTF-8 без BOM (Bug-044)
            string hash = Sha256(content);
            items.Add("    { \"name\": \"" + Esc(name) + "\", \"target\": \"" + Esc(target) + "\", \"sha256\": \"" + hash + "\" }");
            Console.WriteLine("эталон сохранён: " + name + "  <=  " + target);
        }
        sb.AppendLine(string.Join(",\n", items));
        sb.AppendLine("  ]\n}");
        File.WriteAllText(Manifest, sb.ToString(), new UTF8Encoding(false));
        Log("CAPTURE ok, files=" + items.Count);
        Console.WriteLine("Готово. Эталон обновлён: " + KnownGood);
        return 0;
    }

    static int Restore(bool noRestart)
    {
        if (!File.Exists(Manifest)) { Console.WriteLine("Нет эталона (manifest.json). Сначала выполните capture."); Pause(); return 2; }
        var entries = ReadManifest();
        // 1) Сначала проверяем ВСЕ эталонные файлы — если хоть один невалиден, ничего не пишем.
        foreach (var e in entries)
        {
            string src = Path.Combine(KnownGood, e.Name);
            if (!File.Exists(src)) { Console.WriteLine("Нет эталонного файла: " + src); Pause(); return 2; }
            string content = File.ReadAllText(src);
            if (!IsValidJsonc(content, out string err)) { Console.WriteLine("Эталон НЕВАЛИДЕН (" + err + "): " + e.Name + " — отмена."); Pause(); return 2; }
        }
        // 2) Записываем в целевые пути (UTF-8 без BOM).
        foreach (var e in entries)
        {
            string src = Path.Combine(KnownGood, e.Name);
            string content = File.ReadAllText(src);
            string? dir = Path.GetDirectoryName(e.Target);
            if (!string.IsNullOrEmpty(dir)) Directory.CreateDirectory(dir);
            File.WriteAllText(e.Target, content, new UTF8Encoding(false));
            Console.WriteLine("восстановлено: " + e.Target);
            Log("RESTORE " + e.Target);
        }
        if (!noRestart) RestartOpenCode();
        Console.WriteLine("Готово.");
        Pause();
        return 0;
    }

    static int Status()
    {
        if (!File.Exists(Manifest)) { Console.WriteLine("Нет эталона (manifest.json)."); return 2; }
        foreach (var e in ReadManifest())
        {
            string src = Path.Combine(KnownGood, e.Name);
            string cur = File.Exists(e.Target) ? File.ReadAllText(e.Target) : "";
            string? refContent = File.Exists(src) ? File.ReadAllText(src) : null;
            if (refContent == null) { Console.WriteLine("НЕТ ЭТАЛОНА  " + e.Name); continue; }
            string mark = Sha256(cur) == Sha256(refContent) ? "СОВПАДАЕТ " : "ОТЛИЧАЕТСЯ";
            Console.WriteLine(mark + "  " + e.Target);
        }
        return 0;
    }

    static int Check()
    {
        int bad = 0;
        foreach (var (name, target) in Targets)
        {
            if (!File.Exists(target)) { Console.WriteLine("нет файла: " + target); continue; }
            string c = File.ReadAllText(target);
            bool ok = IsValidJsonc(c, out var err);
            Console.WriteLine((ok ? "OK   " : "FAIL ") + target + (ok ? "" : "  " + err));
            if (!ok) bad++;
        }
        return bad == 0 ? 0 : 1;
    }

    static void RestartOpenCode()
    {
        Console.WriteLine("Перезапуск OpenCode...");
        KillByProcessName("OpenCode");
        KillByProcessName("opencode-cli");
        System.Threading.Thread.Sleep(4000);
        if (!File.Exists(OpenCodeExe)) { Console.WriteLine("НЕ найден OpenCode.exe: " + OpenCodeExe); return; }
        Process.Start(new ProcessStartInfo(OpenCodeExe) { UseShellExecute = true, WorkingDirectory = Path.GetDirectoryName(OpenCodeExe)! });
        Log("RESTART launched " + OpenCodeExe);
        Console.WriteLine("OpenCode запущен.");
    }

    static void KillByProcessName(string name)
    {
        foreach (var p in Process.GetProcessesByName(name))
        {
            try { p.Kill(true); Console.WriteLine("сервер остановлен: " + name + " PID " + p.Id); }
            catch { }
        }
    }

    static bool IsValidJsonc(string text, out string error)
    {
        try
        {
            var opts = new JsonDocumentOptions { CommentHandling = JsonCommentHandling.Skip, AllowTrailingCommas = true };
            using var _ = JsonDocument.Parse(text, opts);
            error = ""; return true;
        }
        catch (Exception ex) { error = ex.Message; return false; }
    }

    static string Sha256(string s)
    {
        using var sha = SHA256.Create();
        return Convert.ToHexString(sha.ComputeHash(Encoding.UTF8.GetBytes(s)));
    }

    static string Esc(string s) => s.Replace("\\", "\\\\").Replace("\"", "\\\"");

    static List<(string Name, string Target)> ReadManifest()
    {
        var list = new List<(string, string)>();
        using var doc = JsonDocument.Parse(File.ReadAllText(Manifest));
        foreach (var f in doc.RootElement.GetProperty("files").EnumerateArray())
            list.Add((f.GetProperty("name").GetString()!, f.GetProperty("target").GetString()!));
        return list;
    }

    static void Log(string msg)
    {
        try { File.AppendAllText(LogFile, DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + "  " + msg + Environment.NewLine, new UTF8Encoding(false)); } catch { }
    }

    static void Pause()
    {
        Console.WriteLine("Нажмите Enter для выхода...");
        try { Console.ReadLine(); } catch { }
    }
}
