using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Text.Json.Serialization;

namespace Show_LLMs
{
    /// <summary>
    /// Модель LLM из каталога config/llm_models.json.
    /// </summary>
    public class LlmModel : INotifyPropertyChanged
    {
        [JsonPropertyName("id")] public string Id { get; set; } = "";
        [JsonPropertyName("provider")] public string Provider { get; set; } = "";
        [JsonPropertyName("provider_name")] public string ProviderName { get; set; } = "";
        [JsonPropertyName("name")] public string Name { get; set; } = "";
        [JsonPropertyName("group")] public int Group { get; set; }
        [JsonPropertyName("pb_rating")] public int PbRating { get; set; }
        [JsonPropertyName("sql_rating")] public int SqlRating { get; set; }
        [JsonPropertyName("intelligence")] public string Intelligence { get; set; } = "";
        [JsonPropertyName("reasoning")] public string Reasoning { get; set; } = "";
        [JsonPropertyName("speed")] public string Speed { get; set; } = "";
        [JsonPropertyName("price")] public string Price { get; set; } = "";
        [JsonPropertyName("cost_in")] public double CostIn { get; set; }
        [JsonPropertyName("cost_out")] public double CostOut { get; set; }
        [JsonPropertyName("limit")] public string Limit { get; set; } = "";
        [JsonPropertyName("modalities")] public string Modalities { get; set; } = "";
        [JsonPropertyName("tool_call")] public bool ToolCall { get; set; }
        [JsonPropertyName("verified")] public bool Verified { get; set; }

        private string _available = "Не проверено";
        [JsonIgnore]
        public string Available
        {
            get => _available;
            set { _available = value; OnChanged(nameof(Available)); }
        }

        private string _reason = "";
        [JsonIgnore]
        public string Reason
        {
            get => _reason;
            set { _reason = value; OnChanged(nameof(Reason)); }
        }

        private string _lastTested = "";
        [JsonIgnore]
        public string LastTested
        {
            get => _lastTested;
            set { _lastTested = value; OnChanged(nameof(LastTested)); }
        }

        private string _quota = "";
        /// <summary>Полный текст остатка лимита (для tooltip): «остаток час 26% · неделя 59%...».</summary>
        [JsonIgnore]
        public string Quota
        {
            get => _quota;
            set { _quota = value; OnChanged(nameof(Quota)); }
        }

        private bool _quotaKnown;
        /// <summary>true — сервер сообщил лимит (рисуем розовый/синий ПБ); false — светло-серый пустой ПБ (нет данных).</summary>
        [JsonIgnore]
        public bool QuotaKnown
        {
            get => _quotaKnown;
            set { _quotaKnown = value; OnChanged(nameof(QuotaKnown)); OnChanged(nameof(QuotaUnknown)); OnChanged(nameof(QuotaUsedWidth)); OnChanged(nameof(QuotaRestWidth)); }
        }

        /// <summary>Лимит НЕ известен (нет данных) — на полосе рисуется серая метка «н/д».</summary>
        [JsonIgnore] public bool QuotaUnknown => !QuotaKnown;

        private int _quotaUsedPercent;
        /// <summary>Сколько % лимита уже израсходовано (1-100). 0-известен и запросов не было.</summary>
        [JsonIgnore]
        public int QuotaUsedPercent
        {
            get => _quotaUsedPercent;
            set { _quotaUsedPercent = value; OnChanged(nameof(QuotaUsedPercent)); OnChanged(nameof(QuotaUsedWidth)); OnChanged(nameof(QuotaRestWidth)); }
        }

        private const double BarWidth = 130.0;
        /// <summary>Ширина розовой части (израсходовано). 0, если лимит НЕ известен —
        /// тогда полоса остаётся серой (нет данных), а не ложно-синей «100% осталось».
        /// Bug 21.10.2026: раньше при QuotaKnown=false рисовалась синяя полоса на всю ширину.</summary>
        [JsonIgnore] public double QuotaUsedWidth => QuotaKnown ? Math.Max(0, Math.Min(BarWidth, BarWidth * QuotaUsedPercent / 100.0)) : 0;
        /// <summary>Ширина синей части (осталось). 0, если лимит НЕ известен.</summary>
        [JsonIgnore] public double QuotaRestWidth => QuotaKnown ? Math.Max(0, BarWidth - QuotaUsedWidth) : 0;

        private string _account = "";
        /// <summary>Аккаунт провайдера: где взят ключ (integration_id · label · маска ключа).</summary>
        [JsonIgnore]
        public string Account
        {
            get => _account;
            set { _account = value; OnChanged(nameof(Account)); }
        }

        /// <summary>Оценка пригодности для PROD: (PB+SQL)*5, макс 100.</summary>
        [JsonIgnore]
        public int ProdUsage => Math.Min(100, Math.Max(0, (PbRating + SqlRating) * 5));

        /// <summary>Поддерживает изображения (модальность «изображения»).</summary>
        [JsonIgnore]
        public bool HasImage => (Modalities ?? "").IndexOf("изображ", StringComparison.OrdinalIgnoreCase) >= 0;

        /// <summary>Поддерживает код (модальность «код»).</summary>
        [JsonIgnore]
        public bool HasCode => (Modalities ?? "").IndexOf("код", StringComparison.OrdinalIgnoreCase) >= 0;

        /// <summary>Цена для колонки: «Бесплатная» либо «$вход / $выход» за 1M токенов.</summary>
        [JsonIgnore]
        public string PriceText => (CostIn <= 0 && CostOut <= 0)
            ? "Бесплатная"
            : $"${CostIn:0.00} / ${CostOut:0.00}";

        /// <summary>Подсказка к цене: полные цифры и категория.</summary>
        [JsonIgnore]
        public string PriceTooltip => (CostIn <= 0 && CostOut <= 0)
            ? "Бесплатная модель (вход и выход — $0 за 1M токенов)"
            : $"Вход ${CostIn:0.00} · Выход ${CostOut:0.00} за 1M токенов. Категория: {Price}";

        /// <summary>Режимы рассуждения модели (из каталога models.dev, reasoning_options):
        /// «низк·сред·высок» для effort, «вкл/выкл» для toggle. Цена у режимов одна и та же.</summary>
        [JsonIgnore]
        public string Modes
        {
            get => _modes;
            set { _modes = value; OnChanged(nameof(Modes)); OnChanged(nameof(ModesTooltip)); }
        }
        private string _modes = "";

        [JsonIgnore]
        public string ModesTooltip => string.IsNullOrEmpty(_modes)
            ? "Режимы рассуждения не заданы (нет данных каталога models.dev)"
            : $"Режимы рассуждения: {_modes}. Цена за токены у всех режимов одинаковая; режим влияет на глубину рассуждения (и число выходных токенов).";

        // ---- оценка ЭФФЕКТИВНОСТИ по режимам (параметры из config/llm_efficiency.json) ----
        [JsonIgnore] public static int TypicalInputTokens { get; set; } = 8000;
        [JsonIgnore] public static int TypicalOutputTokens { get; set; } = 2000;
        [JsonIgnore] public static Dictionary<string, double> ModeMultipliers { get; set; } = new();

        /// <summary>Ключи режимов рассуждения (raw: "low","medium","high","max") для расчёта.</summary>
        [JsonIgnore] public List<string> ModeKeys { get; set; } = new();

        private static double ModeK(string mode) => ModeMultipliers.TryGetValue(mode, out var k) ? k : 1.0;

        /// <summary>Русская подпись режима.</summary>
        public static string ModeRu(string v) => v switch
        {
            "none" => "нет", "minimal" => "мин", "low" => "низк", "medium" => "сред",
            "high" => "высок", "xhigh" => "оч.выс", "max" => "макс", _ => v
        };

        /// <summary>Цена за 1M для типового запроса в режиме (смешение входа/выхода с множителем рассуждения).</summary>
        public double EffPriceForMode(string mode)
        {
            double nOut = TypicalOutputTokens * ModeK(mode);
            double total = TypicalInputTokens + nOut;
            return total <= 0 ? CostIn : (CostIn * TypicalInputTokens + CostOut * nOut) / total;
        }

        /// <summary>Цена за 1M для типового запроса без учёта режима (k=1).</summary>
        [JsonIgnore]
        public double EffPriceNeutral
        {
            get { double t = TypicalInputTokens + TypicalOutputTokens; return t <= 0 ? CostIn : (CostIn * TypicalInputTokens + CostOut * TypicalOutputTokens) / t; }
        }

        /// <summary>ЭФФЕКТИВНОСТЬ = PB / (цена × 10). Больше — лучше; для бесплатных — ∞.</summary>
        [JsonIgnore]
        public double Efficiency => EffPriceNeutral <= 0 ? double.PositiveInfinity : PbRating / (EffPriceNeutral * 10.0);

        [JsonIgnore]
        public string EfficiencyText => double.IsPositiveInfinity(Efficiency) ? "∞" : Efficiency.ToString("0.0");

        /// <summary>Эффективность в конкретном режиме = PB / (цена режима × 10).</summary>
        public double EfficiencyForMode(string mode)
        {
            double p = EffPriceForMode(mode);
            return p <= 0 ? double.PositiveInfinity : PbRating / (p * 10.0);
        }

        /// <summary>Эффективность по каждому режиму через « / » (в порядке режимов).</summary>
        [JsonIgnore]
        public string EfficiencyDisplay
        {
            get
            {
                if (ModeKeys.Count == 0) return EfficiencyText;
                var parts = new List<string>();
                foreach (var mk in ModeKeys)
                {
                    double e = EfficiencyForMode(mk);
                    parts.Add(double.IsPositiveInfinity(e) ? "∞" : e.ToString("0.0"));
                }
                return string.Join(" / ", parts);
            }
        }

        [JsonIgnore]
        public string EfficiencyTooltip
        {
            get
            {
                if (EffPriceNeutral <= 0)
                    return "ЭФФЕКТИВНОСТЬ = ∞\nМодель бесплатная (вход и выход $0) — мощность достаётся даром.";
                var sb = new System.Text.StringBuilder();
                sb.Append($"ЭФФЕКТИВНОСТЬ = PB / (цена × 10) = {PbRating} / ({EffPriceNeutral:0.000} × 10) = {Efficiency:0.0}\n\n");
                sb.Append($"PB — оценка пригодности модели для PowerBuilder (шкала 1–11).\n");
                sb.Append($"цена за 1M для типового запроса ({TypicalInputTokens:N0} вх + {TypicalOutputTokens:N0} вых):\n");
                sb.Append($"  ({TypicalInputTokens:N0} × ${CostIn:0.00} + {TypicalOutputTokens:N0} × ${CostOut:0.00}) / {TypicalInputTokens + TypicalOutputTokens:N0} = ${EffPriceNeutral:0.000}\n");
                if (ModeKeys.Count > 0)
                {
                    sb.Append("\nпо режимам (k — множитель рассуждений: глубже думает → больше выходных токенов → дороже):\n");
                    foreach (var mk in ModeKeys)
                    {
                        double k = ModeMultipliers.TryGetValue(mk, out var kk) ? kk : 1.0;
                        double e = EfficiencyForMode(mk);
                        sb.Append($"  {ModeRu(mk)}: k={k:0.##}, цена ${EffPriceForMode(mk):0.000} → эффект. {((double.IsPositiveInfinity(e)) ? "∞" : e.ToString("0.0"))}\n");
                    }
                }
                return sb.ToString().TrimEnd();
            }
        }

        // ---- стоимость типового запроса (в $, в отличие от цены за 1M) ----
        private static string Money4(double v) => v <= 0 ? "$0" : $"${v:0.0000}";

        /// <summary>Стоимость типового запроса в режиме, $: (вх_ток×цена_вх + вых_ток×k×цена_вых) / 1e6.</summary>
        public double RequestCostForMode(string mode)
            => (CostIn * TypicalInputTokens + CostOut * TypicalOutputTokens * ModeK(mode)) / 1_000_000.0;

        /// <summary>Стоимость типового запроса без режима (k=1).</summary>
        [JsonIgnore]
        public double RequestCostNeutral
            => (CostIn * TypicalInputTokens + CostOut * TypicalOutputTokens) / 1_000_000.0;

        [JsonIgnore]
        public string RequestCostText => Money4(RequestCostNeutral);

        /// <summary>Стоимость типового запроса по режимам через « / ».</summary>
        [JsonIgnore]
        public string RequestCostDisplay
        {
            get
            {
                if (ModeKeys.Count == 0) return RequestCostText;
                var parts = new List<string>();
                foreach (var mk in ModeKeys) parts.Add(Money4(RequestCostForMode(mk)));
                return string.Join(" / ", parts);
            }
        }

        [JsonIgnore]
        public string RequestCostTooltip
        {
            get
            {
                var sb = new System.Text.StringBuilder();
                sb.Append($"Стоимость ОДНОГО типового запроса ({TypicalInputTokens:N0} вх + {TypicalOutputTokens:N0} вых токенов):\n");
                sb.Append($"  = (вх_ток × ${CostIn:0.00} + вых_ток × k × ${CostOut:0.00}) / 1 000 000\n");
                if (ModeKeys.Count == 0)
                    sb.Append($"  = {Money4(RequestCostNeutral)} (в режиме нет различий)");
                else
                {
                    sb.Append("по режимам:\n");
                    foreach (var mk in ModeKeys)
                    {
                        double k = ModeMultipliers.TryGetValue(mk, out var kk) ? kk : 1.0;
                        sb.Append($"  {ModeRu(mk)} (k={k:0.##}): {Money4(RequestCostForMode(mk))}\n");
                    }
                }
                return sb.ToString().TrimEnd();
            }
        }

        [JsonIgnore]
        public string GroupLabel => Group switch
        {
            1 => "1 — дешёвая",
            2 => "2 — мощная недорогая",
            3 => "3 — мощная",
            _ => ""
        };

        public event PropertyChangedEventHandler? PropertyChanged;
        private void OnChanged(string p) => PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(p));
    }

    public class LlmCatalog
    {
        [JsonPropertyName("generated")] public string Generated { get; set; } = "";
        [JsonPropertyName("note")] public string Note { get; set; } = "";
        [JsonPropertyName("rating_scale")] public string RatingScale { get; set; } = "";
        [JsonPropertyName("models")] public List<LlmModel> Models { get; set; } = new();
    }

    /// <summary>Запись кэша результатов тестирования.</summary>
    public class TestCacheEntry
    {
        public string Status { get; set; } = "";
        public int Code { get; set; }
        public string Reason { get; set; } = "";
        public string TestTime { get; set; } = "";

        /// <summary>Остаток лимита провайдера на момент теста (если сообщает API).</summary>
        public string Quota { get; set; } = "";

        /// <summary>Был ли лимит известен серверу и сколько израсходовано (для прозрачного ПБ).</summary>
        public bool QuotaKnown { get; set; }

        public int QuotaUsedPercent { get; set; }

        /// <summary>Аккаунт/ключ провайдера (маскированный) на момент теста.</summary>
        public string Account { get; set; } = "";
    }
}
