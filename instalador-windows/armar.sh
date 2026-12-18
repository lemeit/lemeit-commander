#!/bin/sh
# Arma los instaladores .exe de Windows en dist/ (necesita makensis: apt install nsis).
set -e
cd "$(dirname "$0")"
RAIZ="$(cd .. && pwd)"
mkdir -p "$RAIZ/dist"
armar() { # carpeta version nombre salida
  makensis -V2 -DCARPETA="$1" -DVERSION="$2" -DNOMBRE="$3" \
    -DSALIDA="$RAIZ/dist/$4" -DORIGEN="$RAIZ/$1" instalador.nsi
  echo "-> dist/$4"
}
armar texto   0.3.0 "lemeit commander"         lemeit-commander-0.3.0-windows.exe
armar grafico 0.1.0 "lemeit commander grafico" lemeit-commander-grafico-0.1.0-windows.exe
