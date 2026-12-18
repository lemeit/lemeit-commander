; Instalador de lemeit commander (texto) para Windows: mcwin32 + skins lemeit.
!define NOMBRE "lemeit commander"
!define ID "lemeit-commander"
!define LICENCIA "${RAIZ}\texto\LICENSE"
!define MUI_FINISHPAGE_RUN_FUNCTION Abrir
!include "comun.nsh"
!include "StrFunc.nsh"
${StrStr}

Name "${NOMBRE} ${VERSION}"
OutFile "${SALIDA}"
InstallDir "$LOCALAPPDATA\Programs\lemeit-commander"

; Busca TEXTO en el menú del usuario ($2\menu); deja "si" o "no" en $4.
!macro BuscarEnMenu TEXTO
  StrCpy $4 "no"
  ClearErrors
  FileOpen $3 "$2\menu" r
  ${Do}
    FileRead $3 $5
    ${If} ${Errors}
      ${Break}
    ${EndIf}
    ${StrStr} $6 $5 "${TEXTO}"
    ${If} $6 != ""
      StrCpy $4 "si"
      ${Break}
    ${EndIf}
  ${Loop}
  FileClose $3
!macroend

; Agrega un bloque del menú F2 si el menú del usuario todavía no lo tiene.
!macro AgregarBloque NOMBRE
  !insertmacro BuscarEnMenu ">>> lemeit-commander: ${NOMBRE}"
  ${If} $4 == "no"
    ${FileJoin} "$2\menu" "$PLUGINSDIR\menu-agregado-${NOMBRE}" "$2\menu"
  ${EndIf}
!macroend

Function Abrir
  SetOutPath "$PROFILE"
  Exec '"$INSTDIR\lmc.cmd"'
FunctionEnd

Section "Instalar"
  !insertmacro CerrarSiEstaAbierto "mc.exe"
  DetailPrint "Copiando Midnight Commander para Windows y la identidad lemeit..."
  SetOutPath "$INSTDIR"
  File /r "${B}\texto\app\*.*"
  InitPluginsDir
  SetOutPath "$PLUGINSDIR"
  File "${B}\texto\extra\menu-agregado-tema"
  File "${B}\texto\extra\menu-agregado-idioma"

  ; Menú de usuario (F2) con el cambio de tema e idioma, sin pisar lo que ya tenga.
  StrCpy $2 "$APPDATA\Midnight Commander"
  CreateDirectory "$2"
  ; Versiones anteriores (hasta 0.4.1) usaban busybox para cambiar tema e idioma y en
  ; Windows no funcionaba: ese menú se guarda como menu.bak y se pone el nuevo.
  ${If} ${FileExists} "$2\menu"
    !insertmacro BuscarEnMenu "LEMEIT_TEMA_SH"
    StrCpy $7 $4
    !insertmacro BuscarEnMenu "LEMEIT_IDIOMA_SH"
    ${If} $4 == "si"
    ${OrIf} $7 == "si"
      Delete "$2\menu.bak"
      Rename "$2\menu" "$2\menu.bak"
    ${EndIf}
  ${EndIf}
  ${If} ${FileExists} "$2\menu"
    !insertmacro AgregarBloque "tema"
    !insertmacro AgregarBloque "idioma"
  ${Else}
    SetOutPath "$2"
    File "/oname=menu" "${B}\texto\extra\menu-inicial"
  ${EndIf}

  ; Título de ventana propio (solo si todavía no hay configuración de MC).
  ${IfNot} ${FileExists} "$2\ini"
    SetOutPath "$2"
    File "/oname=ini" "${B}\texto\extra\ini"
  ${EndIf}

  ; Tema inicial: oscuro (se cambia desde F2).
  CreateDirectory "$APPDATA\lemeit"
  ${IfNot} ${FileExists} "$APPDATA\lemeit\tema"
    FileOpen $3 "$APPDATA\lemeit\tema" w
    FileWrite $3 "oscuro$\n"
    FileClose $3
  ${EndIf}

  ; Idioma inicial: español.
  CreateDirectory "$APPDATA\lemeit"
  ${IfNot} ${FileExists} "$APPDATA\lemeit\idioma"
    FileOpen $3 "$APPDATA\lemeit\idioma" w
    FileWrite $3 "es$\n"
    FileClose $3
  ${EndIf}

  ; "lmc" desde cualquier terminal (WindowsApps ya está en el PATH del usuario).
  SetOutPath "$LOCALAPPDATA\Microsoft\WindowsApps"
  File "${B}\texto\extra\lmc.cmd"

  ; Perfil y colores para Windows Terminal.
  SetOutPath "$LOCALAPPDATA\Microsoft\Windows Terminal\Fragments\lemeit-commander"
  File "${B}\texto\extra\lemeit.json"

  !insertmacro InstalarFuentes

  ; Logo y acceso en el menú Inicio.
  SetOutPath "$INSTDIR"
  File "${RAIZ}\logo\lemeit-commander.ico"
  SetOutPath "$PROFILE"
  CreateShortcut "$SMPROGRAMS\lemeit commander.lnk" "$INSTDIR\lmc.cmd" "" "$INSTDIR\lemeit-commander.ico" 0 SW_SHOWNORMAL "" "Gestor de archivos de doble panel (GNU Midnight Commander)"

  !insertmacro RegistrarDesinstalador "$INSTDIR\lemeit-commander.ico"
SectionEnd

Section "Uninstall"
  !insertmacro CerrarSiEstaAbierto "mc.exe"
  Delete "$SMPROGRAMS\lemeit commander.lnk"
  Delete "$LOCALAPPDATA\Microsoft\WindowsApps\lmc.cmd"
  RMDir /r "$LOCALAPPDATA\Microsoft\Windows Terminal\Fragments\lemeit-commander"
  RMDir /r "$INSTDIR"
  DeleteRegKey HKCU "${CLAVE_DESINST}"
SectionEnd
