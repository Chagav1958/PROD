using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;

namespace Optima
{
    internal static class Program
    {
        private const string DefaultModels = @"C:\AIS\AI\Prod\config\llm_models.json";
        private const string DefaultResume = @"C:\AIS\AI\docs\ai-agents\src\RESUME.md";
        private const string DefaultTask = "Документация «Обзор технологий и агентов ИИ-разработки ПО»";
        private const string TempDir = @"C:\AIS\AI\Prod\temp";

        private static async Task<int> Main(string[] args)
        {
            try { Console.OutputEncoding = Encoding.UTF8; }
            catch { /* игнорируем, если консоль не поддерживает */ }

            var mode = "analyze";
            var modelsPath = DefaultModels;
            var resumePath = DefaultResume;
            var task = DefaultTask;
            var checkFlag = false;

            // разбор аргументов
            for (var i = 0; i < args.Length; i++)
            {
                switch (args[i].ToLowerInvariant())
                {
                    case "analyze":
                    case "da":
                    case "net":
                    case "check":
                        mode = args[i].ToLowerInvariant();
                        break;
                    case "--check":
                        checkFlag = true;
                        break;
                    case "--models":
                        if (i + 1 < args.Length) modelsPath = args[++i];
                        break;
                    case "--resume":
                        if (i + 1 < args.Length) resumePath = args[++i];
                        break;
                    case "--task":
                        if (i + 1 < args.Length) task = args[++i];
                        break;
                    case "--help":
                    case "-h":
                        PrintUsage();
                        return 0;
                }
            }

            // загрузка каталога
            LlmCatalog catalog;
            try
            {
                var json = File.ReadAllText(modelsPath, Encoding.UTF8);
                catalog = JsonSerializer.Deserialize<LlmCatalog>(json) ?? new LlmCatalog();
            }
            catch (Exception ex)
            {
                WriteLine($"ОШИБКА загрузки каталога моделей {modelsPath}: {ex.Message}");
                return 2;
            }

            if (catalog.Models.Count == 0)
            {
                WriteLine("Каталог моделей пуст.");
                return 2;
            }

            // --- переоценка доступности ---
            var liveCheck = (mode == "check") || checkFlag;
            var models = catalog.Models;
            if (liveCheck)
            {
                WriteLine($"Переоценка доступности {models.Count} моделей (live HTTP-проверка)...");
                var fresh = await AvailabilityChecker.CheckAll(models);
                AvailabilityChecker.SaveCache(fresh);
            }
            else
            {
                AvailabilityChecker.ApplyCache(models, AvailabilityChecker.LoadCache());
            }

            var available = models.Where(m => m.IsAvailable).ToList();
            var unavailable = models.Where(m => !m.IsAvailable).ToList();
            var forAnalyze = available.Count > 0 ? available : catalog.Models;

            var result = Recommender.Analyze(forAnalyze);
            var resume = LoadResume(resumePath);
            var availSection = BuildAvailabilitySection(models.Count, available.Count, unavailable, liveCheck);
            var report = BuildReport(catalog, result, task, availSection);

            switch (mode)
            {
                case "check":
                case "analyze":
                    WriteLine(report);
                    WriteFile(TempDir, "optima_report.txt", report);
                    WriteLine($"\nОтчёт сохранён: {Path.Combine(TempDir, "optima_report.txt")}");
                    break;

                case "da":
                    var da = BuildHandoffDa(result, task, resume);
                    WriteLine(report);
                    WriteLine("\n=== OPTIMA ДА — ПЕРЕХОД НА ОПТИМАЛЬНУЮ LLM ===\n");
                    WriteLine(da);
                    WriteFile(TempDir, "optima_da_handoff.md", da);
                    WriteLine($"\nСообщение о переходе сохранено: {Path.Combine(TempDir, "optima_da_handoff.md")}");
                    break;

                case "net":
                    var net = BuildHandoffNet(result, task, resume);
                    WriteLine(report);
                    WriteLine("\n=== OPTIMA НЕТ — НОЧНОЙ АВТОНОМНЫЙ ПРОГОН ===\n");
                    WriteLine(net);
                    WriteFile(TempDir, "optima_net_run.md", net);
                    WriteLine($"\nПлан ночного прогона сохранён: {Path.Combine(TempDir, "optima_net_run.md")}");
                    break;
            }

            return 0;
        }

        private static string LoadResume(string path)
        {
            if (File.Exists(path))
            {
                try { return File.ReadAllText(path, Encoding.UTF8); }
                catch { /* fallthrough */ }
            }
            return "(Файл точки возобновления не найден. Укажите его через --resume <путь>.)";
        }

        private static string BuildAvailabilitySection(int total, int availCount, List<LlmModel> unavailable, bool live)
        {
            var sb = new StringBuilder();
            var src = live ? "живая HTTP-проверка (только что)" : "кэш последней проверки (temp\\llm_test_results.json)";
            sb.AppendLine("--------------------------------------------------------------");
            sb.AppendLine($"  ДОСТУПНОСТЬ МОДЕЛЕЙ (источник: {src})");
            sb.AppendLine("--------------------------------------------------------------");
            sb.AppendLine($"  Доступно: {availCount} из {total}");
            if (unavailable.Count == 0)
            {
                sb.AppendLine("  Все модели доступны.");
            }
            else
            {
                sb.AppendLine("  Недоступны (лимит/баланс/503/нет ключа) — исключены из рекомендаций:");
                foreach (var m in unavailable)
                {
                    var reason = string.IsNullOrEmpty(m.AvailReason) ? m.AvailStatus : m.AvailReason;
                    sb.AppendLine($"    - {m.Name,-24} ({m.ProviderName}) — {reason}");
                }
            }
            sb.AppendLine();
            sb.AppendLine("  Для переоценки: Optima.exe check  (или --check к любому режиму).");
            return sb.ToString();
        }

        private static string BuildReport(LlmCatalog catalog, OptimaResult r, string task, string availSection)
        {
            var sb = new StringBuilder();
            sb.AppendLine("================================================================");
            sb.AppendLine("  OPTIMA — оценка доступных LLM и рекомендации");
            sb.AppendLine("================================================================");
            sb.AppendLine($"Дата каталога: {catalog.Generated}");
            sb.AppendLine($"Всего моделей в каталоге: {catalog.Models.Count}; проверенных: {catalog.Models.Count(m => m.Verified)}");
            sb.AppendLine($"Задача (спека): {task}");
            sb.AppendLine();
            sb.AppendLine("Метрики:");
            sb.AppendLine("  Качество = (PB+SQL)/2; Цена 0-3; Контекст 1-3; Рассуждение 0-2.");
            sb.AppendLine("  ValueScore   (ДА)  = Качество*3 - Цена*4 + Контекст + Рассуждение");
            sb.AppendLine("  OvernightScore(НЕТ)= Качество*3 + Контекст*2 + Рассуждение - Цена");
            sb.AppendLine();
            sb.AppendLine(availSection);
            sb.AppendLine("--------------------------------------------------------------");
            sb.AppendLine("  ТОП-5 ПО КАЧЕСТВУ (без учёта цены, только доступные)");
            sb.AppendLine("--------------------------------------------------------------");
            foreach (var s in r.Ranked.OrderByDescending(x => x.QualityScore).Take(5))
                sb.AppendLine("  " + FormatModel(s.Model));

            sb.AppendLine();
            sb.AppendLine("--------------------------------------------------------------");
            sb.AppendLine("  ТОП-5 ПО КАЧЕСТВО/ЦЕНА (для основной работы, OPTIMA ДА)");
            sb.AppendLine("--------------------------------------------------------------");
            foreach (var s in r.Ranked.Take(5))
                sb.AppendLine($"  Value={s.ValueScore,6:F1}  " + FormatModel(s.Model));

            sb.AppendLine();
            sb.AppendLine("--------------------------------------------------------------");
            sb.AppendLine("  БЕСПЛАТНЫЙ ЭШЕЛОН (черновики, склейка, глоссарий)");
            sb.AppendLine("--------------------------------------------------------------");
            foreach (var s in r.FreeTier)
                sb.AppendLine($"  Quality={s.QualityScore,6:F1}  " + FormatModel(s.Model));

            sb.AppendLine();
            sb.AppendLine("--------------------------------------------------------------");
            sb.AppendLine("  ИТОГ");
            sb.AppendLine("--------------------------------------------------------------");
            if (r.BestValue != null)
                sb.AppendLine($"  Оптимум качество/цена (ДА): {r.BestValue.Model.Name} ({r.BestValue.Model.ProviderName}) — Value={r.BestValue.ValueScore:F1}");
            if (r.BestQuality != null)
                sb.AppendLine($"  Максимум качества       : {r.BestQuality.Model.Name} ({r.BestQuality.Model.ProviderName}) — Quality={r.BestQuality.QualityScore:F1}");
            if (r.BestOvernight != null)
                sb.AppendLine($"  Для ночного прогона (НЕТ): {r.BestOvernight.Model.Name} ({r.BestOvernight.Model.ProviderName}) — Overnight={r.BestOvernight.OvernightScore:F1}");

            // дубли моделей у разных провайдеров — показать, где дешевле
            var dups = catalog.Models
                .Where(m => m.Verified)
                .GroupBy(m => m.Name.Trim())
                .Where(g => g.Select(x => x.Provider).Distinct().Count() > 1)
                .ToList();
            if (dups.Count > 0)
            {
                sb.AppendLine();
                sb.AppendLine("--------------------------------------------------------------");
                sb.AppendLine("  ДУБЛИ МОДЕЛЕЙ У РАЗНЫХ ПРОВАЙДЕРОВ (выбирать дешевле)");
                sb.AppendLine("--------------------------------------------------------------");
                foreach (var g in dups)
                {
                    sb.AppendLine($"  {g.Key}:");
                    foreach (var m in g.OrderBy(x => x.TotalCost))
                        sb.AppendLine($"     {m.ProviderName,-20} ${m.TotalCost,6:F2}  (цена {m.Price})");
                }
            }

            return sb.ToString();
        }

        private static string BuildHandoffDa(OptimaResult r, string task, string resume)
        {
            var m = r.BestValue?.Model;
            var sb = new StringBuilder();
            sb.AppendLine("# OPTIMA ДА — переход на оптимальную LLM");
            sb.AppendLine();
            sb.AppendLine("> СТОП. Текущее выполнение спеки приостановлено. Ниже — инструкция для перехода на оптимальную модель.");
            sb.AppendLine();
            if (m == null)
            {
                sb.AppendLine("Оптимальная модель не определена (нет доступных моделей).");
                return sb.ToString();
            }
            sb.AppendLine("## Целевая LLM");
            sb.AppendLine($"- **Наименование:** {m.Name}");
            sb.AppendLine($"- **Провайдер:** {m.ProviderName}");
            sb.AppendLine($"- **ID модели:** `{m.Id}`");
            sb.AppendLine($"- **Цена:** {m.Price} (in ${m.CostIn}, out ${m.CostOut})");
            sb.AppendLine($"- **Контекст:** {m.Limit}; **Рассуждение:** {m.Reasoning}");
            sb.AppendLine();
            sb.AppendLine("## Обоснование");
            sb.AppendLine($"Рейтинг PB/SQL: {m.PbRating}/{m.SqlRating} (качество {m.Capability:F1}/11). " +
                          $"Группа {m.GroupLabel}. Лучший баланс «качество/цена» по метрике ValueScore={r.BestValue!.ValueScore:F1}. " +
                          $"Контекст {m.ContextTier}/3, рассуждение +{m.ReasoningBonus}.");
            sb.AppendLine();
            sb.AppendLine("## Промпт для продолжения спеки на новой LLM");
            sb.AppendLine("```text");
            sb.AppendLine($"Ты продолжаешь выполнение спеки проекта: {task}.");
            sb.AppendLine();
            sb.AppendLine("Точка возобновления (состояние спеки):");
            sb.AppendLine(resume.Trim());
            sb.AppendLine();
            sb.AppendLine("Требования:");
            sb.AppendLine("1. Продолжай со следующего незавершённого шага.");
            sb.AppendLine("2. Соблюдай правила проекта: новое ПО — на C#/.NET (не создавать .ps1);");
            sb.AppendLine("   документация — тройной формат md+html+pdf; полные пути; русский язык.");
            sb.AppendLine("3. Фиксируй прогресс после каждого этапа (правило остановки/продолжения).");
            sb.AppendLine("```");
            return sb.ToString();
        }

        private static string BuildHandoffNet(OptimaResult r, string task, string resume)
        {
            var m = r.BestOvernight?.Model;
            var sb = new StringBuilder();
            sb.AppendLine("# OPTIMA НЕТ — ночной автономный прогон (без переключения LLM)");
            sb.AppendLine();
            sb.AppendLine("> Запуск спеки на длительную автономную работу одной наиболее подходящей LLM, без переходов на другие модели.");
            sb.AppendLine();
            if (m == null)
            {
                sb.AppendLine("Подходящая модель не определена (нет доступных моделей).");
                return sb.ToString();
            }
            sb.AppendLine("## Выбранная LLM");
            sb.AppendLine($"- **Наименование:** {m.Name}");
            sb.AppendLine($"- **Провайдер:** {m.ProviderName}");
            sb.AppendLine($"- **ID модели:** `{m.Id}`");
            sb.AppendLine($"- **Цена:** {m.Price}; **Контекст:** {m.Limit}; **Рассуждение:** {m.Reasoning}");
            sb.AppendLine();
            sb.AppendLine("## Обоснование");
            sb.AppendLine($"Для длительного прогона важен большой контекст и надёжность. Рейтинг PB/SQL {m.PbRating}/{m.SqlRating}, " +
                          $"контекст {m.ContextTier}/3, рассуждение +{m.ReasoningBonus}. OvernightScore={r.BestOvernight!.OvernightScore:F1} — лучший среди доступных.");
            sb.AppendLine();
            sb.AppendLine("## Промпт для автономного выполнения (на ночь)");
            sb.AppendLine("```text");
            sb.AppendLine($"Выполни спеку проекта: {task} — ПОЛНОСТЬЮ до завершения, автономно, без остановок и без переключения модели.");
            sb.AppendLine();
            sb.AppendLine("Точка возобновления (состояние спеки):");
            sb.AppendLine(resume.Trim());
            sb.AppendLine();
            sb.AppendLine("Требования:");
            sb.AppendLine("1. Работай непрерывно, НЕ жди подтверждения пользователя.");
            sb.AppendLine("2. Доведи до итогового результата: все разделы, сборка, верификация.");
            sb.AppendLine("3. Фиксируй прогресс после каждого этапа, чтобы утром можно было продолжить при сбое.");
            sb.AppendLine("4. Соблюдай правила проекта: новое ПО — на C#/.NET (не создавать .ps1);");
            sb.AppendLine("   документация — тройной формат md+html+pdf; полные пути; русский язык.");
            sb.AppendLine("5. К утру пользователь должен увидеть готовый результат.");
            sb.AppendLine("```");
            return sb.ToString();
        }

        private static string FormatModel(LlmModel m) =>
            $"{m.Name,-24} | {m.ProviderName,-18} | PB {m.PbRating,2} SQL {m.SqlRating,2} | цена {m.Price,-9} | ctx {m.ContextTier} | расс {m.ReasoningBonus} | {m.Id}";

        private static void WriteFile(string dir, string name, string content)
        {
            Directory.CreateDirectory(dir);
            var path = Path.Combine(dir, name);
            File.WriteAllText(path, content, new UTF8Encoding(false));
        }

        private static void WriteLine(string s = "") => Console.WriteLine(s);

        private static void PrintUsage()
        {
            WriteLine("OPTIMA — оценка доступных LLM и рекомендации по их использованию для текущей спеки.");
            WriteLine();
            WriteLine("Использование:");
            WriteLine("  Optima.exe [analyze|da|net|check] [--check] [--models <путь>] [--resume <путь>] [--task <имя>]");
            WriteLine();
            WriteLine("Режимы:");
            WriteLine("  analyze  — оценка каталога и рекомендации (по умолчанию).");
            WriteLine("  check    — переоценка доступности моделей (live HTTP-проверка) + рекомендации.");
            WriteLine("  da       — OPTIMA ДА: переход на оптимальную LLM + промпт продолжения.");
            WriteLine("  net      — OPTIMA НЕТ: ночной автономный прогон без переключения.");
            WriteLine();
            WriteLine("Флаги:");
            WriteLine("  --check  — выполнить live-переоценку доступности перед анализом (для analyze/da/net).");
            WriteLine("  --models <путь>  — каталог моделей (по умолчанию config\\llm_models.json).");
            WriteLine("  --resume <путь>  — файл точки возобновления (встраивается в промпты ДА/НЕТ).");
            WriteLine("  --task <имя>     — имя текущей спеки.");
        }
    }
}
