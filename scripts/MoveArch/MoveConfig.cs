using System.Text;
using System.Text.Json;

namespace MoveArch;

/// <summary>Настройки переноса. Читаются из
/// `C:\AIS\AI\Prod\config\move-arch.json`; при отсутствии — безопасные
/// значения по умолчанию.</summary>
public sealed class MoveConfig
{
    /// <summary>Куда переносим. Корзины названы по решению пользователя 29.09.2026.</summary>
    public string ArchiveRoot { get; set; } = @"C:\AIS\AI_Archieve";

    public string[] Buckets { get; set; } = { "Delete", "SNAPSHOT", "Шум", "Work" };

    /// <summary>Что обходить. Пусто — весь C:\AIS\AI.</summary>
    public string[] ScanRoots { get; set; } = { @"C:\AIS\AI" };

    /// <summary>Корень, относительно которого определяется проект. Отсюда
    /// берётся первая папка пути (Prod, SyBooks, PB …).</summary>
    public string ProjectRoot { get; set; } = @"C:\AIS\AI";

    /// <summary>Каталоги, которые не обходить (чтобы не уходить в ��иф).</summary>
    public string[] SkipDirs { get; set; } =
    {
        ".git", "node_modules", "$RECYCLE.BIN", "System Volume Information"
    };

    /// <summary>Сколько снимков оставляем на месте.</summary>
    public int SnapshotKeep { get; set; } = 2;

    /// <summary>Папка журналов переноса.</summary>
    public string LogDir { get; set; } = @"C:\AIS\AI\Prod\logs";

    /// <summary>Папка описи (в архиве).</summary>
    public string ManifestDir { get; set; } = @"C:\AIS\AI\Prod\reports";

    /// <summary>Путь к БД каталога — оттуда берём проект и описание файла.</summary>
    public string CatalogDb { get; set; } =
        @"C:\AIS\AI\Prod\services\Katalog\data\catalog.db";

    /// <summary>Файл правил каталога (стоп-лист, пороги, корзины).</summary>
    public string RulesPath { get; set; } = @"C:\AIS\AI\Prod\config\katalog.rules.json";

    public static MoveConfig Load(string? path = null)
    {
        path ??= @"C:\AIS\AI\Prod\config\move-arch.json";
        var cfg = new MoveConfig();
        try
        {
            if (!File.Exists(path)) return cfg;
            var json = File.ReadAllText(path, Encoding.UTF8);
            var loaded = JsonSerializer.Deserialize<MoveConfig>(json,
                new JsonSerializerOptions { PropertyNameCaseInsensitive = true });
            if (loaded != null) cfg = loaded;
        }
        catch
        {
            // Неверный конфиг не должен мешать: работаем на значениях по умолчанию.
        }
        return cfg;
    }
}
