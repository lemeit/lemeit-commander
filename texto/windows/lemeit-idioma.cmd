@echo off
rem lemeit commander (Windows): cambia el idioma y reabre el programa.
rem Lo llama el menu de usuario (F2). Uso: lemeit-idioma.cmd es|en
setlocal
if /i not "%~1"=="es" if /i not "%~1"=="en" exit /b 1
if not exist "%APPDATA%\lemeit" mkdir "%APPDATA%\lemeit"
> "%APPDATA%\lemeit\idioma" echo %~1
> "%APPDATA%\lemeit\reiniciar" echo %CD%
taskkill /im mc.exe /f >nul 2>&1
exit /b 0
