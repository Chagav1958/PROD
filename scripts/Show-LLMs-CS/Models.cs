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
        /// <summary>true — сервер сообщил лимит (рисуем розовый/синий ПБ); false — светло-серый пустой ПБ.</summary>
        [JsonIgnore]
        public bool QuotaKnown
        {
            get => _quotaKnown;
            set { _quotaKnown = value; OnChanged(nameof(QuotaKnown)); OnChanged(nameof(QuotaUsedWidth)); OnChanged(nameof(QuotaRestWidth)); }
        }

        private int _quotaUsedPercent;
        /// <summary>Сколько % лимита уже израсходовано (1-100). 0-известен и запросов не было.</summary>
        [JsonIgnore]
        public int QuotaUsedPercent
        {
            get => _quotaUsedPercent;
            set { _quotaUsedPercent = value; OnChanged(nameof(QuotaUsedPercent)); OnChanged(nameof(QuotaUsedWidth)); OnChanged(nameof(QuotaRestWidth)); }
        }

        private const double BarWidth = 130.0;
        [JsonIgnore] public double QuotaUsedWidth => Math.Max(0, Math.Min(BarWidth, BarWidth * QuotaUsedPercent / 100.0));
        [JsonIgnore] public double QuotaRestWidth => Math.Max(0, BarWidth - QuotaUsedWidth);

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
