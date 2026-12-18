# Cambia el ícono de un .exe de Windows por los de un .ico, sin tocar el programa.
# Solo se reemplazan los datos de los recursos RT_ICON / RT_GROUP_ICON (sección .rsrc);
# el código y el resto del ejecutable quedan iguales.
# Uso: python3 cambiar-icono.py entrada.exe salida.exe logo.ico
# Necesita LIEF (pip install lief).
import struct
import sys

import lief

ent, sal, ico = sys.argv[1:4]

# Imágenes del .ico, por lado en píxeles.
datos = open(ico, "rb").read()
imagenes = {}
for i in range(struct.unpack_from("<H", datos, 4)[0]):
    w, h, col, res, planos, bits, tam, pos = struct.unpack_from("<BBBBHHII", datos, 6 + 16 * i)
    imagenes[w or 256] = (w, h, col, planos, bits, datos[pos:pos + tam])

pe = lief.PE.parse(ent)


def hijo(nodo, id_):
    return next(c for c in nodo.childs if c.id == id_)


RT_ICON, RT_GROUP_ICON = 3, 14
iconos = hijo(pe.resources, RT_ICON)
cambiados = 0
for grupo in hijo(pe.resources, RT_GROUP_ICON).childs:
    for idioma in grupo.childs:
        g = bytes(idioma.content)
        nuevo = bytearray(g[:6])
        for i in range(struct.unpack_from("<H", g, 4)[0]):
            entrada = struct.unpack_from("<BBBBHHIH", g, 6 + 14 * i)
            lado, id_ = entrada[0] or 256, entrada[7]
            if lado not in imagenes:
                nuevo += g[6 + 14 * i: 20 + 14 * i]
                continue
            w, h, col, planos, bits, img = imagenes[lado]
            hijo(iconos, id_).childs[0].content = img
            nuevo += struct.pack("<BBBBHHIH", w, h, col, 0, planos, bits, len(img), id_)
            cambiados += 1
        idioma.content = bytes(nuevo)

if not cambiados:
    sys.exit("no se encontró ningún ícono para cambiar")
cfg = lief.PE.Builder.config_t()
cfg.resources = True
pe.write(sal, cfg)
print(f"{cambiados} íconos cambiados")
