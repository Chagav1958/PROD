using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;

namespace N4.Rudiment.Team
{
    /// <summary>
    /// Файл параметров param.ini в формате:
    ///   ; комментарий
    ///   [ИМЯ_СЕКЦИИ]              — секция (наименование в квадратных скобках)
    ///   ИмяПараметра=Значение      — параметр секции (значение может содержать «=»)
    ///
    /// Секции сохраняются в том порядке, в каком были добавлены (для читаемости файла),
    /// параметры внутри секции — тоже в порядке добавления. Кодировка UTF-8 без BOM.
    /// </summary>
    public class ParamIni
    {
        sealed class Section
        {
            public string Name = "";
            public readonly List<KeyValuePair<string, string>> Items = new();
        }

        readonly List<Section> _sections = new();

        public string FilePath { get; set; } = "";   // откуда прочитан / куда записан
        public string SavedAt { get; set; } = "";     // когда записан (для отладки)

        // ---------------- Доступ к секциям ----------------

        public IReadOnlyList<string> SectionNames => _sections.Select(s => s.Name).ToList();

        public bool HasSection(string name)
            => _sections.Any(s => string.Equals(s.Name, name, StringComparison.OrdinalIgnoreCase));

        public bool HasParams(string name)
            => TrySection(name, out var s) && s.Items.Count > 0;

        bool TrySection(string name, out Section? sec)
        {
            sec = _sections.FirstOrDefault(s => string.Equals(s.Name, name, StringComparison.OrdinalIgnoreCase));
            return sec != null;
        }

        Section EnsureSection(string name)
        {
            if (TrySection(name, out var sec) && sec != null) return sec;
            var created = new Section { Name = name };
            _sections.Add(created);
            return created;
        }

        /// <summary>Удалить секцию целиком (со всеми параметрами).</summary>
        public void RemoveSection(string name)
        {
            _sections.RemoveAll(s => string.Equals(s.Name, name, StringComparison.OrdinalIgnoreCase));
        }

        // ---------------- Параметры ----------------

        public string Get(string section, string key, string def = "")
        {
            if (TrySection(section, out var sec) && sec != null)
            {
                foreach (var kv in sec.Items)
                    if (string.Equals(kv.Key, key, StringComparison.OrdinalIgnoreCase)) return kv.Value;
            }
            return def;
        }

        public void Set(string section, string key, string? value)
        {
            if (string.IsNullOrEmpty(key)) return;
            var sec = EnsureSection(section);
            var v = value ?? "";
            for (int i = 0; i < sec.Items.Count; i++)
            {
                if (string.Equals(sec.Items[i].Key, key, StringComparison.OrdinalIgnoreCase))
                {
                    sec.Items[i] = new KeyValuePair<string, string>(sec.Items[i].Key, v);
                    return;
                }
            }
            sec.Items.Add(new KeyValuePair<string, string>(key, v));
        }

        public int GetInt(string section, string key, int def = 0)
            => int.TryParse(Get(section, key), out var v) ? v : def;

        public void SetInt(string section, string key, int value) => Set(section, key, value.ToString());

        public bool GetBool(string section, string key, bool def = false)
        {
            var raw = Get(section, key);
            if (string.IsNullOrEmpty(raw)) return def;
            return raw.Trim() is "1" or "true" or "True" or "yes" or "on";
        }

        public void SetBool(string section, string key, bool value) => Set(section, key, value ? "1" : "0");

        /// <summary>Параметры секции как словарь (для копирования секций целиком).</summary>
        public Dictionary<string, string> SectionParams(string section)
        {
            var result = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
            if (TrySection(section, out var sec) && sec != null)
                foreach (var kv in sec.Items) result[kv.Key] = kv.Value;
            return result;
        }

        /// <summary>Заменить/создать секцию целиком набором параметров.</summary>
        public void ReplaceSection(string section, IEnumerable<KeyValuePair<string, string>> items)
        {
            RemoveSection(section);
            var sec = EnsureSection(section);
            foreach (var kv in items) sec.Items.Add(new KeyValuePair<string, string>(kv.Key, kv.Value ?? ""));
        }

        /// <summary>Скопировать секцию из другого файла (если в текущем её нет).</summary>
        public void CopySectionFrom(ParamIni other, string section)
        {
            if (other == null || other.HasSection(section) && !HasSection(section))
                ReplaceSection(section, other.SectionParams(section));
        }

        // ---------------- Текст (парсинг/сборка) ----------------

        /// <summary>Разобрать текст файла в секции и параметры.</summary>
        public void Parse(string text)
        {
            _sections.Clear();
            var current = "";   // вне секций параметров нет
            foreach (var raw in (text ?? "").Replace("\r\n", "\n").Replace('\r', '\n').Split('\n'))
            {
                var line = raw.Trim();
                if (line.Length == 0) continue;
                if (line.StartsWith(";", StringComparison.Ordinal) || line.StartsWith("#", StringComparison.Ordinal))
                    continue;                                   // комментарий
                if (line.StartsWith("[", StringComparison.Ordinal) && line.EndsWith("]", StringComparison.Ordinal))
                {
                    current = line.Substring(1, line.Length - 2).Trim();
                    EnsureSection(current);
                    continue;
                }
                if (current.Length == 0) continue;               // строка вне секции — пропускаем
                int eq = line.IndexOf('=');
                if (eq <= 0) continue;
                var key = line.Substring(0, eq).Trim();
                var val = line.Substring(eq + 1).Trim();
                Set(current, key, val);
            }
        }

        /// <summary>Собрать текст файла из секций и параметров.</summary>
        public string Compose(string header = "")
        {
            var sb = new StringBuilder();
            if (!string.IsNullOrWhiteSpace(header))
            {
                foreach (var h in header.Replace("\r\n", "\n").Split('\n'))
                {
                    var t = h.TrimEnd();
                    sb.AppendLine(t.StartsWith(";", StringComparison.Ordinal) || t.Length == 0 ? t : ";" + t);
                }
                sb.AppendLine();
            }
            foreach (var s in _sections)
            {
                if (s.Name.Length == 0) continue;
                sb.Append('[').Append(s.Name).AppendLine("]");
                foreach (var kv in s.Items) sb.Append(kv.Key).Append('=').AppendLine(kv.Value);
                sb.AppendLine();
            }
            return sb.ToString();
        }

        // ---------------- Файловые операции ----------------

        public static ParamIni Load(string path)
        {
            var ini = new ParamIni { FilePath = path };
            try
            {
                if (File.Exists(path)) ini.Parse(File.ReadAllText(path, Encoding.UTF8));
            }
            catch { /* повреждённый/недоступный файл — работаем с пустым набором */ }
            return ini;
        }

        public bool Save(string path, string header = "")
        {
            try
            {
                var dir = Path.GetDirectoryName(path);
                if (!string.IsNullOrEmpty(dir)) Directory.CreateDirectory(dir);
                File.WriteAllText(path, Compose(header), new UTF8Encoding(false));  // UTF-8 без BOM
                FilePath = path;
                SavedAt = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                return true;
            }
            catch
            {
                return false;
            }
        }
    }

    /// <summary>
    /// Где физически лежит param.ini.
    /// Основной путь — папка программы (рядом с exe): файл приезжает с дистрибутивом
    /// и обновляется при обновлении ПО. Резервный — %LOCALAPPDATA%\N4.Rudiment.Team\param.ini
    /// (если папка программы не доступна для записи, например Program Files или сетевой диск).
    /// </summary>
    public static class ParamStore
    {
        public const string FileName = "param.ini";

        public static string PrimaryPath => Path.Combine(AppContext.BaseDirectory, FileName);

        public static string FallbackPath => Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            "N4.Rudiment.Team", FileName);

        /// <summary>Прочитать param.ini: сначала папка программы, при отсутствии — резервный.</summary>
        public static ParamIni Load()
        {
            if (File.Exists(PrimaryPath)) return ParamIni.Load(PrimaryPath);
            if (File.Exists(FallbackPath)) return ParamIni.Load(FallbackPath);
            return new ParamIni { FilePath = PrimaryPath };
        }

        /// <summary>Записать param.ini: в папку программы, при отказе — в %LOCALAPPDATA%.</summary>
        public static bool Save(ParamIni ini, string header = "")
        {
            if (ini.Save(PrimaryPath, header)) return true;
            if (ini.Save(FallbackPath, header)) return true;
            return false;
        }

        /// <summary>Заголовочный комментарий файла (пояснение формата и назначения).</summary>
        public static string Header() =>
            "N4.Rudiment.Team — файл параметров (param.ini)" + Environment.NewLine +
            "Формат: секция = наименование в квадратных скобках [ИМЯ]; параметр = ИМЯ=ЗНАЧЕНИЕ" + Environment.NewLine +
            "[VERSION] / [UPDATE] — дата версии ПО и параметры сервиса обновления" + Environment.NewLine +
            "[WORKPLACE] и [WORKPLACE_*] — параметры текущего места работы (заполняются программой)" + Environment.NewLine +
            "Файл перезаписывается программой: при закрытии и при обновлении ПО.";
    }
}
