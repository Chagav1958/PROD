' VBS Launcher for STANDART2 (GOVT-13): pythonw Prod-GUI_STANDART2.pyw
' Safe: Shell.Application, no WScript.Shell.
Dim fso, pyw, script
Set fso = CreateObject("Scripting.FileSystemObject")
pyw = "C:\AIS\AI\Prod\scripts\ais_objects_mcp\.venv\Scripts\pythonw.exe"
If Not fso.FileExists(pyw) Then pyw = "pythonw"
script = fso.GetAbsolutePathName(fso.GetParentFolderName(WScript.ScriptFullName) & "\Prod-GUI_STANDART2.pyw")
Set objShell = CreateObject("Shell.Application")
objShell.ShellExecute pyw, """" & script & """", "", "open", 1
