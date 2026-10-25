@echo off
rem Show-LLMAnswer - DO "OTVET LLM" (STANDART3, C# WPF) - pokazyvaet vyvod LLM dlya polzovatelya
set "EXE=%~dp0..\scripts\Show-LLMAnswer.exe"
if not exist "%EXE%" goto nobuild
start "" "%EXE%" %*
exit /b 0
:nobuild
echo EXE not found: %EXE%
echo Build: dotnet publish C:\AIS\AI\Prod\scripts\Show-LLMAnswer-CS -c Release -r win-x64 --self-contained false -p:PublishSingleFile=true -o C:\AIS\AI\Prod\scripts\Show-LLMAnswer-CS\publish
pause
exit /b 1