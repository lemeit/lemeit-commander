<#
  lemeit commander para Windows
  Instala el port nativo de GNU Midnight Commander (mcwin32, GPL-3) en modo
  portable, le agrega las skins de lemeit y crea:
    - lmc.cmd (lanzador)            -> %LOCALAPPDATA%\Programs\lemeit-commander
    - acceso directo en el menu Inicio
    - perfil + esquema de colores en Windows Terminal (si esta instalado)
  No requiere permisos de administrador.

  Uso (PowerShell, desde la carpeta del proyecto):
    powershell -ExecutionPolicy Bypass -File windows\install.ps1
    powershell -ExecutionPolicy Bypass -File windows\install.ps1 -Tema claro
#>
param(
    [ValidateSet('oscuro', 'claro')] [string]$Tema = 'oscuro',
    [string]$Destino = (Join-Path $env:LOCALAPPDATA 'Programs\lemeit-commander')
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# Version fijada de mcwin32 (https://github.com/adamyg/mcwin32/releases)
$McVersion = '4.8.33.236'
$McZipUrl  = 'https://github.com/adamyg/mcwin32/releases/download/4.8.33.236/mcwin32-build236.zip'
$McZipSha  = 'f7f169ff80848e6b00f93c86b915f6256cc18634261e54c9c44e5bb623d17c78'

$Raiz  = Split-Path -Parent $PSScriptRoot
$Skins = Join-Path $Raiz 'skins'
$Skin  = if ($Tema -eq 'claro') { 'lemeit-light16M' } else { 'lemeit-dark16M' }

Write-Host "Descargando Midnight Commander para Windows $McVersion..."
$zip = Join-Path $env:TEMP 'mcwin32.zip'
Invoke-WebRequest -Uri $McZipUrl -OutFile $zip -UseBasicParsing
$hash = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
if ($hash -ne $McZipSha) { throw "El SHA-256 del zip no coincide ($hash). Instalacion cancelada." }

Write-Host "Instalando en $Destino"
New-Item -ItemType Directory -Force -Path $Destino | Out-Null
Expand-Archive -Path $zip -DestinationPath $Destino -Force
Remove-Item $zip

$dirSkins = Join-Path $Destino 'share\skins'
New-Item -ItemType Directory -Force -Path $dirSkins | Out-Null
Copy-Item (Join-Path $Skins 'lemeit-*.ini') $dirSkins -Force

# Ayuda (F1) con la marca lemeit, generada desde la ayuda de esta version de mcwin32
# con comun/marca-ayuda.pl (conserva los creditos y la licencia de MC).
Copy-Item (Join-Path $PSScriptRoot 'ayuda\mc.hlp*') (Join-Path $Destino 'share\help') -Force

# Lanzador (lmc.cmd) y cambio de idioma.
Copy-Item (Join-Path $PSScriptRoot 'lmc.cmd') $Destino -Force
Copy-Item (Join-Path $Raiz 'comun\idioma.sh') $Destino -Force
Copy-Item (Join-Path $Raiz 'comun\tema.sh') $Destino -Force
Copy-Item (Join-Path $PSScriptRoot 'lemeit-tema.cmd') $Destino -Force
Copy-Item (Join-Path $PSScriptRoot 'lemeit-idioma.cmd') $Destino -Force

# Opciones de tema e idioma en el menu de usuario (F2), sin pisar lo que ya tenga.
# Se escribe en UTF-8 sin BOM y con shell_patterns en la primera linea, como pide MC.
$utf8 = New-Object System.Text.UTF8Encoding($false)
$dirMc = Join-Path $env:APPDATA 'Midnight Commander'
$menuUsuario = Join-Path $dirMc 'menu'
New-Item -ItemType Directory -Force -Path $dirMc | Out-Null
$bloques = @('tema', 'idioma')
# Hasta 0.4.1 el menu usaba busybox (no andaba en Windows): se guarda como menu.bak.
if ((Test-Path $menuUsuario) -and (Select-String -Path $menuUsuario -Pattern 'LEMEIT_(TEMA|IDIOMA)_SH' -Quiet)) {
    Move-Item -Force $menuUsuario (Join-Path $dirMc 'menu.bak')
}
if (-not (Test-Path $menuUsuario)) {
    $base = [IO.File]::ReadAllText((Join-Path $Destino 'etc\mc.menu'), $utf8)
    $patron = ($base -split "`n" | Where-Object { $_ -match '^shell_patterns=' } | Select-Object -First 1)
    $resto = ($base -split "`n" | Where-Object { $_ -notmatch '^shell_patterns=' }) -join "`n"
    $texto = ''
    if ($patron) { $texto = $patron.TrimEnd("`r") + "`n" }
    foreach ($b in $bloques) { $texto += [IO.File]::ReadAllText((Join-Path $PSScriptRoot "menu-$b.txt"), $utf8) }
    [IO.File]::WriteAllText($menuUsuario, $texto + $resto, $utf8)
} else {
    foreach ($b in $bloques) {
        if (-not (Select-String -Path $menuUsuario -Pattern ">>> lemeit-commander: $b" -SimpleMatch -Quiet)) {
            $bloque = [IO.File]::ReadAllText((Join-Path $PSScriptRoot "menu-$b.txt"), $utf8)
            [IO.File]::AppendAllText($menuUsuario, "`n" + $bloque, $utf8)
        }
    }
}

# Titulo de ventana propio: que MC no lo cambie por "mc [usuario@equipo]:carpeta".
$ini = Join-Path $dirMc 'ini'
if (-not (Test-Path $ini)) {
    [IO.File]::WriteAllText($ini, "[Layout]`nxterm_title=false`n", $utf8)
} elseif (-not (Select-String -Path $ini -Pattern '^xterm_title=' -Quiet)) {
    $contenido = [IO.File]::ReadAllText($ini, $utf8)
    if ($contenido -match '(?m)^\[Layout\]') {
        $contenido = $contenido -replace '(?m)^\[Layout\]\r?$', "[Layout]`nxterm_title=false"
    } else {
        $contenido += "`n[Layout]`nxterm_title=false`n"
    }
    [IO.File]::WriteAllText($ini, $contenido, $utf8)
}

# Idioma inicial: espanol (solo si el usuario todavia no eligio otro).
$dirLemeit = Join-Path $env:APPDATA 'lemeit'
New-Item -ItemType Directory -Force -Path $dirLemeit | Out-Null
[IO.File]::WriteAllText((Join-Path $dirLemeit 'tema'), "$Tema`n", $utf8)
if (-not (Test-Path (Join-Path $dirLemeit 'idioma'))) {
    [IO.File]::WriteAllText((Join-Path $dirLemeit 'idioma'), "es`n", $utf8)
}

# Agregar la carpeta al PATH del usuario para poder escribir "lmc".
$pathUsuario = [Environment]::GetEnvironmentVariable('Path', 'User')
if (($pathUsuario -split ';') -notcontains $Destino) {
    [Environment]::SetEnvironmentVariable('Path', "$pathUsuario;$Destino".Trim(';'), 'User')
}

# Acceso directo en el menu Inicio.
$menu = Join-Path ([Environment]::GetFolderPath('Programs')) 'lemeit commander.lnk'
$ws = New-Object -ComObject WScript.Shell
$lnk = $ws.CreateShortcut($menu)
$lnk.TargetPath = Join-Path $Destino 'lmc.cmd'
$lnk.WorkingDirectory = $env:USERPROFILE
Copy-Item -Force (Join-Path (Split-Path -Parent $Raiz) 'logo\lemeit-commander.ico') $Destino
$lnk.IconLocation = (Join-Path $Destino 'lemeit-commander.ico') + ',0'
$lnk.Description = 'Gestor de archivos de doble panel (GNU Midnight Commander)'
$lnk.Save()

# Perfil de Windows Terminal (fragmento JSON; Terminal lo detecta solo).
$frag = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\Fragments\lemeit-commander'
New-Item -ItemType Directory -Force -Path $frag | Out-Null
$esquema = if ($Tema -eq 'claro') { 'lemeit claro' } else { 'lemeit oscuro' }
$json = @{
    profiles = @(@{
        name = 'lemeit commander'
        commandline = "`"$(Join-Path $Destino 'lmc.cmd')`""
        startingDirectory = '%USERPROFILE%'
        colorScheme = $esquema
        font = @{ face = 'JetBrains Mono'; size = 11 }
        icon = (Join-Path $Destino 'lemeit-commander.ico')
    })
    schemes = @(
        @{ name = 'lemeit oscuro'; background = '#1A1612'; foreground = '#F2ECE4'
           cursorColor = '#D9691F'; selectionBackground = '#3D2A1A'
           black = '#1A1612'; red = '#D9736F'; green = '#8FB56B'; yellow = '#D9A441'
           blue = '#0097A7'; purple = '#FF5722'; cyan = '#009688'; white = '#C9BEB2'
           brightBlack = '#3D3028'; brightRed = '#D9736F'; brightGreen = '#8FB56B'; brightYellow = '#D9A441'
           brightBlue = '#0097A7'; brightPurple = '#D9691F'; brightCyan = '#009688'; brightWhite = '#F2ECE4' },
        @{ name = 'lemeit claro'; background = '#FAF7F2'; foreground = '#2A211A'
           cursorColor = '#9B3D00'; selectionBackground = '#F0DDCC'
           black = '#2A211A'; red = '#A33131'; green = '#4C7A3D'; yellow = '#A6720A'
           blue = '#00838F'; purple = '#E64A19'; cyan = '#00796B'; white = '#E0D9CC'
           brightBlack = '#6B5C4E'; brightRed = '#A33131'; brightGreen = '#4C7A3D'; brightYellow = '#A6720A'
           brightBlue = '#00838F'; brightPurple = '#9B3D00'; brightCyan = '#00796B'; brightWhite = '#FAF7F2' }
    )
}
$json | ConvertTo-Json -Depth 5 | Set-Content -Path (Join-Path $frag 'lemeit.json') -Encoding UTF8

Write-Host ''
Write-Host 'Listo. Abri "lemeit commander" desde el menu Inicio o desde Windows Terminal,'
Write-Host 'o escribi "lmc" en una terminal nueva. Arranca en espanol; para cambiar de idioma: F2.'
Write-Host 'Para ver bien los bordes instala la fuente JetBrains Mono: winget install JetBrains.JetBrainsMono'
