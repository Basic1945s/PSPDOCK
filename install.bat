@echo off
mkdir "%LOCALAPPDATA%\PSPDock" 2>nul
copy /Y "%~dp0psp-dock.ps1" "%LOCALAPPDATA%\PSPDock\" || (echo psp-dock.ps1 must be in the same folder. & pause & exit /b 1)
powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Startup')+'\PSP Dock.lnk'); $s.TargetPath='powershell.exe'; $s.Arguments='-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File \"'+$env:LOCALAPPDATA+'\PSPDock\psp-dock.ps1\"'; $s.WindowStyle=7; $s.Save(); Start-Process $s.FullName"
echo Done. PSP Dock is now running.
pause
