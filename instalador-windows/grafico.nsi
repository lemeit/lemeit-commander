; Instalador de lemeit commander gráfico para Windows: Double Commander + configuración lemeit.
!define NOMBRE "lemeit commander grafico"
!define ID "lemeit-commander-grafico"
!define LICENCIA "${RAIZ}\grafico\LICENSE"
!define MUI_FINISHPAGE_RUN_FUNCTION Abrir
!include "comun.nsh"
!include "x64.nsh"

Name "${NOMBRE} ${VERSION}"
OutFile "${SALIDA}"
InstallDir "$LOCALAPPDATA\Programs\lemeit-commander-grafico"

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "Este instalador es para Windows de 64 bits."
    Abort
  ${EndIf}
FunctionEnd

Function Abrir
  SetOutPath "$PROFILE"
  Exec '"$INSTDIR\doublecmd\doublecmd.exe"'
FunctionEnd

Section "Instalar"
  DetailPrint "Copiando Double Commander y la configuración lemeit..."
  SetOutPath "$INSTDIR"
  File /r "${B}\grafico\doublecmd"

  ; Configuración lemeit (modo portable). Si ya tenías una, se respeta.
  SetOutPath "$INSTDIR\doublecmd\settings"
  SetOverwrite off
  File "${B}\grafico\doublecmd.xml"
  File "${B}\grafico\colors.json"
  SetOverwrite on
  ; Tema: 1 = sigue el modo claro/oscuro de Windows.
  FileOpen $3 "$INSTDIR\doublecmd\settings\doublecmd.cfg" w
  FileWrite $3 "SplashForm=0$\r$\nDarkMode=1$\r$\n"
  FileClose $3

  !insertmacro InstalarFuentes

  SetOutPath "$PROFILE"
  CreateShortcut "$SMPROGRAMS\lemeit commander grafico.lnk" "$INSTDIR\doublecmd\doublecmd.exe" "" "$INSTDIR\doublecmd\doublecmd.exe" 0 SW_SHOWNORMAL "" "Gestor de archivos de doble panel con la identidad de lemeit"
  CreateShortcut "$DESKTOP\lemeit commander grafico.lnk" "$INSTDIR\doublecmd\doublecmd.exe" "" "$INSTDIR\doublecmd\doublecmd.exe" 0 SW_SHOWNORMAL "" "Gestor de archivos de doble panel con la identidad de lemeit"

  !insertmacro RegistrarDesinstalador "$INSTDIR\doublecmd\doublecmd.exe"
SectionEnd

Section "Uninstall"
  Delete "$SMPROGRAMS\lemeit commander grafico.lnk"
  Delete "$DESKTOP\lemeit commander grafico.lnk"
  RMDir /r "$INSTDIR"
  DeleteRegKey HKCU "${CLAVE_DESINST}"
SectionEnd
