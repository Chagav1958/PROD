# KATALOG версии 1.2, этап 2: переход кэша описаний на формат Markdown

## Какие изменения требуются в файле `DescriptionCache.cs`

### 1. Заменить метод `PathFor` (сейчас это строки 31–32)

**Текущий код:**

```csharp
private static string PathFor(string key, string prefix)
    => Path.Combine(CacheDir, "{prefix}_{HashKey(key)}.json");
```

**Заменить на:**

```csharp
private static string PathFor(string key, string prefix)
{
    var h = HashKey(key);
    var sanitized = SafeName(key);
    return Path.Combine(CacheDir, "{prefix}_{sanitized}_{h.Substring(0, 8)}.md");
}

private static string SafeName(string key)
{
    var s = key.Replace('\\', '_').Replace('/', '_').Replace(':')
               .Replace('*', '_').Replace('?', '_').Replace('"', '_')
               .Replace('<', '_').Replace('>', '_').Replace('|', '_').Trim('.', '_');
    return s.Length > 80 ? s.Substring(0, 80).TrimEnd('.', '_') : s;
}
```

**Назначение изменения:** расширение файла меняется с `.json` на `.md`, а в имя файла добавляется понятное человеку очищенное имя ключа вместе с префиксом хеша, что исключает совпадение имён разных записей.

### 2. Заменить тело метода `Save` (сейчас это строки 106–133)

**Текущий код:** записывает файлы JSON с циклом проверки после записи (защита от удаления антивирусом KES).

**Заменить на:** запись файлов `.md` с заголовочным блоком YAML:

```csharp
public static void Save(string key, string prefix, Entry e)
{
    EnsureDir();
    e.Key = key;
    e.UpdatedAt = DateTime.Now;
    // R2: данные не должны выглядеть как исполняемый код.
    e.Short = Sanitize(e.Short, e.Source);
    e.Topic = Sanitize(e.Topic, e.Source);
    
    var h = HashKey(e.Key);
    var sanitized = SafeName(e.Key);
    var mdPath = Path.Combine(CacheDir, "{prefix}_{sanitized}_{h.Substring(0, 8)}.md");
    
    var sb = new StringBuilder();
    sb.AppendLine("---");
    sb.AppendLine("key: {e.Key}");
    sb.AppendLine("source: {e.Source}");
    sb.AppendLine("updated_at: {e.UpdatedAt:O}");
    sb.AppendLine("---");
    sb.AppendLine();
    if (!string.IsNullOrEmpty(e.Topic)) sb.AppendLine("# {e.Topic}");
    else sb.AppendLine("# {Path.GetFileName(e.Key)}");
    sb.AppendLine();
    sb.AppendLine(e.Short ?? "");
    sb.AppendLine();
    File.WriteAllText(mdPath, sb.ToString(), new UTF8Encoding(false));
}
```

**Назначение изменения:** вместо JSON записываются файлы Markdown с заголовочным блоком, что устраняет структуру JSON, на которую реагирует антивирус KES.

### 3. Заменить тело метода `Load` (сейчас это строки 98–104)

**Текущий код:** выполняет десериализацию JSON вызовом `JsonSerializer.Deserialize<Entry>()`.

**Заменить на:** чтение файлов `.md` с заголовочным блоком:

```csharp
public static Entry? Load(string key, string prefix)
{
    var p = PathFor(key, prefix);
    if (!File.Exists(p)) return null;
    try
    {
        var lines = File.ReadAllLines(p, Encoding.UTF8);
        var e = new Entry { Key = key };
        bool inFront = false;
        string? topic = null;
        var body = new StringBuilder();
        
        foreach (var line in lines)
        {
            if (line == "---") { inFront = !inFront; continue; }
            if (inFront)
            {
                if (line.StartsWith("key:")) e.Key = line.Substring(4).Trim();
                else if (line.StartsWith("source:")) e.Source = line.Substring(7).Trim();
                else if (line.StartsWith("updated_at:") && 
                    DateTime.TryParse(line.Substring(11).Trim(), out var dt)) e.UpdatedAt = dt;
            }
            else if (line.StartsWith("# "))
                topic ??= line.Substring(2).Trim();
            else if (!string.IsNullOrWhiteSpace(line))
                body.AppendLine(line);
        }
        e.Topic = topic ?? "";
        e.Short = body.ToString().Trim();
        return e;
    }
    catch { return null; }
}
```

**Назначение изменения:** читаются файлы Markdown с заголовочным блоком YAML: метаданные берутся из блоков между строками `---`, а содержимое описания — из тела файла.

## Порядок проверки

1. **Сборка:** команда `dotnet build Katalog.sln -c Release` должна пройти без ошибок (0 ошибок).
2. **Очистка кэша:** команда `Remove-Item "C:\AIS\AI\Prod\services\Katalog\data\descriptions" -Recurse -Force`.
3. **Запуск обновления:** команда `& "C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe" update --full`.
4. **Проверка результата:**
   - в каталоге `data\descriptions\` лежат файлы `.md` вместо `.json`;
   - кириллица отображается правильно в редакторе VS Code;
   - окно WPF показывает тему и описание для всех сущностей;
   - антивирус не срабатывает (в журналах нет отметок `[AV-DELETION]`).

## Состояние этапов проекта

| Этап | Что решает | Статус |
|------|------------|--------|
| **Этап 1** | Кодировка и очистка токенов | ✅ Готово (код внесён, сборка успешна) |
| **Этап 2** | Кэш в формате `.md` вместо `.json` | ⏳ Требуются изменения в файле `DescriptionCache.cs` |
| **Этап 3** | Полнотекстовый поиск на SQLite FTS5 | 📋 Описано в спецификации `v1.2-catalogue-redesign.md` |
| **Этап 4** | Семантический поиск на LanceDB или sqlite-vec | 📋 Описано в спецификации |
| **Этап 5** | Граф сущностей на Kuzu | 📋 Описано в спецификации (необязательный этап) |
| **Этап 6** | Память GBrain MCP для OpenCode | 📋 Описано в спецификации (отдельная возможность) |

## Следующие шаги (после внесения изменений)

1. Выполнить команду `dotnet build Katalog.sln -c Release` и убедиться в отсутствии ошибок компиляции.
2. Удалить старый кэш: `Remove-Item "C:\AIS\AI\Prod\services\Katalog\data\descriptions" -Recurse -Force`.
3. Запустить: `& "C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe" update --full`.
4. Убедиться, что новые файлы `.md` создаются и читаются корректно.
5. Перейти к этапу 3 (полнотекстовый поиск на SQLite FTS5), если этап 2 прошёл успешно.
