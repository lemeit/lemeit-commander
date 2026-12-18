; Instalador de lemeit commander gráfico para Windows: Double Commander + configuración lemeit.
!define NOMBRE "lemeit commander grafico"
!define ID "lemeit-commander-grafico"
!define LICENCIA "${RAIZ}\grafico\LICENSE"
!define VERSION_CONFIG "4"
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
  !insertmacro CerrarSiEstaAbierto "doublecmd.exe"
  DetailPrint "Copiando Double Commander y la configuración lemeit..."
  SetOutPath "$INSTDIR"
  File /r "${B}\grafico\doublecmd"

  ; Configuración lemeit (modo portable). Si ya tenías una de esta misma
  ; versión, se respeta; si es de una versión anterior, se reemplaza (con .bak).
  StrCpy $2 "$INSTDIR\doublecmd\settings"
  StrCpy $4 ""
  ClearErrors
  FileOpen $3 "$2\lemeit-version-config" r
  ${IfNot} ${Errors}
    FileRead $3 $4
    FileClose $3
  ${EndIf}
  ${TrimNewLines} $4 $4
  SetOutPath "$2"
  ${If} $4 != "${VERSION_CONFIG}"
  ${OrIfNot} ${FileExists} "$2\doublecmd.xml"
    ${If} ${FileExists} "$2\doublecmd.xml"
      CopyFiles /SILENT "$2\doublecmd.xml" "$2\doublecmd.xml.bak"
      CopyFiles /SILENT "$2\colors.json" "$2\colors.json.bak"
    ${EndIf}
    File "${B}\grafico\doublecmd.xml"
    File "${B}\grafico\colors.json"
  ${EndIf}
  FileOpen $3 "$2\lemeit-version-config" w
  FileWrite $3 "${VERSION_CONFIG}$\r$\n"
  FileClose $3

  ; Botón luna/sol: iconos y el ícono inicial según el modo de Windows.
  File "${B}\grafico\tema-luna.png"
  File "${B}\grafico\tema-sol.png"
  ClearErrors
  ReadRegDWORD $5 HKCU "Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "AppsUseLightTheme"
  ${If} ${Errors}
    StrCpy $5 1
  ${EndIf}
  ${If} $5 == 0
    CopyFiles /SILENT "$2\tema-luna.png" "$2\tema.png"
  ${Else}
    CopyFiles /SILENT "$2\tema-sol.png" "$2\tema.png"
  ${EndIf}
  ; Tema: 1 = sigue el modo claro/oscuro de Windows.
  FileOpen $3 "$INSTDIR\doublecmd\settings\doublecmd.cfg" w
  FileWrite $3 "SplashForm=0$\r$\nDarkMode=1$\r$\n"
  FileClose $3

  !insertmacro InstalarFuentes

  SetOutPath "$INSTDIR"
  File "${RAIZ}\logo\lemeit-commander.ico"
  SetOutPath "$PROFILE"
  CreateShortcut "$SMPROGRAMS\lemeit commander grafico.lnk" "$INSTDIR\doublecmd\doublecmd.exe" "" "$INSTDIR\lemeit-commander.ico" 0 SW_SHOWNORMAL "" "Gestor de archivos de doble panel con la identidad de lemeit"
  CreateShortcut "$DESKTOP\lemeit commander grafico.lnk" "$INSTDIR\doublecmd\doublecmd.exe" "" "$INSTDIR\lemeit-commander.ico" 0 SW_SHOWNORMAL "" "Gestor de archivos de doble panel con la identidad de lemeit"

  !insertmacro RegistrarDesinstalador "$INSTDIR\lemeit-commander.ico"
SectionEnd

Section "Uninstall"
  !insertmacro CerrarSiEstaAbierto "doublecmd.exe"
  Delete "$SMPROGRAMS\lemeit commander grafico.lnk"
  Delete "$DESKTOP\lemeit commander grafico.lnk"
  RMDir /r "$INSTDIR"
  DeleteRegKey HKCU "${CLAVE_DESINST}"
SectionEnd
