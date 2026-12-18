#!/usr/bin/env python3
"""Genera la configuracion lemeit para Double Commander.

Toma la configuracion por defecto de Double Commander (tools/base/) y le
aplica la identidad de design.lemeit.ar: colores claro/oscuro, JetBrains Mono,
interfaz en espanol y algunos ajustes de uso estilo "commander" clasico.

Salida:
  config/linux/   doublecmd.xml, colors.json, doublecmd.cfg
  config/windows/ doublecmd.xml, colors.json, doublecmd.cfg
  linux/gtkrc-lemeit-oscuro, linux/gtkrc-lemeit-claro  (ventanas GTK2)
"""
import copy
import json
import os
import re
import xml.etree.ElementTree as ET

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BASE = os.path.join(RAIZ, "tools", "base")

# Tokens de https://design.lemeit.ar/lemeit-theme.css
OSCURO = dict(
    Bg="#1A1612", Surface="#221E18", Surface2="#2B241D", Border="#3D3028",
    Shadow="#0E0C0A", Text="#F2ECE4", Dim="#C9BEB2", Accent="#D9691F",
    AccentDim="#3D2A1A", Good="#8FB56B", Moderate="#D9A441", Bad="#D9736F",
    GoodBg="#26301E", BadBg="#3A1F1E", Teal="#009688", Cyan="#0097A7",
    Chip="#FF5722",
)
CLARO = dict(
    Bg="#FAF7F2", Surface="#FFFFFF", Surface2="#F0EBE2", Border="#E0D9CC",
    Shadow="#D6CEC0", Text="#2A211A", Dim="#6B5C4E", Accent="#9B3D00",
    AccentDim="#F0DDCC", Good="#4C7A3D", Moderate="#A6720A", Bad="#A33131",
    GoodBg="#E3EDDC", BadBg="#F5DEDC", Teal="#00796B", Cyan="#00838F",
    Chip="#E64A19",
)
FUENTE = "JetBrains Mono"


def tcolor(hexa):
    """#RRGGBB -> TColor de Lazarus (entero BGR)."""
    r, g, b = int(hexa[1:3], 16), int(hexa[3:5], 16), int(hexa[5:7], 16)
    return r | (g << 8) | (b << 16)


# ---------------------------------------------------------------- colors.json
def estilo(nombre, p):
    c = {k: tcolor(v) for k, v in p.items()}
    return {
        "FilePanel": dict(
            CursorBorderColor=c["Accent"], ForeColor=c["Text"],
            BackColor=c["Bg"], BackColor2=c["Surface"], MarkColor=c["Moderate"],
            CursorColor=c["Accent"], CursorText=c["Bg"], GridLine=c["Border"],
            InactiveCursorColor=c["AccentDim"], InactiveMarkColor=c["Moderate"]),
        "FreeSpaceIndicator": dict(
            ForeColor=c["Accent"], BackColor=c["Surface2"],
            ThresholdForeColor=c["Bad"]),
        "Path": dict(
            ActiveColor=c["Accent"], ActiveFontColor=c["Bg"],
            InactiveColor=c["Surface2"], InactiveFontColor=c["Dim"]),
        "Log": dict(InfoColor=c["Cyan"], ErrorColor=c["Bad"],
                    SuccessColor=c["Good"]),
        "SyncDirs": dict(
            LeftColor=c["Good"], RightColor=c["Cyan"], UnknownColor=c["Bad"],
            SelectedColor=c["Accent"], DirSelectedColor=c["Good"]),
        "Viewer": dict(
            ImageBackColor1=c["Bg"], ImageBackColor2=c["Surface"],
            BookBackgroundColor=c["Bg"], BookFontColor=c["Text"]),
        "Differ": dict(
            AddedColor=c["GoodBg"], DeletedColor=c["BadBg"],
            ModifiedColor=c["AccentDim"], ModifiedBinaryColor=c["Bad"]),
        "ProgressBar": dict(
            RunColor1=c["AccentDim"], RunColor2=c["Accent"],
            WaitColor1=c["AccentDim"], WaitColor2=c["Moderate"],
            StopColor1=c["BadBg"], StopColor2=c["Bad"]),
        "TreeViewMenu": dict(
            BackgroundColor=c["Surface"], ShortcutColor=c["Accent"],
            NormalTextColor=c["Text"], SecondaryTextColor=c["Dim"],
            FoundTextColor=c["Moderate"], UnselectableTextColor=c["Border"],
            CursorColor=c["Accent"], ShortcutUnderCursor=c["Bg"],
            NormalTextUnderCursor=c["Bg"], SecondaryTextUnderCursor=c["Surface2"],
            FoundTextUnderCursor=c["Bg"], UnselectableUnderCursor=c["Dim"]),
        "_columna": dict(
            TextColor=c["Text"], Background=c["Bg"], Background2=c["Surface"],
            MarkColor=c["Moderate"], CursorColor=c["Accent"],
            CursorText=c["Bg"], InactiveCursorColor=c["AccentDim"],
            InactiveMarkColor=c["Moderate"]),
    }


# Colores por tipo de archivo, en el mismo orden que el skin de texto.
# (nombre, mascaras, atributos, token)
TIPOS = [
    ("Carpetas", "*", "d*", "Accent"),
    ("Enlaces", "*", "l*", "Teal"),
    ("Ejecutables", "*.exe;*.com;*.bat;*.cmd;*.ps1;*.msi;*.sh;*.run;*.AppImage", "", "Good"),
    ("Ejecutables (Linux)", "*", "-??x*", "Good"),
    ("Comprimidos", "*.zip;*.7z;*.rar;*.tar;*.gz;*.tgz;*.bz2;*.xz;*.zst;*.deb;*.rpm;*.iso;*.cab", "", "Moderate"),
    ("Codigo", "*.c;*.h;*.cpp;*.hpp;*.cs;*.py;*.js;*.ts;*.tsx;*.jsx;*.java;*.go;*.rs;*.php;*.rb;*.pas;*.lua;*.html;*.css;*.scss;*.json;*.xml;*.yml;*.yaml;*.toml;*.sql;*.md", "", "Cyan"),
    ("Imagenes", "*.png;*.jpg;*.jpeg;*.gif;*.webp;*.svg;*.bmp;*.ico;*.tif;*.tiff;*.psd;*.ai", "", "Teal"),
    ("Audio y video", "*.mp3;*.flac;*.ogg;*.wav;*.m4a;*.opus;*.mp4;*.mkv;*.avi;*.mov;*.webm", "", "Good"),
    ("Documentos", "*.pdf;*.doc;*.docx;*.odt;*.xls;*.xlsx;*.ods;*.ppt;*.pptx;*.odp;*.txt;*.rtf;*.csv", "", "Text"),
    ("Bases de datos", "*.db;*.sqlite;*.sqlite3;*.mdb;*.accdb;*.dbf", "", "Chip"),
    ("Temporales", "*.tmp;*.bak;*.old;*.swp;*~;*.log", "", "Dim"),
]


def generar_colors():
    with open(os.path.join(BASE, "colors.json"), encoding="utf-8") as f:
        texto = f.read()
    # Double Commander escribe JSON "relajado" (claves sin comillas).
    texto = re.sub(r'^(\s*)([A-Za-z_][A-Za-z0-9_]*) :', r'\1"\2":', texto, flags=re.M)
    datos = json.loads(texto)
    for st in datos["Styles"]:
        paleta = CLARO if st["Name"] == "Light" else OSCURO
        nuevo = estilo(st["Name"], paleta)
        col = nuevo.pop("_columna")
        for grupo, valores in nuevo.items():
            st.setdefault(grupo, {}).update(valores)
        for cs in st.get("ColumnSets", []):
            cs["CursorBorderColor"] = tcolor(paleta["Accent"])
            for c in cs.get("Columns", []):
                c.update(col)
    datos["FileColors"] = [
        {"Name": n, "Masks": m, "Colors": [tcolor(CLARO[t]), tcolor(OSCURO[t])],
         "Attributes": a}
        for n, m, a, t in TIPOS
    ]
    return json.dumps(datos, indent=2, ensure_ascii=False) + "\n"


# ------------------------------------------------------------- doublecmd.xml
def poner(raiz, ruta, valor):
    nodo = raiz
    for parte in ruta.split("/"):
        hijo = nodo.find(parte)
        if hijo is None:
            hijo = ET.SubElement(nodo, parte)
        nodo = hijo
    nodo.text = str(valor)


def fuente(raiz, ruta, tam, estilo_=0):
    poner(raiz, ruta + "/Name", FUENTE)
    poner(raiz, ruta + "/Size", tam)
    poner(raiz, ruta + "/Style", estilo_)


TITULOS = {"Name": "Nombre", "Ext": "Ext", "Size": "Tamaño", "Date": "Fecha",
           "Attr": "Atrib"}


def generar_xml(plataforma):
    arbol = ET.parse(os.path.join(BASE, "doublecmd.xml"))
    r = arbol.getroot()

    poner(r, "Language/POFileName", "doublecmd.es.po")

    for f in ("Main", "PathEdit", "FunctionButtons", "SearchResults",
              "TreeViewMenu"):
        fuente(r, "Fonts/" + f, 10)
    for f in ("Editor", "Viewer"):
        fuente(r, "Fonts/" + f, 11)
    for f in ("Log", "Console"):
        fuente(r, "Fonts/" + f, 10)
    fuente(r, "Fonts/ViewerBook", 14)
    poner(r, "Fonts/StatusBar/Name", FUENTE)
    poner(r, "Fonts/StatusBar/Size", 9)

    # Columnas: titulos en espanol y JetBrains Mono.
    for col in r.iter("Column"):
        t = col.find("Title")
        if t is not None and t.text in TITULOS:
            t.text = TITULOS[t.text]
        fnt = col.find("Font")
        if fnt is not None:
            fnt.find("Name").text = FUENTE
            fnt.find("Size").text = "10"
            fnt.find("Style").text = "0"

    # Cursor con borde, sin "seleccion invertida", panel inactivo apagado.
    poner(r, "Colors/UseCursorBorder", "True")
    poner(r, "Colors/UseInactiveSelColor", "True")
    poner(r, "Colors/InactivePanelBrightness", 90)
    poner(r, "Colors/FreeSpaceIndicator/UseGradient", "False")

    # Uso estilo commander: iconos chicos, filas compactas, ocultos atenuados,
    # carpetas primero, tamaños legibles, arranca maximizado.
    poner(r, "Icons/Size", 16)
    poner(r, "Icons/ShowHiddenDimmed", "True")
    poner(r, "FilesViews/ExtraLineSpan", 4)
    poner(r, "FilesViews/Sorting/NaturalSorting", "True")
    poner(r, "Layout/ButtonBar/ButtonHeight", 28)
    poner(r, "Layout/ButtonBar/IconSize", 20)
    poner(r, "MainWindow/Position/Maximized", "True")

    # Modo simple: solo lo esencial a la vista. Todo se puede volver a
    # activar desde Configuracion > Opciones > Disposicion.
    # Barra de iconos con un solo boton: luna/sol para cambiar de tema, como
    # en los sitios de lemeit (luna = oscuro, sol = claro). El icono lo cambia
    # el script cambiar-tema antes de reabrir el programa.
    r.find("Layout/ButtonBar").set("Enabled", "True")
    poner(r, "Layout/ButtonBar/FlatIcons", "True")
    barra = r.find("Toolbars/MainToolbar")
    for hijo in list(barra):
        barra.remove(hijo)
    fila = ET.SubElement(barra, "Row")
    prog = ET.SubElement(fila, "Program")
    sep = "\\" if plataforma == "windows" else "/"
    for clave, valor in (
        ("ID", "{6C3E1F2A-8B7D-4E5F-9A1B-1E4D5C6B7A80}"),
        ("Icon", f"%DC_CONFIG_PATH%{sep}tema.png"),
        ("Hint", "Tema claro / oscuro"),
        ("Command", "%COMMANDER_PATH%\\cambiar-tema.cmd" if plataforma == "windows"
         else "/usr/share/lemeit-commander-grafico/cambiar-tema"),
        ("Params", ""),
        ("StartPath", ""),
    ):
        ET.SubElement(prog, clave).text = valor
    # Boton (i): pagina "Acerca de lemeit commander grafico" en el navegador.
    # La ventana Acerca de de Double Commander esta compilada; se mantiene
    # intacta en el menu Ayuda con sus creditos.
    acerca = ET.SubElement(fila, "Program")
    if plataforma == "windows":
        icono, cmd, params = "%COMMANDER_PATH%\\acerca.png", "explorer.exe", '"%COMMANDER_PATH%\\acerca.html"'
    else:
        icono, cmd, params = ("/usr/share/lemeit-commander-grafico/acerca.png", "xdg-open",
                              "/usr/share/lemeit-commander-grafico/acerca.html")
    for clave, valor in (
        ("ID", "{6C3E1F2A-8B7D-4E5F-9A1B-1E4D5C6B7A81}"),
        ("Icon", icono),
        ("Hint", "Acerca de lemeit commander grafico"),
        ("Command", cmd),
        ("Params", params),
        ("StartPath", ""),
    ):
        ET.SubElement(acerca, clave).text = valor
    poner(r, "Layout/DriveBar1", "False")   # botones de discos/carpetas
    poner(r, "Layout/DriveBar2", "False")
    poner(r, "Layout/CmdLine", "False")     # linea de comandos
    # Pestañas solo cuando hay mas de una.
    opc = r.find("Tabs/Options")
    opc.text = str(int(opc.text) & ~1)
    # La columna Nombre ocupa el ancho libre; fecha corta a la argentina.
    poner(r, "Behaviours/AutoFillColumns", "True")
    poner(r, "Behaviours/AutoSizeColumn", 0)
    poner(r, "Behaviours/DateTimeFormat", "dd/mm/yy hh:nn")
    for col in r.iter("Column"):
        if col.findtext("Title") in ("Size", "Tamaño"):
            col.find("Width").text = "90"
    # Columnas: Nombre, Ext, Tamaño y Fecha (sin atributos).
    for cols in r.iter("Columns"):
        for col in list(cols.findall("Column")):
            if col.findtext("Title") in ("Attr", "Atrib"):
                cols.remove(col)

    if plataforma == "windows":
        # Quitar lo que es propio de Linux: Double Commander usa sus valores
        # por defecto de Windows (cmd.exe, plugins .wcx64, lua5.1.dll).
        for nombre in ("Plugins", "Lua"):
            n = r.find(nombre)
            if n is not None:
                r.remove(n)
        beh = r.find("Behaviours")
        for clave in ("RunInTerminalStayOpenCmd", "RunInTerminalStayOpenParams",
                      "RunInTerminalCloseCmd", "RunInTerminalCloseParams",
                      "JustRunTerminal", "JustRunTermParams"):
            n = beh.find(clave)
            if n is not None:
                beh.remove(n)
        pos = r.find("MainWindow")
        if pos is not None:
            r.remove(pos)

    ET.indent(arbol, "  ")
    return ET.tostring(r, encoding="unicode", xml_declaration=False)


# ------------------------------------------------------------------- gtkrc
def gtkrc(p, nombre):
    return f"""# lemeit {nombre} - tema GTK2 para lemeit commander grafico (Double Commander GTK).
# Colores de https://design.lemeit.ar/lemeit-theme.css
gtk-color-scheme = "bg_color:{p['Surface2']}\\nfg_color:{p['Text']}\\nbase_color:{p['Bg']}\\ntext_color:{p['Text']}\\nselected_bg_color:{p['Accent']}\\nselected_fg_color:{p['Bg']}\\ntooltip_bg_color:{p['Surface']}\\ntooltip_fg_color:{p['Text']}"
gtk-font-name = "{FUENTE} 10"
gtk-toolbar-style = GTK_TOOLBAR_ICONS
gtk-menu-images = 1
gtk-button-images = 1

style "lemeit-default" {{
  xthickness = 1
  ythickness = 1
  bg[NORMAL]        = "{p['Surface2']}"
  bg[PRELIGHT]      = "{p['AccentDim']}"
  bg[SELECTED]      = "{p['Accent']}"
  bg[ACTIVE]        = "{p['Surface']}"
  bg[INSENSITIVE]   = "{p['Surface2']}"
  fg[NORMAL]        = "{p['Text']}"
  fg[PRELIGHT]      = "{p['Text']}"
  fg[SELECTED]      = "{p['Bg']}"
  fg[ACTIVE]        = "{p['Text']}"
  fg[INSENSITIVE]   = "{p['Dim']}"
  base[NORMAL]      = "{p['Bg']}"
  base[PRELIGHT]    = "{p['AccentDim']}"
  base[SELECTED]    = "{p['Accent']}"
  base[ACTIVE]      = "{p['AccentDim']}"
  base[INSENSITIVE] = "{p['Surface2']}"
  text[NORMAL]      = "{p['Text']}"
  text[PRELIGHT]    = "{p['Text']}"
  text[SELECTED]    = "{p['Bg']}"
  text[ACTIVE]      = "{p['Text']}"
  text[INSENSITIVE] = "{p['Dim']}"
  GtkWidget::focus-line-width = 1
  GtkWidget::link-color = "{p['Accent']}"
  GtkScrollbar::slider-width = 12
  GtkScrollbar::has-backward-stepper = 0
  GtkScrollbar::has-forward-stepper = 0
  GtkRange::trough-border = 0
  GtkMenuBar::shadow-type = GTK_SHADOW_NONE
  GtkToolbar::shadow-type = GTK_SHADOW_NONE
}}

style "lemeit-barra" {{
  bg[NORMAL]   = "{p['Surface']}"
  bg[PRELIGHT] = "{p['Accent']}"
  fg[PRELIGHT] = "{p['Bg']}"
  text[PRELIGHT] = "{p['Bg']}"
}}

style "lemeit-menu" {{
  bg[NORMAL]   = "{p['Surface']}"
  bg[PRELIGHT] = "{p['Accent']}"
  fg[PRELIGHT] = "{p['Bg']}"
  text[PRELIGHT] = "{p['Bg']}"
}}

style "lemeit-boton" {{
  bg[NORMAL]   = "{p['Surface']}"
  bg[PRELIGHT] = "{p['AccentDim']}"
  bg[ACTIVE]   = "{p['Accent']}"
  fg[ACTIVE]   = "{p['Bg']}"
}}

style "lemeit-entrada" {{
  base[NORMAL] = "{p['Surface']}"
  text[NORMAL] = "{p['Text']}"
}}

style "lemeit-scroll" {{
  bg[NORMAL]   = "{p['Border']}"
  bg[PRELIGHT] = "{p['Accent']}"
  bg[ACTIVE]   = "{p['Surface']}"
}}

style "lemeit-cabecera" {{
  bg[NORMAL]   = "{p['Surface']}"
  bg[PRELIGHT] = "{p['AccentDim']}"
  fg[NORMAL]   = "{p['Accent']}"
}}

class "GtkWidget" style "lemeit-default"
class "GtkMenuBar" style "lemeit-barra"
widget_class "*<GtkMenuBar>.<GtkMenuItem>*" style "lemeit-barra"
class "GtkMenu" style "lemeit-menu"
widget_class "*<GtkMenu>*" style "lemeit-menu"
class "GtkButton" style "lemeit-boton"
widget_class "*<GtkButton>*" style "lemeit-boton"
class "GtkEntry" style "lemeit-entrada"
class "GtkScrollbar" style "lemeit-scroll"
class "GtkRange" style "lemeit-scroll"
widget_class "*<GtkTreeView>.<GtkButton>*" style "lemeit-cabecera"
"""


def escribir(ruta, contenido):
    os.makedirs(os.path.dirname(ruta), exist_ok=True)
    with open(ruta, "w", encoding="utf-8", newline="\n") as f:
        f.write(contenido)


def main():
    colores = generar_colors()
    for plat, darkmode in (("linux", None), ("windows", 1)):
        d = os.path.join(RAIZ, "config", plat)
        escribir(os.path.join(d, "colors.json"), colores)
        escribir(os.path.join(d, "doublecmd.xml"),
                 '<?xml version="1.0" encoding="UTF-8"?>\n' + generar_xml(plat) + "\n")
        cfg = "SplashForm=0\n"
        if darkmode is not None:
            # 1 = sigue el modo claro/oscuro de Windows, 2 = siempre oscuro,
            # 3 = siempre claro.
            cfg += f"DarkMode={darkmode}\n"
        escribir(os.path.join(d, "doublecmd.cfg"), cfg)
    escribir(os.path.join(RAIZ, "linux", "gtkrc-lemeit-oscuro"), gtkrc(OSCURO, "oscuro"))
    escribir(os.path.join(RAIZ, "linux", "gtkrc-lemeit-claro"), gtkrc(CLARO, "claro"))
    print("Configuracion generada en", os.path.join(RAIZ, "config"))


if __name__ == "__main__":
    main()
