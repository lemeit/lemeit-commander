; Instalador de doble clic para Windows de lemeit commander (texto o grafico).
; Empaqueta la carpeta de la version y ejecuta su windows\install.ps1.
; Se arma con armar.sh (necesita makensis: apt install nsis).
;
; Defines que pasa armar.sh:
;   VERSION   numero de version (0.3.0)
;   NOMBRE    nombre visible ("lemeit commander")
;   CARPETA   carpeta del repo (texto | grafico)
;   SALIDA    archivo .exe a generar
;   ORIGEN    ruta a la carpeta del repo

Unicode true
SetCompressor /SOLID lzma
RequestExecutionLevel user
ManifestDPIAware true

!include "MUI2.nsh"

Name "${NOMBRE} ${VERSION}"
OutFile "${SALIDA}"
BrandingText "lemeit · design.lemeit.ar"
ShowInstDetails show

VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "${NOMBRE}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "FileDescription" "Instalador de ${NOMBRE}"
VIAddVersionKey "LegalCopyright" "GPL"
VIAddVersionKey "CompanyName" "lemeit"

!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "Instalar ${NOMBRE} ${VERSION}"
!define MUI_WELCOMEPAGE_TEXT "Gestor de archivos de doble panel con la identidad de design.lemeit.ar.$\r$\n$\r$\nSe instala solo para tu usuario y no pide permisos de administrador. Necesita conexión a internet: descarga el programa base oficial y verifica su firma SHA-256.$\r$\n$\r$\nApretá Siguiente para continuar."
!define MUI_FINISHPAGE_TITLE "${NOMBRE} quedó instalado"
!define MUI_FINISHPAGE_TEXT "Abrilo desde el menú Inicio: «${NOMBRE}»."

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "${ORIGEN}\LICENSE"
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_LANGUAGE "Spanish"

Section "Instalar"
  InitPluginsDir
  SetOutPath "$PLUGINSDIR\${CARPETA}"
  File /r /x "*.png" /x "dist" /x "debian" /x "linux" /x "tools" /x "*.deb" "${ORIGEN}\*.*"

  DetailPrint "Ejecutando el instalador de ${NOMBRE}..."
  nsExec::ExecToLog 'powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "$PLUGINSDIR\${CARPETA}\windows\install.ps1"'
  Pop $0
  SetOutPath "$TEMP"
  ${If} $0 != 0
    DetailPrint "La instalación falló (código $0)."
    MessageBox MB_ICONSTOP "La instalación no terminó bien (código $0).$\r$\nRevisá los mensajes de la ventana y tu conexión a internet."
    Abort
  ${EndIf}
SectionEnd
