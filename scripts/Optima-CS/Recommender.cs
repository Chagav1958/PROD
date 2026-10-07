using System;
using System.Collections.Generic;
using System.Linq;

namespace Optima
{
    /// <summary>Результат оценки одной модели.</summary>
    public class ScoredModel
    {
        public LlmModel Model { get; set; } = new();
        /// <summary>Оценка «качество/цена» (для OPTIMA ДА).</summary>
        public double ValueScore { get; set; }
        /// <summary>Оценка для длительного автономного прогона (для OPTIMA НЕТ).</summary>
        public double OvernightScore { get; set; }
        /// <summary>Оценка чистого качества (без учёта цены).</summary>
        public double QualityScore { get; set; }
    }

    /// <summary>Итоговая рекомендация сервиса OPTIMA.</summary>
    public class OptimaResult
    {
        public List<ScoredModel> Ranked { get; set; } = new();
        public List<ScoredModel> FreeTier { get; set; } = new();
        public ScoredModel? BestValue { get; set; }
        public ScoredModel? BestQuality { get; set; }
        public ScoredModel? BestOvernight { get; set; }
    }

    /// <summary>Движок оценки моделей.</summary>
    public static class Recommender
    {
        /// <summary>
        /// Оценка «качество/цена»: качество в приоритете, но цена ощутимо штрафуется.
        /// Чем выше, тем выгоднее модель для массовой работы.
        /// </summary>
        public static double ValueScore(LlmModel m) =>
            m.Capability * 3 - m.CostTier * 4 + m.ContextTier + m.ReasoningBonus;

        /// <summary>
        /// Оценка для длительного автономного прогона: главное — качество и большой
        /// контекст, цена вторична. Чем выше, тем надёжнее модель для ночной работы.
        /// </summary>
        public static double OvernightScore(LlmModel m) =>
            m.Capability * 3 + m.ContextTier * 2 + m.ReasoningBonus - m.CostTier;

        /// <summary>Оценка чистого качества (без учёта цены).</summary>
        public static double QualityScore(LlmModel m) =>
            m.Capability * 3 + m.ContextTier + m.ReasoningBonus;

        /// <summary>
        /// Дедупликация по имени модели: одну и ту же модель (например DeepSeek V4 Pro)
        /// разные провайдеры отдают по разной цене — оставляем самый дешёвый вариант.
        /// </summary>
        public static List<LlmModel> DedupByCheapest(List<LlmModel> models) =>
            models
                .Where(m => m.Verified)
                .GroupBy(m => m.Name.Trim())
                .Select(g => g.OrderBy(m => m.TotalCost).First())
                .ToList();

        public static OptimaResult Analyze(List<LlmModel> catalogModels)
        {
            var deduped = DedupByCheapest(catalogModels);
            var scored = deduped
                .Select(m => new ScoredModel
                {
                    Model = m,
                    ValueScore = ValueScore(m),
                    OvernightScore = OvernightScore(m),
                    QualityScore = QualityScore(m)
                })
                .ToList();

            var res = new OptimaResult
            {
                Ranked = scored.OrderByDescending(s => s.ValueScore).ToList(),
                FreeTier = scored
                    .Where(s => s.Model.CostTier == 0)
                    .OrderByDescending(s => s.QualityScore)
                    .ToList(),
                BestValue = scored.OrderByDescending(s => s.ValueScore).FirstOrDefault(),
                BestQuality = scored.OrderByDescending(s => s.QualityScore).FirstOrDefault(),
                BestOvernight = scored.OrderByDescending(s => s.OvernightScore).FirstOrDefault()
            };
            return res;
        }
    }
}
