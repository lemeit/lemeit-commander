@echo off
rem lemeit commander (Windows): cambia el tema y reabre el programa.
rem Lo llama el menu de usuario (F2). Uso: lemeit-tema.cmd claro|oscuro
setlocal
if /i not "%~1"=="claro" if /i not "%~1"=="oscuro" exit /b 1
if not exist "%APPDATA%\lemeit" mkdir "%APPDATA%\lemeit"
> "%APPDATA%\lemeit\tema" echo %~1
> "%APPDATA%\lemeit\reiniciar" echo %CD%
rem Cerrar mc.exe: lmc lo vuelve a abrir solo, en la misma carpeta, con el tema nuevo.
taskkill /im mc.exe /f >nul 2>&1
exit /b 0
