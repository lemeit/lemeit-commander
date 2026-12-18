; Partes comunes de los instaladores de lemeit commander.
Unicode true
SetCompressor /SOLID lzma
RequestExecutionLevel user
ManifestDPIAware true
ShowInstDetails show
ShowUninstDetails show
BrandingText "lemeit · design.lemeit.ar"

!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "TextFunc.nsh"

VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "${NOMBRE}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "FileDescription" "Instalador de ${NOMBRE}"
VIAddVersionKey "LegalCopyright" "GPL"
VIAddVersionKey "CompanyName" "lemeit"

!define CLAVE_DESINST "Software\Microsoft\Windows\CurrentVersion\Uninstall\${ID}"

!define MUI_ABORTWARNING
!define MUI_ICON "${RAIZ}\logo\lemeit-commander.ico"
!define MUI_UNICON "${RAIZ}\logo\lemeit-commander.ico"
!define MUI_WELCOMEPAGE_TITLE "Instalar ${NOMBRE} ${VERSION}"
!define MUI_WELCOMEPAGE_TEXT "Gestor de archivos de doble panel con la identidad de design.lemeit.ar.$\r$\n$\r$\nSe instala solo para tu usuario, no pide permisos de administrador y no necesita internet.$\r$\n$\r$\nApretá Siguiente para continuar."
!define MUI_FINISHPAGE_TITLE "${NOMBRE} quedó instalado"
!define MUI_FINISHPAGE_RUN
!define MUI_FINISHPAGE_RUN_TEXT "Abrir ${NOMBRE} ahora"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "${LICENCIA}"
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Spanish"

; JetBrains Mono para el usuario actual, si no está instalada.
!macro InstalarFuentes
  StrCpy $1 "$LOCALAPPDATA\Microsoft\Windows\Fonts"
  ${IfNot} ${FileExists} "$FONTS\JetBrainsMono-Regular.ttf"
  ${AndIfNot} ${FileExists} "$1\JetBrainsMono-Regular.ttf"
    DetailPrint "Instalando la fuente JetBrains Mono..."
    SetOutPath "$1"
    File "${B}\fuentes\JetBrainsMono-Regular.ttf"
    File "${B}\fuentes\JetBrainsMono-Bold.ttf"
    File "${B}\fuentes\JetBrainsMono-Italic.ttf"
    WriteRegStr HKCU "Software\Microsoft\Windows NT\CurrentVersion\Fonts" "JetBrains Mono (TrueType)" "$1\JetBrainsMono-Regular.ttf"
    WriteRegStr HKCU "Software\Microsoft\Windows NT\CurrentVersion\Fonts" "JetBrains Mono Bold (TrueType)" "$1\JetBrainsMono-Bold.ttf"
    WriteRegStr HKCU "Software\Microsoft\Windows NT\CurrentVersion\Fonts" "JetBrains Mono Italic (TrueType)" "$1\JetBrainsMono-Italic.ttf"
    System::Call 'gdi32::AddFontResourceW(w "$1\JetBrainsMono-Regular.ttf")'
    System::Call 'gdi32::AddFontResourceW(w "$1\JetBrainsMono-Bold.ttf")'
    System::Call 'gdi32::AddFontResourceW(w "$1\JetBrainsMono-Italic.ttf")'
    SendMessage ${HWND_BROADCAST} ${WM_FONTCHANGE} 0 0 /TIMEOUT=2000
  ${EndIf}
!macroend

; Desinstalador y entrada en Configuración > Aplicaciones.
!macro RegistrarDesinstalador ICONO
  WriteUninstaller "$INSTDIR\desinstalar.exe"
  WriteRegStr HKCU "${CLAVE_DESINST}" "DisplayName" "${NOMBRE}"
  WriteRegStr HKCU "${CLAVE_DESINST}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${CLAVE_DESINST}" "Publisher" "lemeit"
  WriteRegStr HKCU "${CLAVE_DESINST}" "URLInfoAbout" "https://github.com/lemeit/lemeit-commander"
  WriteRegStr HKCU "${CLAVE_DESINST}" "DisplayIcon" "${ICONO}"
  WriteRegStr HKCU "${CLAVE_DESINST}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${CLAVE_DESINST}" "UninstallString" '"$INSTDIR\desinstalar.exe"'
  WriteRegDWORD HKCU "${CLAVE_DESINST}" "NoModify" 1
  WriteRegDWORD HKCU "${CLAVE_DESINST}" "NoRepair" 1
!macroend

; Si el programa está abierto, Windows no deja reemplazar sus archivos.
; Pregunta y lo cierra antes de copiar o borrar (EXE = nombre del proceso).
!macro CerrarSiEstaAbierto EXE
  ${Do}
    nsExec::ExecToStack '"$SYSDIR\cmd.exe" /c tasklist /fi "imagename eq ${EXE}" /nh | "$SYSDIR\find.exe" /i "${EXE}"'
    Pop $0
    Pop $1
    ${If} $0 != 0
      ${Break}
    ${EndIf}
    MessageBox MB_OKCANCEL|MB_ICONEXCLAMATION "${NOMBRE} está abierto y hay que cerrarlo para seguir.$\r$\n$\r$\nAceptar: lo cierro yo ahora (guardá antes lo que estés editando).$\r$\nCancelar: salir sin cambiar nada." IDOK +2
      Quit
    DetailPrint "Cerrando ${NOMBRE}..."
    nsExec::Exec '"$SYSDIR\taskkill.exe" /im ${EXE}'
    Pop $0
    Sleep 2000
    nsExec::Exec '"$SYSDIR\taskkill.exe" /im ${EXE} /f'
    Pop $0
    Sleep 1000
  ${Loop}
!macroend
