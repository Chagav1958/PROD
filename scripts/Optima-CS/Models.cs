using System.Collections.Generic;
using System.Text.Json.Serialization;

namespace Optima
{
    /// <summary>Модель LLM из каталога config/llm_models.json.</summary>
    public class LlmModel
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

        /// <summary>Средняя оценка способности (PB+SQL)/2, шкала 1-11.</summary>
        [JsonIgnore]
        public double Capability => (PbRating + SqlRating) / 2.0;

        /// <summary>Суммарная стоимость (in+out) за 1М токенов (относительная).</summary>
        [JsonIgnore]
        public double TotalCost => CostIn + CostOut;

        /// <summary>Уровень цены: 0=бесплатная, 1=низкая, 2=средняя, 3=высокая.</summary>
        [JsonIgnore]
        public int CostTier => (Price ?? "").Trim() switch
        {
            "Бесплатная" => 0,
            "Низкая" => 1,
            "Средняя" => 2,
            "Высокая" => 3,
            _ => 2
        };

        /// <summary>Тир контекста: 3=1M, 2=256K, 1=до 200K.</summary>
        [JsonIgnore]
        public int ContextTier
        {
            get
            {
                var l = (Limit ?? "").Trim();
                if (l.Contains("1M")) return 3;
                if (l.Contains("256K")) return 2;
                return 1;
            }
        }

        /// <summary>Бонус за рассуждение: 2=глубокое, 1=CoT/есть, 0=нет.</summary>
        [JsonIgnore]
        public int ReasoningBonus => (Reasoning ?? "").Trim() switch
        {
            "Глубокое" => 2,
            "Chain-of-Thought" => 1,
            "Есть" => 1,
            _ => 0
        };

        [JsonIgnore]
        public string GroupLabel => Group switch
        {
            1 => "1 — дешёвая",
            2 => "2 — мощная недорогая",
            3 => "3 — мощная",
            _ => ""
        };

        /// <summary>Статус доступности после проверки: OK / FreeOnly / TomorrowAvail / Error / Skip / "".</summary>
        [JsonIgnore] public string AvailStatus { get; set; } = "";
        /// <summary>Причина недоступности (если статус не OK).</summary>
        [JsonIgnore] public string AvailReason { get; set; } = "";

        /// <summary>Модель доступна (OK, FreeOnly или TomorrowAvail).</summary>
        [JsonIgnore]
        public bool IsAvailable => AvailStatus is "OK" or "FreeOnly" or "TomorrowAvail";

        public void SetAvailability(string status, string reason)
        {
            AvailStatus = status;
            AvailReason = reason;
        }
    }

    public class LlmCatalog
    {
        [JsonPropertyName("generated")] public string Generated { get; set; } = "";
        [JsonPropertyName("note")] public string Note { get; set; } = "";
        [JsonPropertyName("rating_scale")] public string RatingScale { get; set; } = "";
        [JsonPropertyName("models")] public List<LlmModel> Models { get; set; } = new();
    }
}
