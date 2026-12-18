@echo off
setlocal EnableExtensions
rem lemeit commander - lanzador para Windows
rem Tema e idioma se eligen desde el menu de usuario (F2) y se guardan en %APPDATA%\lemeit
title lemeit commander
if not defined COLORTERM set "COLORTERM=truecolor"
set "MC_SKIN_USUARIO=%MC_SKIN%"
set "LEMEIT_CONF_W=%APPDATA%\lemeit"
set "LEMEIT_CONF=%LEMEIT_CONF_W:\=/%"
set "LEMEIT_IDIOMA_SH=%~dp0idioma.sh"
set "LEMEIT_IDIOMA_SH=%LEMEIT_IDIOMA_SH:\=/%"
set "LEMEIT_TEMA_SH=%~dp0tema.sh"
set "LEMEIT_TEMA_SH=%LEMEIT_TEMA_SH:\=/%"
set "PATH=%~dp0;%PATH%"
set ARGS=%*

:inicio
del "%LEMEIT_CONF_W%\reiniciar" 2>nul
set "IDIOMA=es"
if exist "%LEMEIT_CONF_W%\idioma" for /f "usebackq delims=" %%I in ("%LEMEIT_CONF_W%\idioma") do set "IDIOMA=%%I"
if /i "%IDIOMA%"=="en" (set "LANGUAGE=en") else (set "LANGUAGE=es")
set "TEMA=oscuro"
if exist "%LEMEIT_CONF_W%\tema" for /f "usebackq delims=" %%T in ("%LEMEIT_CONF_W%\tema") do set "TEMA=%%T"
if /i "%TEMA%"=="claro" (set "MC_SKIN=lemeit-light16M") else (set "MC_SKIN=lemeit-dark16M")
if defined MC_SKIN_USUARIO set "MC_SKIN=%MC_SKIN_USUARIO%"

"%~dp0mc.exe" %ARGS%
set "ESTADO=%ERRORLEVEL%"
if not exist "%LEMEIT_CONF_W%\reiniciar" exit /b %ESTADO%

rem Cambio de idioma o de tema: reabrir en las mismas carpetas.
set "R1="
set "R2="
for /f "usebackq delims=" %%L in ("%LEMEIT_CONF_W%\reiniciar") do (
    if not defined R1 (set "R1=%%L") else if not defined R2 set "R2=%%L"
)
set ARGS="%R1%"
if defined R2 set ARGS="%R1%" "%R2%"
goto inicio
