<img src="logo/lemeit-commander.svg" alt="lemeit commander" width="96">

# lemeit commander

[![descargas: Releases](https://img.shields.io/badge/descargas-Releases-FF5722?style=flat-square&labelColor=555555)](https://github.com/lemeit/lemeit-commander/releases)
[![texto: 0.4.1](https://img.shields.io/badge/texto-0.4.1-009688?style=flat-square&labelColor=555555)](https://github.com/lemeit/lemeit-commander/releases/tag/texto-v0.4.1)
[![gráfico: 0.2.1](https://img.shields.io/badge/gr%C3%A1fico-0.2.1-009688?style=flat-square&labelColor=555555)](https://github.com/lemeit/lemeit-commander/releases/tag/grafico-v0.2.1)
[![diseño: design.lemeit.ar](https://img.shields.io/badge/dise%C3%B1o-design.lemeit.ar-009688?style=flat-square&labelColor=555555)](https://design.lemeit.ar)
[![licencia: GPL](https://img.shields.io/badge/licencia-GPL-009688?style=flat-square&labelColor=555555)](#créditos-y-licencias)

Gestores de archivos de doble panel para **Windows** y **Debian**, con la
identidad de [design.lemeit.ar](https://design.lemeit.ar): paleta clara y
oscura, tipografía JetBrains Mono e interfaz en español.

Hay dos versiones, cada una en su carpeta:

| Carpeta | Qué es | Basada en | Licencia |
|---|---|---|---|
| [`texto/`](texto/) | Versión de terminal, al estilo Midnight Commander | [GNU Midnight Commander](https://github.com/MidnightCommander/mc) | GPL-3.0 o posterior |
| [`grafico/`](grafico/) | Versión con ventanas, al estilo de los "commander" clásicos, en modo simple | [Double Commander](https://doublecmd.sourceforge.io/) | GPL-2.0 o posterior |

Ninguna de las dos es un fork: usan el programa oficial de cada sistema y le
agregan skins, colores, configuración, lanzadores e integración. Así las
actualizaciones de seguridad de Midnight Commander y Double Commander llegan
solas.

## Cómo se ven

Las dos versiones tienen tema oscuro y claro, como los sitios de lemeit. En la
gráfica se cambia con el botón luna/sol (entre los dos paneles, en la línea de
herramientas), y en la de texto desde el menú **F2**. El programa se vuelve a abrir solo, en las mismas carpetas.

| | Oscuro 🌙 | Claro ☀️ |
|---|---|---|
| **Gráfico** | ![gráfico oscuro](capturas/grafico-oscuro.png) | ![gráfico claro](capturas/grafico-claro.png) |
| **Texto** | ![texto oscuro](capturas/texto-oscuro.png) | ![texto claro](capturas/texto-claro.png) |

| Cambio de tema e idioma (F2) | Acerca de lemeit commander (F1) |
|---|---|
| ![menú F2](capturas/texto-menu-tema.png) | ![acerca de](capturas/texto-acerca.png) |

En la de texto, la ayuda (F1) tiene la sección **Acerca de lemeit commander**.
En la gráfica, el Acerca de es el de Double Commander (menú Ayuda), con sus autores:
cambiarlo requiere recompilar el programa.

Las dos versiones usan el logo de lemeit commander (dos paneles con la L de lemeit)
en los accesos directos, el instalador y el menú de aplicaciones. La ventana abierta
de la versión gráfica muestra el ícono de Double Commander, que está dentro de su
ejecutable.

## Instalar en Debian

Bajá el `.deb` que quieras de [Releases](https://github.com/lemeit/lemeit-commander/releases)
y en la carpeta donde quedó:

```sh
# versión de texto (Debian 12/13, Ubuntu 24.04+)
sudo apt install ./lemeit-commander_0.4.1_all.deb
lmc

# versión gráfica (Debian 13 "trixie" o más nuevo)
sudo apt install ./lemeit-commander-grafico_0.2.1_all.deb
lemeit-dc
```

`apt` instala solo lo que haga falta (`mc`, `doublecmd-gtk`, `fonts-jetbrains-mono`).
Los `.deb` también se pueden armar desde el código con `texto/debian/build-deb.sh`
y `grafico/linux/build-deb.sh`.

## Instalar en Windows 10/11

Bajá el instalador de [Releases](https://github.com/lemeit/lemeit-commander/releases)
y ejecutalo con doble clic:

| Versión | Instalador |
|---|---|
| Texto | `lemeit-commander-0.4.1-windows.exe` (usa mcwin32, el port nativo de Midnight Commander) |
| Gráfico | `lemeit-commander-grafico-0.2.1-windows.exe` (usa Double Commander portable, 64 bits) |

Se instala solo para tu usuario, sin permisos de administrador y sin internet:
el instalador ya trae el programa base oficial, sin modificar, y la fuente
JetBrains Mono. Crea los accesos en el menú Inicio y se desinstala desde
Configuración > Aplicaciones.

Los instaladores todavía no están firmados, así que Windows puede mostrar
"Windows protegió tu PC". Tocá **Más información** y después **Ejecutar de todas formas**.

También se puede instalar a mano desde el código, en PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File texto\windows\install.ps1
powershell -ExecutionPolicy Bypass -File grafico\windows\install.ps1
```

Los instaladores `.exe` se arman en Debian con `instalador-windows/armar.sh`
(necesita el paquete `nsis`). Las fuentes de los programas incluidos están en
[`instalador-windows/FUENTES.txt`](instalador-windows/FUENTES.txt). Los detalles de cada versión (temas,
idioma, opciones) están en [`texto/README.md`](texto/README.md) y
[`grafico/README.md`](grafico/README.md).

## Créditos y licencias

- [GNU Midnight Commander](https://midnight-commander.org/), de sus autores y
  colaboradores, GPL-3.0 o posterior. La ayuda de la versión de texto se genera
  a partir de la ayuda original de MC y conserva sus créditos.
- [mcwin32](https://github.com/adamyg/mcwin32), port de MC para Windows de
  Adam Young, GPL-3.0.
- [Double Commander](https://doublecmd.sourceforge.io/), de Alexander Koblov y
  colaboradores, GPL-2.0 o posterior.
- [JetBrains Mono](https://www.jetbrains.com/lp/mono/), SIL Open Font License 1.1.

La carpeta `texto/` se distribuye bajo GPL-3.0 o posterior (ver
[`LICENSE`](LICENSE)) y la carpeta `grafico/` bajo GPL-2.0 o posterior (ver
[`grafico/LICENSE`](grafico/LICENSE)).
