#!/bin/sh
# Arma los instaladores .exe de Windows en dist/.
# Necesita: makensis (apt install nsis), curl, unzip, sha256sum, rsvg-convert y
# python3 con LIEF (pip install lief) para el ícono de Double Commander.
# Los programas base (mcwin32 y Double Commander) y la fuente JetBrains Mono se
# bajan acá, se verifica su SHA-256 y quedan DENTRO del instalador: el .exe no
# descarga nada ni ejecuta PowerShell, así el antivirus no lo confunde.
set -e
VERSION_TEXTO=0.4.2
VERSION_GRAFICO=0.2.2
cd "$(dirname "$0")"
AQUI="$(pwd)"
RAIZ="$(cd .. && pwd)"
B="$AQUI/build"
rm -rf "$B"; mkdir -p "$B/descargas" "$RAIZ/dist"

bajar() { # url archivo sha256
  curl -fsSL -o "$B/descargas/$2" "$1"
  echo "$3  $B/descargas/$2" | sha256sum -c --quiet
}
bajar https://github.com/adamyg/mcwin32/releases/download/4.8.33.236/mcwin32-build236.zip mc.zip \
  f7f169ff80848e6b00f93c86b915f6256cc18634261e54c9c44e5bb623d17c78
bajar https://github.com/doublecmd/doublecmd/releases/download/v1.2.12/doublecmd-1.2.12.x86_64-win64.zip dc.zip \
  7fe970e9d40d24bfe447f2bad9cc314155d1212973ecd5a124e920b01e4c4026
F=https://raw.githubusercontent.com/JetBrains/JetBrainsMono/v2.304/fonts/ttf
mkdir -p "$B/fuentes"
curl -fsSL -o "$B/fuentes/JetBrainsMono-Regular.ttf" $F/JetBrainsMono-Regular.ttf
curl -fsSL -o "$B/fuentes/JetBrainsMono-Bold.ttf"    $F/JetBrainsMono-Bold.ttf
curl -fsSL -o "$B/fuentes/JetBrainsMono-Italic.ttf"  $F/JetBrainsMono-Italic.ttf

# --- texto (mcwin32) ---
T="$B/texto"; mkdir -p "$T/app" "$T/extra"
unzip -q "$B/descargas/mc.zip" -d "$T/app"
cp "$RAIZ"/texto/skins/lemeit-*.ini "$T/app/share/skins/"
# Ayuda (F1) con la marca lemeit, generada desde la ayuda de esta version de mcwin32.
for par in "en mc.hlp" "es mc.hlp.es"; do
  set -- $par
  LEMEIT_VERSION=$VERSION_TEXTO perl "$RAIZ/texto/comun/marca-ayuda.pl" "$1" \
    "$T/app/share/help/$2" "$T/app/share/help/$2.lemeit"
  mv "$T/app/share/help/$2.lemeit" "$T/app/share/help/$2"
done
set --
cp "$RAIZ/texto/comun/idioma.sh" "$RAIZ/texto/comun/tema.sh" "$T/app/"
sed 's/$/\r/' "$RAIZ/texto/windows/lmc.cmd" > "$T/app/lmc.cmd"
# Cambio de tema e idioma desde F2: scripts de cmd (no dependen de busybox ni de rutas con acentos).
for c in lemeit-tema lemeit-idioma; do
  tr -d '\r' < "$RAIZ/texto/windows/$c.cmd" | sed 's/$/\r/' > "$T/app/$c.cmd"
done
cp "$AQUI/FUENTES.txt" "$T/app/"
# menú de usuario (F2): inicial = bloque de idioma + menú de MC; agregado = salto + bloque
{ grep '^shell_patterns=' "$T/app/etc/mc.menu" | tr -d '\r'
  cat "$RAIZ/texto/windows/menu-tema.txt" "$RAIZ/texto/windows/menu-idioma.txt"
  grep -v '^shell_patterns=' "$T/app/etc/mc.menu"; } > "$T/extra/menu-inicial"
for b in tema idioma; do
  { printf '\n'; cat "$RAIZ/texto/windows/menu-$b.txt"; } > "$T/extra/menu-agregado-$b"
done
printf '[Layout]\nxterm_title=false\n' > "$T/extra/ini"
# lmc en una carpeta que ya está en el PATH del usuario
printf '@"%%LOCALAPPDATA%%\\Programs\\lemeit-commander\\lmc.cmd" %%*\r\n' > "$T/extra/lmc.cmd"
python3 -I "$AQUI/fragmento-terminal.py" > "$T/extra/lemeit.json"

# --- grafico (Double Commander) ---
G="$B/grafico"; mkdir -p "$G"
unzip -q "$B/descargas/dc.zip" -d "$G"          # deja $G/doublecmd
cp "$AQUI/FUENTES.txt" "$G/doublecmd/"
# Logo lemeit en la ventana y la barra de tareas: se cambian solo los recursos de ícono
# de doublecmd.exe (el programa no se recompila ni se modifica en nada más).
python3 -I "$AQUI/cambiar-icono.py" "$G/doublecmd/doublecmd.exe" "$G/doublecmd.exe" "$RAIZ/logo/lemeit-commander.ico"
mv "$G/doublecmd.exe" "$G/doublecmd/doublecmd.exe"
VE="$G/doublecmd/pixmaps/mainicon/visualelements"
rsvg-convert -w 150 -h 150 "$RAIZ/logo/lemeit-commander.svg" -o "$VE/doublecmd-150x150.png"
rsvg-convert -w 70 -h 70 "$RAIZ/logo/lemeit-commander.svg" -o "$VE/doublecmd-70x70.png"
sed -i "s/ForegroundText='light'/ForegroundText='dark'/; s/#3A75C4/#FAF7F2/" "$G/doublecmd/doublecmd.visualelementsmanifest.xml"
cp "$RAIZ"/grafico/config/windows/doublecmd.xml "$RAIZ"/grafico/config/windows/colors.json "$G/"
cp "$RAIZ/grafico/windows/cambiar-tema.cmd" "$G/doublecmd/"
cp "$RAIZ"/grafico/iconos/tema-luna.png "$RAIZ"/grafico/iconos/tema-sol.png "$G/"

armar() { # nsi carpeta version salida
  makensis -V2 -DVERSION="$3" -DB="$B" -DRAIZ="$RAIZ" -DSALIDA="$RAIZ/dist/$4" "$1"
  echo "-> dist/$4"
}
armar texto.nsi   texto   $VERSION_TEXTO lemeit-commander-$VERSION_TEXTO-windows.exe
armar grafico.nsi grafico $VERSION_GRAFICO lemeit-commander-grafico-$VERSION_GRAFICO-windows.exe
