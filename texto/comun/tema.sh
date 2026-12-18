#!/bin/sh
# lemeit commander: cambia el tema (claro u oscuro) y reabre el programa.
# Lo llama el menu de usuario (F2). Funciona en Debian (sh) y en Windows (busybox sh).
# Uso: tema.sh claro|oscuro [panel-activo] [otro-panel]
tema="$1"
carpeta="$2"
otra="$3"
case "$tema" in
    claro|oscuro) ;;
    *) echo "Uso: tema.sh claro|oscuro [carpeta]"; exit 1 ;;
esac
conf="${LEMEIT_CONF:-${XDG_CONFIG_HOME:-$HOME/.config}/lemeit}"
mkdir -p "$conf"
printf '%s\n' "$tema" > "$conf/tema"
printf '%s\n%s\n' "${carpeta:-$PWD}" "$otra" > "$conf/reiniciar"

# En Linux buscamos el proceso mc que nos llamo y lo cerramos: lmc lo reabre solo.
pid=$$
while [ -r "/proc/$pid/stat" ] && [ "$pid" -gt 1 ]; do
    if [ "$(cat "/proc/$pid/comm" 2>/dev/null)" = "mc" ]; then
        echo "Tema $tema. Reabriendo..."
        sleep 1
        kill -TERM "$pid"
        exit 0
    fi
    pid=$(sed 's/^.*) //' "/proc/$pid/stat" | cut -d' ' -f2)
done

# Windows (o si no se encontro el proceso): hay que salir a mano.
echo "Tema $tema. Salí con F10 y se vuelve a abrir solo."
