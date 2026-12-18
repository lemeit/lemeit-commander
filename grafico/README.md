# lemeit commander gráfico

[![versión: 0.2.0](https://img.shields.io/badge/versi%C3%B3n-0.2.0-FF5722?style=flat-square&labelColor=555555)](https://github.com/lemeit/lemeit-commander/releases/tag/grafico-v0.2.0)
[![motor: Double Commander](https://img.shields.io/badge/motor-Double%20Commander-009688?style=flat-square&labelColor=555555)](https://doublecmd.sourceforge.io/)
[![licencia: GPL-2.0-or-later](https://img.shields.io/badge/licencia-GPL--2.0--or--later-009688?style=flat-square&labelColor=555555)](LICENSE)

Gestor de archivos gráfico de doble panel, al estilo de los "commander" clásicos,
para **Windows** y **Debian**, con la identidad de [design.lemeit.ar](https://design.lemeit.ar):
paleta clara y oscura, tipografía JetBrains Mono e interfaz en español.

Está basado en [Double Commander](https://doublecmd.sourceforge.io/) (software libre, GPL-2),
que ya trae lo que se espera de un gestor así: dos paneles, pestañas, F3 a F8 para
ver, editar, copiar, mover, crear carpeta y borrar, comprimir y descomprimir, FTP/SFTP,
renombrado múltiple, búsqueda y sincronización de carpetas. Este proyecto no modifica
el programa: le pone la configuración, los colores y el tema lemeit.

| Oscuro | Claro |
|---|---|
| ![oscuro](../capturas/grafico-oscuro.png) | ![claro](../capturas/grafico-claro.png) |

## Qué cambia respecto de Double Commander tal cual

- Paneles con la paleta lemeit (fondo `#1A1612` / `#FAF7F2`, acento `#D9691F` / `#9B3D00`),
  filas alternadas, cursor naranja y ruta activa resaltada.
- Colores por tipo de archivo: carpetas, ejecutables, comprimidos, código, imágenes,
  audio y video, documentos, bases de datos y temporales (los mismos que la versión de texto).
- JetBrains Mono en paneles, visor, editor y consola.
- Interfaz y títulos de columnas en español.
- Botón luna/sol en la barra para pasar de tema oscuro a claro (se reabre solo, con las mismas
  pestañas), y botón ⓘ con la página "Acerca de lemeit commander gráfico".
- Modo simple: barra con solo esos dos botones, sin botones de discos, sin línea de comandos,
  pestañas solo cuando abrís más de una, y columnas Nombre, Ext, Tamaño y Fecha
  (la de Nombre ocupa el ancho libre, fecha corta dd/mm/aa). Todo se vuelve a
  activar desde Configuración > Opciones > Disposición.
- Iconos de 16 px y filas compactas, ocultos atenuados, orden natural.
- En Debian, menús, diálogos y barras también con los colores lemeit (tema GTK propio).
- En Windows, el modo claro/oscuro sigue al de Windows (o se fuerza).

## Debian (13 "trixie" o más nuevo)

```sh
# bajá el .deb de https://github.com/lemeit/lemeit-commander/releases
sudo apt install ./lemeit-commander-grafico_0.2.0_all.deb
lemeit-dc                    # o "lemeit commander gráfico" en el menú
lemeit-dc --tema claro       # cambia de tema y lo recuerda
lemeit-dc --reinstalar       # vuelve a la configuración lemeit original
```

Depende de `doublecmd-gtk` (1.1 o más nuevo) y `fonts-jetbrains-mono`, que `apt` instala solos.
Debian 12 trae Double Commander 1.0, que no lee los colores nuevos: ahí conviene instalar
Double Commander desde su [repositorio oficial](https://software.opensuse.org/download.html?project=home:Alexx2000&package=doublecmd-gtk).

La configuración queda en `~/.config/lemeit-commander-grafico/` y no toca la de un
Double Commander que ya tengas.

## Windows 10/11 (64 bits)

Lo más fácil: bajá `lemeit-commander-grafico-0.2.0-windows.exe` de
[Releases](https://github.com/lemeit/lemeit-commander/releases) y ejecutalo con doble clic.
Si Windows avisa que protegió tu PC, tocá **Más información** y **Ejecutar de todas formas**.

O a mano, en PowerShell desde esta carpeta:

```powershell
powershell -ExecutionPolicy Bypass -File windows\install.ps1
powershell -ExecutionPolicy Bypass -File windows\install.ps1 -Tema oscuro   # o claro / auto
```

Descarga Double Commander 1.2.12 portable (verifica el SHA-256), lo deja en
`%LOCALAPPDATA%\Programs\lemeit-commander-grafico`, instala JetBrains Mono para tu usuario
y crea accesos en el menú Inicio y el Escritorio. No pide permisos de administrador.

## Para modificar los colores

Los colores salen de `tools/generar.py` (tokens de `lemeit-theme.css`). Después de cambiarlos:

```sh
python3 tools/generar.py      # regenera config/ y linux/gtkrc-*
sh linux/build-deb.sh         # rearma el .deb
```

## Licencia

GPL-2 o posterior, como Double Commander.
