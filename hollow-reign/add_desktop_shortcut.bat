@echo off
rem Puts a "Hollow Reign" shortcut on your desktop that starts play.bat in this folder. Run it once (double-click).
rem It is your own copy of the game, separate from the render worker's.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Desktop')+'\Hollow Reign.lnk'); $s.TargetPath='%~dp0play.bat'; $s.WorkingDirectory='%~dp0'; $s.WindowStyle=7; $s.Description='Play Hollow Reign'; $s.Save()"
echo A "Hollow Reign" shortcut is now on your desktop.
pause
