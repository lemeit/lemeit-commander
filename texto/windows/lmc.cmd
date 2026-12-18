@echo off
setlocal EnableExtensions
rem lemeit commander - lanzador para Windows
rem El idioma se elige desde el menu de usuario (F2) y se guarda en %APPDATA%\lemeit\idioma
title lemeit commander
if not defined COLORTERM set "COLORTERM=truecolor"
if not defined MC_SKIN set "MC_SKIN=__SKIN__"
set "LEMEIT_CONF_W=%APPDATA%\lemeit"
set "LEMEIT_CONF=%LEMEIT_CONF_W:\=/%"
set "LEMEIT_IDIOMA_SH=%~dp0idioma.sh"
set "LEMEIT_IDIOMA_SH=%LEMEIT_IDIOMA_SH:\=/%"
set ARGS=%*

:inicio
del "%LEMEIT_CONF_W%\reiniciar" 2>nul
set "IDIOMA=es"
if exist "%LEMEIT_CONF_W%\idioma" for /f "usebackq delims=" %%I in ("%LEMEIT_CONF_W%\idioma") do set "IDIOMA=%%I"
if /i "%IDIOMA%"=="en" (set "LANGUAGE=en") else (set "LANGUAGE=es")

"%~dp0mc.exe" %ARGS%
set "ESTADO=%ERRORLEVEL%"
if not exist "%LEMEIT_CONF_W%\reiniciar" exit /b %ESTADO%

rem Cambio de idioma: reabrir en las mismas carpetas.
set "R1="
set "R2="
for /f "usebackq delims=" %%L in ("%LEMEIT_CONF_W%\reiniciar") do (
    if not defined R1 (set "R1=%%L") else if not defined R2 set "R2=%%L"
)
set ARGS="%R1%"
if defined R2 set ARGS="%R1%" "%R2%"
goto inicio
