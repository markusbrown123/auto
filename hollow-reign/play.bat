@echo off
rem Hollow Reign: play the game from this folder on this PC. Separate from the render worker: it only asks the worker
rem to wait (a "pause" file) and frees the GPU from the local AI model while you play.
rem Godot: set HR_GODOT to your Godot 4.6 exe if it is not at the path below.
setlocal
if "%HR_GODOT%"=="" set "HR_GODOT=C:\Godot\Godot_v4.6-stable_win64.exe"
if not exist "%HR_GODOT%" set "HR_GODOT=C:\Godot\Godot_v4.6-stable_win64_console.exe"
if not exist "%HR_GODOT%" (echo Godot 4.6 not found. Set HR_GODOT to its .exe & pause & exit /b 1)
if not exist "%USERPROFILE%\hr-worker" mkdir "%USERPROFILE%\hr-worker"
echo playing > "%USERPROFILE%\hr-worker\pause"
where ollama >nul 2>nul && ollama stop qwen2.5-coder:14b >nul 2>nul
cd /d "%~dp0"
if not exist ".godot\imported" (
  echo First start: importing the game's files, a few minutes...
  "%HR_GODOT%" --headless --path . --import
)
"%HR_GODOT%" --path . %*
del "%USERPROFILE%\hr-worker\pause" >nul 2>nul
endlocal
