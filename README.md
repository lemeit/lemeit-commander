# lemeit commander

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

| Texto (oscuro) | Gráfico (oscuro) |
|---|---|
| ![texto](texto/captura-oscuro.png) | ![gráfico](grafico/captura-simple-oscuro.png) |

## Instalar en Debian

Bajá el `.deb` que quieras de [Releases](https://github.com/lemeit/lemeit-commander/releases)
y en la carpeta donde quedó:

```sh
# versión de texto (Debian 12/13, Ubuntu 24.04+)
sudo apt install ./lemeit-commander_0.3.0_all.deb
lmc

# versión gráfica (Debian 13 "trixie" o más nuevo)
sudo apt install ./lemeit-commander-grafico_0.1.0_all.deb
lemeit-dc
```

`apt` instala solo lo que haga falta (`mc`, `doublecmd-gtk`, `fonts-jetbrains-mono`).
Los `.deb` también se pueden armar desde el código con `texto/debian/build-deb.sh`
y `grafico/linux/build-deb.sh`.

## Instalar en Windows 10/11

Bajá el código (botón **Code > Download ZIP**, o `git clone`), descomprimilo y
en PowerShell, desde esa carpeta:

```powershell
# versión de texto (usa mcwin32, el port nativo de Midnight Commander)
powershell -ExecutionPolicy Bypass -File texto\windows\install.ps1

# versión gráfica (usa Double Commander portable)
powershell -ExecutionPolicy Bypass -File grafico\windows\install.ps1
```

Ninguno pide permisos de administrador. Crean accesos en el menú Inicio.
Los detalles de cada uno (temas, idioma, opciones) están en
[`texto/README.md`](texto/README.md) y [`grafico/README.md`](grafico/README.md).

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
