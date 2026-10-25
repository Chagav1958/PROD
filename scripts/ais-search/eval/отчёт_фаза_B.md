# ЦОД Ш3 — фаза B: теневое сравнение поисковых индексов

Дата: 2026-10-18 11:20:16. Запросов: 49. top-10. Контрольный корпус: `C:\AIS\AI\Prod\scripts\ais-search\eval\queries.json`

## Итог: **PASS**
- recall@10 union не ниже baseline ни по одной области; p95 в норме.

## По областям (критерий R6)

| Область | N | recall@10 baseline | recall@10 union | MRR baseline | MRR union | p50 base, мс | p95 base, мс | p50 union, мс | p95 union, мс |
|---|---|---|---|---|---|---|---|---|---|
| docs | 12 | 0.833 | **0.833** | 0.669 | 0.792 | 5 | 8 | 64 | 66 |
| domain | 37 | 0.748 | **0.919** | 0.571 | 0.827 | 66 | 72 | 58 | 66 |

## По scope (union)

| Scope | N | recall@10 baseline | recall@10 union | MRR union | p95 union, мс |
|---|---|---|---|---|---|
| candidate | 5 | 0.733 | 0.800 | 0.800 | 59 |
| docs | 12 | 0.833 | 0.833 | 0.792 | 66 |
| file | 4 | 0.750 | 1.000 | 1.000 | 61 |
| jira | 4 | 0.750 | 0.750 | 0.750 | 63 |
| object | 18 | 0.889 | 0.944 | 0.821 | 67 |
| variant | 3 | 0.333 | 1.000 | 0.778 | 64 |
| wiki | 3 | 0.333 | 1.000 | 0.833 | 56 |

## Всего

recall@10: baseline 0.769 → union **0.898**; MRR: 0.595 → 0.819; p95: baseline 72 мс → union 66 мс (лимит 300 мс)

## Улучшения union (нашёл сверх baseline) — 7

- q020 [domain/object] ais_cat_pdf_location: 0.00 → 1.00
- q028 [domain/candidate] online_fin_trans_extended_x: 0.67 → 1.00
- q034 [domain/wiki] ag_report_line: 0.00 → 1.00
- q036 [domain/wiki] payment: 0.00 → 1.00
- q037 [domain/file] 1012650400: 0.00 → 1.00
- q041 [domain/variant] ais_cat_face_type: 0.00 → 1.00
- q042 [domain/variant] oss_premium: 0.00 → 1.00

Полный JSON: `C:\AIS\AI\Prod\scripts\ais-search\eval\report.json`
