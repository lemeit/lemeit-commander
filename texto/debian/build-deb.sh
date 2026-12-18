#!/bin/sh
# Genera lemeit-commander_<version>_all.deb (depende del paquete mc de Debian).
# Uso: sh debian/build-deb.sh   (desde la raiz del proyecto; requiere dpkg-deb)
set -eu
MAINTAINER="${MAINTAINER:-lemeit <root@localhost>}"
VERSION="${VERSION:-0.4.2}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${OUT:-$ROOT/dist}"
STAGE="$(mktemp -d)"
chmod 0755 "$STAGE"
trap 'rm -rf "$STAGE"' EXIT

install -d "$STAGE/DEBIAN" "$STAGE/usr/bin" "$STAGE/usr/share/mc/skins" \
    "$STAGE/usr/share/applications" "$STAGE/usr/share/doc/lemeit-commander" \
    "$STAGE/usr/share/lemeit-commander"
install -m 0755 "$ROOT/debian/lemeit-commander" "$STAGE/usr/bin/lemeit-commander"
ln -s lemeit-commander "$STAGE/usr/bin/lmc"
install -m 0755 "$ROOT/comun/idioma.sh" "$STAGE/usr/share/lemeit-commander/idioma.sh"
install -m 0755 "$ROOT/comun/tema.sh" "$STAGE/usr/share/lemeit-commander/tema.sh"
sed "s/{LEMEIT_VERSION} \/\/ ''/{LEMEIT_VERSION} \/\/ '$VERSION'/" "$ROOT/comun/marca-ayuda.pl" > "$STAGE/usr/share/lemeit-commander/marca-ayuda.pl"
chmod 0644 "$STAGE/usr/share/lemeit-commander/marca-ayuda.pl"
install -m 0755 "$ROOT/debian/postinst" "$ROOT/debian/postrm" "$STAGE/DEBIAN/"
install -m 0644 "$ROOT/debian/triggers" "$STAGE/DEBIAN/triggers"
install -m 0644 "$ROOT/comun/menu-idioma.txt" "$ROOT/comun/menu-tema.txt" "$STAGE/usr/share/lemeit-commander/"
install -m 0644 "$ROOT"/skins/lemeit-*.ini "$STAGE/usr/share/mc/skins/"
install -D -m 0644 "$ROOT/../logo/lemeit-commander.svg" "$STAGE/usr/share/icons/hicolor/scalable/apps/lemeit-commander.svg"
install -D -m 0644 "$ROOT/../logo/lemeit-commander-48.png" "$STAGE/usr/share/icons/hicolor/48x48/apps/lemeit-commander.png"
install -D -m 0644 "$ROOT/../logo/lemeit-commander-256.png" "$STAGE/usr/share/icons/hicolor/256x256/apps/lemeit-commander.png"
install -m 0644 "$ROOT/debian/lemeit-commander.desktop" "$STAGE/usr/share/applications/"
install -m 0644 "$ROOT/README.md" "$STAGE/usr/share/doc/lemeit-commander/README.md"
cat > "$STAGE/usr/share/doc/lemeit-commander/copyright" <<COPY
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: lemeit-commander
Files: *
Copyright: 2026 lemeit
License: GPL-3+
 Skins y lanzador para GNU Midnight Commander (GPL-3+).
 Ver /usr/share/common-licenses/GPL-3.
COPY

cat > "$STAGE/DEBIAN/control" <<CTRL
Package: lemeit-commander
Version: $VERSION
Section: utils
Priority: optional
Architecture: all
Depends: mc (>= 3:4.8.29), perl-base
Maintainer: $MAINTAINER
Homepage: https://design.lemeit.ar
Description: Gestor de archivos de doble panel con la identidad de lemeit
 Lanzador y skins truecolor (oscuro y claro) para GNU Midnight Commander,
 con la paleta y la tipografia de design.lemeit.ar.
CTRL

mkdir -p "$OUT"
dpkg-deb --root-owner-group --build "$STAGE" "$OUT/lemeit-commander_${VERSION}_all.deb"
