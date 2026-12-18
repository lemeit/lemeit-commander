@echo off
rem lemeit commander grafico: boton luna/sol de la barra.
rem Alterna entre tema oscuro y claro y vuelve a abrir Double Commander
rem (las pestanas se conservan). Va en la carpeta de doublecmd.exe.
setlocal EnableExtensions
if not "%~1"=="min" (
    start "lemeit commander grafico" /min "%~f0" min
    exit /b
)
set "DC=%~dp0doublecmd.exe"
set "AJUSTES=%~dp0settings"
set "CFG=%AJUSTES%\doublecmd.cfg"

rem DarkMode: 1 = sigue a Windows, 2 = oscuro, 3 = claro.
set "MODO=1"
if exist "%CFG%" for /f "tokens=2 delims==" %%M in ('findstr /b /c:"DarkMode=" "%CFG%"') do set "MODO=%%M"
if "%MODO%"=="1" (
    set "MODO=3"
    reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v AppsUseLightTheme 2>nul | find "0x0" >nul && set "MODO=2"
)
if "%MODO%"=="2" (
    set "NUEVO=3"
    set "ICONO=sol"
) else (
    set "NUEVO=2"
    set "ICONO=luna"
)

rem Cerrar Double Commander de forma normal (guarda pestanas y opciones).
taskkill /im doublecmd.exe >nul 2>&1
set /a N=0
:esperar
tasklist /fi "imagename eq doublecmd.exe" 2>nul | find /i "doublecmd.exe" >nul || goto cerrado
set /a N+=1
if %N% geq 30 goto cerrado
ping -n 2 127.0.0.1 >nul
goto esperar

:cerrado
> "%CFG%" (
    echo SplashForm=0
    echo DarkMode=%NUEVO%
)
copy /y "%AJUSTES%\tema-%ICONO%.png" "%AJUSTES%\tema.png" >nul
start "" "%DC%"
exit /b
