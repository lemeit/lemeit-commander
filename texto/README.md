# lemeit commander

[![versión: 0.4.1](https://img.shields.io/badge/versi%C3%B3n-0.4.1-FF5722?style=flat-square&labelColor=555555)](https://github.com/lemeit/lemeit-commander/releases/tag/texto-v0.4.1)
[![motor: Midnight Commander](https://img.shields.io/badge/motor-Midnight%20Commander-009688?style=flat-square&labelColor=555555)](https://github.com/MidnightCommander/mc)
[![licencia: GPL-3.0-or-later](https://img.shields.io/badge/licencia-GPL--3.0--or--later-009688?style=flat-square&labelColor=555555)](LICENSE)

Gestor de archivos de doble panel para **Windows** y **Debian**, basado en
[GNU Midnight Commander](https://github.com/MidnightCommander/mc) (GPL-3) y
vestido con la identidad de [design.lemeit.ar](https://design.lemeit.ar).

No es un fork del codigo de MC: usa el MC oficial de cada sistema y le agrega
skins, lanzador e integracion. Asi las actualizaciones de seguridad de MC
llegan solas.

| Sistema | Motor | Como se instala |
|---|---|---|
| Debian 12/13, Ubuntu 24.04+ | paquete `mc` de Debian | `.deb` propio que depende de `mc` |
| Windows 10/11 | [mcwin32](https://github.com/adamyg/mcwin32) 4.8.33 (port nativo, sin WSL ni Cygwin) | `windows\install.ps1`, sin admin |

## Que incluye

- `skins/lemeit-dark16M.ini` y `skins/lemeit-light16M.ini`: skins de 24 bits con
  los tokens de `lemeit-theme.css` (fondo `#1A1612`/`#FAF7F2`, acento
  `#D9691F`/`#9B3D00`, estados good/moderate/bad, teal `#009688`).
- Lanzador `lemeit-commander` (alias `lmc`).
- Cambio de tema desde el programa: **F2** (menu de usuario) > "☀ Tema claro"
  o "☾ Tema oscuro". Se reabre solo en las mismas carpetas (en Windows, salí
  con F10). También `LEMEIT_TEMA=claro lmc`.
- Cambio de idioma desde el programa: **F2** (menu de usuario) >
  "Idioma: Español" o "Language: English". Arranca en español por defecto.
- Ayuda (F1) con la sección "Acerca de lemeit commander": qué aporta lemeit,
  links y créditos.

| Oscuro | Claro |
|---|---|
| ![oscuro](../capturas/texto-oscuro.png) | ![claro](../capturas/texto-claro.png) |
- Debian: entrada en el menu de aplicaciones.
- Windows: acceso en el menu Inicio, `lmc` en el PATH y perfil de Windows
  Terminal con esquema de colores lemeit y fuente JetBrains Mono.

## Debian

Con el `.deb` de [Releases](https://github.com/lemeit/lemeit-commander/releases):

    sudo apt install ./lemeit-commander_0.4.1_all.deb
    lmc

O armándolo desde esta carpeta:

    sudo apt install mc dpkg-dev
    sh debian/build-deb.sh            # genera dist/lemeit-commander_0.4.1_all.deb
    sudo apt install ./dist/lemeit-commander_0.4.1_all.deb

## Windows

Lo más fácil: bajá `lemeit-commander-0.4.1-windows.exe` de
[Releases](https://github.com/lemeit/lemeit-commander/releases) y ejecutalo con doble clic.
Si Windows avisa que protegió tu PC, tocá **Más información** y **Ejecutar de todas formas**.

O a mano, en PowerShell desde esta carpeta:

    powershell -ExecutionPolicy Bypass -File windows\install.ps1
    # o con tema claro:
    powershell -ExecutionPolicy Bypass -File windows\install.ps1 -Tema claro

Despues: menu Inicio > "lemeit commander", o `lmc` en una terminal nueva.
Usa Windows Terminal: la consola clasica (conhost) no muestra bien los colores
de 24 bits.

## Identidad propia

- Ayuda (F1) con el logo y los textos de lemeit commander, en español e inglés.
  Se genera desde la ayuda original de MC con `comun/marca-ayuda.pl` y conserva
  los créditos a GNU Midnight Commander, sus autores y la licencia GPL.
- Título de ventana "lemeit commander".
- Debian: la ayuda original de mc se desvía con `dpkg-divert` (queda como
  `mc.hlp*.mc-original`) y se regenera sola cuando se actualiza mc. Al
  desinstalar lemeit-commander vuelve la original. Nota: el comando `mc` a
  secas también muestra la ayuda de lemeit.
- Siguen diciendo "Midnight Commander": `mc --version` y el nombre del
  ejecutable. Cambiarlos requiere compilar un fork.

## Idioma

Apreta **F2** y elegi "Idioma: Español" (`e`) o "Language: English" (`i`).
La eleccion queda guardada (`~/.config/lemeit/idioma` en Debian,
`%APPDATA%\lemeit\idioma` en Windows).

- Debian: el programa se cierra y se vuelve a abrir solo en las mismas carpetas.
  Para el español hace falta un locale es_* (`sudo dpkg-reconfigure locales`).
- Windows: despues de elegir, sali con F10 y se vuelve a abrir solo.

## Licencia

GPL-3.0-or-later, igual que Midnight Commander.
