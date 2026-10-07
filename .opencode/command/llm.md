---
description: Открывает DLLM — диалоговое окно со списком всех моделей ИИ, их характеристиками и статусом доступности. Формат: DLLM.
---

# DLLM

Запусти C#-сервис DLLM (окно откроется сразу, консоли нет):

```
powershell -NoLogo -Command "Start-Process 'C:\AIS\AI\Prod\scripts\Show-LLMs.exe'"
```

Сообщи пользователю, что окно DLLM открыто.

## Данные сервиса

Список моделей и характеристики берутся из `C:\AIS\AI\Prod\config\llm_models.json` (каталог проверенных рабочих моделей с рейтингами PB/SQL). Исходник C#: `C:\AIS\AI\Prod\scripts\Show-LLMs-CS\`.
