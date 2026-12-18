# Genera el perfil y los esquemas de colores lemeit para Windows Terminal (JSON en ASCII).
import json
d = "%LOCALAPPDATA%\\Programs\\lemeit-commander"
print(json.dumps({
  "profiles": [{"name": "lemeit commander", "commandline": f"\"{d}\\lmc.cmd\"",
                "startingDirectory": "%USERPROFILE%", "colorScheme": "lemeit oscuro",
                "font": {"face": "JetBrains Mono", "size": 11}, "icon": f"{d}\\lemeit-commander.ico"}],
  "schemes": [
    {"name": "lemeit oscuro", "background": "#1A1612", "foreground": "#F2ECE4",
     "cursorColor": "#D9691F", "selectionBackground": "#3D2A1A",
     "black": "#1A1612", "red": "#D9736F", "green": "#8FB56B", "yellow": "#D9A441",
     "blue": "#0097A7", "purple": "#FF5722", "cyan": "#009688", "white": "#C9BEB2",
     "brightBlack": "#3D3028", "brightRed": "#D9736F", "brightGreen": "#8FB56B", "brightYellow": "#D9A441",
     "brightBlue": "#0097A7", "brightPurple": "#D9691F", "brightCyan": "#009688", "brightWhite": "#F2ECE4"},
    {"name": "lemeit claro", "background": "#FAF7F2", "foreground": "#2A211A",
     "cursorColor": "#9B3D00", "selectionBackground": "#F0DDCC",
     "black": "#2A211A", "red": "#A33131", "green": "#4C7A3D", "yellow": "#A6720A",
     "blue": "#00838F", "purple": "#E64A19", "cyan": "#00796B", "white": "#E0D9CC",
     "brightBlack": "#6B5C4E", "brightRed": "#A33131", "brightGreen": "#4C7A3D", "brightYellow": "#A6720A",
     "brightBlue": "#00838F", "brightPurple": "#9B3D00", "brightCyan": "#00796B", "brightWhite": "#FAF7F2"}]
}, indent=2, ensure_ascii=True))
