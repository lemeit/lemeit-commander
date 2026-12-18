#!/bin/sh
# Arma los instaladores .exe de Windows en dist/.
# Necesita: makensis (apt install nsis), curl, unzip, sha256sum.
# Los programas base (mcwin32 y Double Commander) y la fuente JetBrains Mono se
# bajan acá, se verifica su SHA-256 y quedan DENTRO del instalador: el .exe no
# descarga nada ni ejecuta PowerShell, así el antivirus no lo confunde.
set -e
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
cp "$RAIZ"/texto/windows/ayuda/mc.hlp* "$T/app/share/help/"
cp "$RAIZ/texto/comun/idioma.sh" "$T/app/"
sed 's/__SKIN__/lemeit-dark16M/' "$RAIZ/texto/windows/lmc.cmd" | sed 's/$/\r/' > "$T/app/lmc.cmd"
cp "$AQUI/FUENTES.txt" "$T/app/"
# menú de usuario (F2): inicial = bloque de idioma + menú de MC; agregado = salto + bloque
cat "$RAIZ/texto/comun/menu-idioma.txt" "$T/app/etc/mc.menu" > "$T/extra/menu-inicial"
{ printf '\n'; cat "$RAIZ/texto/comun/menu-idioma.txt"; } > "$T/extra/menu-agregado"
printf '[Layout]\nxterm_title=false\n' > "$T/extra/ini"
# lmc en una carpeta que ya está en el PATH del usuario
printf '@"%%LOCALAPPDATA%%\\Programs\\lemeit-commander\\lmc.cmd" %%*\r\n' > "$T/extra/lmc.cmd"
python3 -I "$AQUI/fragmento-terminal.py" > "$T/extra/lemeit.json"

# --- grafico (Double Commander) ---
G="$B/grafico"; mkdir -p "$G"
unzip -q "$B/descargas/dc.zip" -d "$G"          # deja $G/doublecmd
cp "$AQUI/FUENTES.txt" "$G/doublecmd/"
cp "$RAIZ"/grafico/config/windows/doublecmd.xml "$RAIZ"/grafico/config/windows/colors.json "$G/"

armar() { # nsi carpeta version salida
  makensis -V2 -DVERSION="$3" -DB="$B" -DRAIZ="$RAIZ" -DSALIDA="$RAIZ/dist/$4" "$1"
  echo "-> dist/$4"
}
armar texto.nsi   texto   0.3.0 lemeit-commander-0.3.0-windows.exe
armar grafico.nsi grafico 0.1.0 lemeit-commander-grafico-0.1.0-windows.exe
