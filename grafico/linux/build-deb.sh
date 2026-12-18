#!/bin/sh
# Genera lemeit-commander-grafico_<version>_all.deb
# Uso: sh linux/build-deb.sh   (desde la raiz del proyecto; requiere dpkg-deb)
set -eu
MAINTAINER="${MAINTAINER:-lemeit <root@localhost>}"
VERSION="${VERSION:-0.2.1}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${OUT:-$ROOT/dist}"
PKG=lemeit-commander-grafico
STAGE="$(mktemp -d)"
chmod 0755 "$STAGE"
trap 'rm -rf "$STAGE"' EXIT

install -d "$STAGE/DEBIAN" "$STAGE/usr/bin" "$STAGE/usr/share/$PKG/config" \
    "$STAGE/usr/share/applications" "$STAGE/usr/share/doc/$PKG"
install -m 0755 "$ROOT/linux/lemeit-dc" "$STAGE/usr/bin/lemeit-dc"
install -m 0755 "$ROOT/linux/cambiar-tema" "$STAGE/usr/share/$PKG/cambiar-tema"
install -m 0644 "$ROOT"/iconos/tema-*.png "$STAGE/usr/share/$PKG/"
install -D -m 0644 "$ROOT/../logo/lemeit-commander.svg" "$STAGE/usr/share/icons/hicolor/scalable/apps/lemeit-commander-grafico.svg"
install -D -m 0644 "$ROOT/../logo/lemeit-commander-48.png" "$STAGE/usr/share/icons/hicolor/48x48/apps/lemeit-commander-grafico.png"
install -D -m 0644 "$ROOT/../logo/lemeit-commander-256.png" "$STAGE/usr/share/icons/hicolor/256x256/apps/lemeit-commander-grafico.png"
install -m 0644 "$ROOT"/config/linux/* "$STAGE/usr/share/$PKG/config/"
install -m 0644 "$ROOT"/linux/gtkrc-lemeit-* "$STAGE/usr/share/$PKG/"
install -m 0644 "$ROOT/linux/$PKG.desktop" "$STAGE/usr/share/applications/"
install -m 0644 "$ROOT/README.md" "$STAGE/usr/share/doc/$PKG/README.md"
cat > "$STAGE/usr/share/doc/$PKG/copyright" <<COPY
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: $PKG
Files: *
Copyright: 2026 lemeit
License: GPL-2+
 Configuracion, temas y lanzador para Double Commander (GPL-2+).
 Ver /usr/share/common-licenses/GPL-2.
COPY

cat > "$STAGE/DEBIAN/control" <<CTRL
Package: $PKG
Version: $VERSION
Section: utils
Priority: optional
Architecture: all
Depends: doublecmd-gtk (>= 1.1.0), fonts-jetbrains-mono
Maintainer: $MAINTAINER
Homepage: https://design.lemeit.ar
Description: Gestor de archivos grafico de doble panel con la identidad de lemeit
 Double Commander en espanol, con la paleta clara y oscura y la tipografia
 JetBrains Mono de design.lemeit.ar. Incluye lanzador (lemeit-dc), tema GTK
 para las ventanas y colores por tipo de archivo.
CTRL

mkdir -p "$OUT"
dpkg-deb --root-owner-group --build "$STAGE" "$OUT/${PKG}_${VERSION}_all.deb"
