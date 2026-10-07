@echo off
rem Сервис обновления сокращений (кнопка "Обновить" в ДО).
rem Простой лаунчер: без base64, без Bypass, без скрытия (безопасно для антивируса).
python "%~dp0update_abbreviations.py" %*
if not "%1"=="--no-pause" pause
