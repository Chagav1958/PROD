using System;
using System.Collections.Generic;

namespace Show_TimeFIX
{
    /// <summary>
    /// Чистая геометрия доски «День» (без UI) — вынесена отдельно, чтобы проверяться автотестом.
    /// Все значения — минуты от полуночи текущего дня.
    /// Правила броска ресурса на доску:
    ///  1) пустое место → предмет занимает ВЕСЬ свободный интервал до соседей (не длиннее дневной квоты);
    ///  2) попал на мероприятие/задачу → делят место пополам (первая половина — у существующего блока);
    ///  3) мероприятие календаря (своя длительность) → занимает её внутри свободного интервала.
    /// </summary>
    public static class DayLayout
    {
        /// <summary>Блок, содержащий позицию pos (null — позиция в свободном месте).</summary>
        public static (int Start, int End)? FindHit(IEnumerable<(int Start, int End)> blocks, int pos)
        {
            foreach (var b in blocks)
                if (pos >= b.Start && pos < b.End) return b;
            return null;
        }

        /// <summary>Свободный интервал, содержащий позицию pos (позиция считается свободной).</summary>
        public static (int Lo, int Hi) FindGap(IEnumerable<(int Start, int End)> blocks, int pos, int dayStart, int dayEnd)
        {
            int lo = dayStart, hi = dayEnd;
            foreach (var b in blocks)
            {
                if (b.End <= pos) lo = Math.Max(lo, b.End);
                else if (b.Start >= pos) hi = Math.Min(hi, b.Start);
            }
            return (lo, hi);
        }

        /// <summary>
        /// Деление пополам: существующий блок забирает первую половину (кратно слоту, не меньше
        /// второй), новый предмет — вторую. Ok=false, если делить не на чем (&lt; 2 слотов).
        /// </summary>
        public static (bool Ok, int OldEnd, int NewStart) Split(int start, int end, int slotMin)
        {
            int total = end - start;
            if (total < slotMin * 2 || total % slotMin != 0) return (false, end, end);
            int slots = total / slotMin;
            int oldSlots = (slots + 1) / 2;               // 2 слота -> 1+1; 3 слота -> 2+1
            int oldEnd = start + oldSlots * slotMin;
            return (true, oldEnd, oldEnd);
        }

        /// <summary>
        /// Ограничение по квоте дня: свободный интервал не длиннее дневной нормы минус уже
        /// занятое. Если квота меньше одного слота — не ограничиваем (действие пользователя главнее).
        /// </summary>
        public static (int Lo, int Hi) CapByQuota(int lo, int hi, int otherMinutes, int fullDay, int slotMin)
        {
            int allowance = fullDay - otherMinutes;
            if (allowance >= slotMin) hi = Math.Min(hi, lo + allowance);
            return (lo, hi);
        }

        /// <summary>
        /// Разрешение наложения при переносе/изменении размера блока (запрос пользователя 08.10.2026):
        /// если изменяемая строка заняла [newStart,newEnd), накрытые соседи УМЕНЬШАЮТСЯ с той стороны,
        /// которая оказалась под ней, — то есть они остаются примыкающими и ЗАЗОРОВ между ними не
        /// возникает. Ok=false, если подрезка сделала бы строку короче minLen, либо само изменение
        /// выходит за границы дня / короче minLen, либо строка оказалась полностью накрыта.
        /// rows — минуты от полуночи; selfIdx — индекс изменяемой строки (не переставлять).
        /// </summary>
        public static bool ResolveOverlap(
            List<(int Start, int End)> rows, int selfIdx,
            int newStart, int newEnd, int minLen, int dayStart, int dayEnd,
            out List<(int Start, int End)> result)
        {
            result = new List<(int Start, int End)>();
            if (rows == null || selfIdx < 0 || selfIdx >= rows.Count) return false;
            if (newEnd - newStart < minLen) return false;
            if (newStart < dayStart || newEnd > dayEnd) return false;

            var res = new List<(int Start, int End)>(rows);
            res[selfIdx] = (newStart, newEnd);

            for (int i = 0; i < res.Count; i++)
            {
                if (i == selfIdx) continue;
                var b = res[i];
                if (b.End <= newStart || b.Start >= newEnd) continue;      // не пересекается
                int ns = b.Start, ne = b.End;
                if (b.Start < newStart)
                {
                    if (b.End > newEnd) return false;                     // накрыта целиком
                    ne = newStart;                                        // подрезаем справа
                }
                else ns = newEnd;                                         // подрезаем слева (сосед примыкает)
                if (ne - ns < minLen) return false;                       // стало короче минимума
                res[i] = (ns, ne);
            }
            result = res;
            return true;
        }
    }
}
