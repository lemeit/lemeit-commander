<#
  lemeit commander grafico para Windows
  Gestor de archivos de doble panel (Double Commander, GPL-2) vestido con la
  identidad de design.lemeit.ar: paleta clara/oscura, JetBrains Mono y
  interfaz en espanol.

  Que hace:
    - Descarga Double Commander portable (version fijada, verifica SHA-256)
      y lo deja en %LOCALAPPDATA%\Programs\lemeit-commander-grafico
    - Copia la configuracion lemeit en su carpeta settings\
    - Instala JetBrains Mono para el usuario (si no esta)
    - Crea accesos directos en el menu Inicio y en el Escritorio
  No requiere permisos de administrador.

  Uso (PowerShell, desde la carpeta del proyecto):
    powershell -ExecutionPolicy Bypass -File windows\install.ps1
    powershell -ExecutionPolicy Bypass -File windows\install.ps1 -Tema oscuro
    powershell -ExecutionPolicy Bypass -File windows\install.ps1 -Reinstalar

  -Tema auto    sigue el modo claro/oscuro de Windows (por defecto)
  -Tema oscuro  siempre oscuro
  -Tema claro   siempre claro
  -Reinstalar   pisa tu configuracion con la de lemeit (hace copia .bak)
#>
param(
    [ValidateSet('auto', 'oscuro', 'claro')] [string]$Tema = 'auto',
    [string]$Destino = (Join-Path $env:LOCALAPPDATA 'Programs\lemeit-commander-grafico'),
    [switch]$Reinstalar
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# Version fijada de Double Commander (https://github.com/doublecmd/doublecmd/releases)
$DcVersion = '1.2.12'
$DcZipUrl  = "https://github.com/doublecmd/doublecmd/releases/download/v$DcVersion/doublecmd-$DcVersion.x86_64-win64.zip"
$DcZipSha  = '7fe970e9d40d24bfe447f2bad9cc314155d1212973ecd5a124e920b01e4c4026'

$Raiz   = Split-Path -Parent $PSScriptRoot
$Config = Join-Path $Raiz 'config\windows'
$Dc     = Join-Path $Destino 'doublecmd'
$Exe    = Join-Path $Dc 'doublecmd.exe'
$Ajustes = Join-Path $Dc 'settings'

if (-not [Environment]::Is64BitOperatingSystem) {
    throw 'Este instalador es para Windows de 64 bits.'
}

# 1. Double Commander portable ------------------------------------------------
if (-not (Test-Path $Exe) -or $Reinstalar) {
    Write-Host "Descargando Double Commander $DcVersion..."
    $zip = Join-Path $env:TEMP "doublecmd-$DcVersion.zip"
    Invoke-WebRequest -Uri $DcZipUrl -OutFile $zip -UseBasicParsing
    $hash = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
    if ($hash -ne $DcZipSha) {
        Remove-Item $zip
        throw "El SHA-256 del zip no coincide ($hash). Instalacion cancelada."
    }
    # Conservar la configuracion del usuario si ya existia.
    $previa = $null
    if (Test-Path $Ajustes) {
        $previa = Join-Path $env:TEMP 'lemeit-dc-settings'
        Remove-Item -Recurse -Force $previa -ErrorAction SilentlyContinue
        Copy-Item -Recurse $Ajustes $previa
    }
    Write-Host "Instalando en $Destino"
    New-Item -ItemType Directory -Force -Path $Destino | Out-Null
    Expand-Archive -Path $zip -DestinationPath $Destino -Force
    Remove-Item $zip
    if ($previa) {
        Copy-Item -Recurse -Force (Join-Path $previa '*') $Ajustes
        Remove-Item -Recurse -Force $previa
    }
}

# 2. Configuracion lemeit -----------------------------------------------------
New-Item -ItemType Directory -Force -Path $Ajustes | Out-Null
# doublecmd.inf en settings\ = modo portable (la config vive aca).
if (-not (Test-Path (Join-Path $Ajustes 'doublecmd.inf'))) {
    New-Item -ItemType File -Path (Join-Path $Ajustes 'doublecmd.inf') | Out-Null
}
$xml = Join-Path $Ajustes 'doublecmd.xml'
# Version de la configuracion lemeit: si cambio, se reemplaza (con copia .bak).
$VersionConfig = '3'
$marca = Join-Path $Ajustes 'lemeit-version-config'
$vieja = (Test-Path $marca) -and ((Get-Content $marca -Raw).Trim() -eq $VersionConfig)
if ((Test-Path $xml) -and $vieja -and -not $Reinstalar) {
    Write-Host 'Ya hay una configuracion; la dejo como esta (usa -Reinstalar para pisarla).'
} else {
    foreach ($f in 'doublecmd.xml', 'colors.json') {
        $dst = Join-Path $Ajustes $f
        if (Test-Path $dst) { Copy-Item -Force $dst "$dst.bak" }
        Copy-Item -Force (Join-Path $Config $f) $dst
    }
}
Set-Content -Encoding ASCII -Path $marca -Value $VersionConfig

# Boton luna/sol (cambiar-tema.cmd) y boton (i) con la pagina Acerca de.
Copy-Item -Force (Join-Path $PSScriptRoot 'cambiar-tema.cmd') $Dc
Copy-Item -Force (Join-Path $Raiz 'iconos\acerca.png') $Dc
$html = [IO.File]::ReadAllText((Join-Path $Raiz 'acerca\acerca.html')).Replace('__VERSION__', '0.2.0')
[IO.File]::WriteAllText((Join-Path $Dc 'acerca.html'), $html, (New-Object System.Text.UTF8Encoding($false)))
Copy-Item -Force (Join-Path $Raiz 'iconos\tema-*.png') $Ajustes
$oscuro = switch ($Tema) {
    'oscuro' { $true }
    'claro'  { $false }
    default  { (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -ErrorAction SilentlyContinue).AppsUseLightTheme -eq 0 }
}
$icono = if ($oscuro) { 'tema-luna.png' } else { 'tema-sol.png' }
Copy-Item -Force (Join-Path $Ajustes $icono) (Join-Path $Ajustes 'tema.png')

# Tema: 1 = sigue a Windows, 2 = siempre oscuro, 3 = siempre claro.
$modo = @{ auto = 1; oscuro = 2; claro = 3 }[$Tema]
Set-Content -Encoding ASCII -Path (Join-Path $Ajustes 'doublecmd.cfg') `
    -Value @('SplashForm=0', "DarkMode=$modo")

# 3. JetBrains Mono (por usuario) --------------------------------------------
$fuentes = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
$regFuentes = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
$hayFuente = (Test-Path (Join-Path $env:WINDIR 'Fonts\JetBrainsMono-Regular.ttf')) -or
             (Test-Path (Join-Path $fuentes 'JetBrainsMono-Regular.ttf'))
if (-not $hayFuente) {
    Write-Host 'Instalando JetBrains Mono...'
    New-Item -ItemType Directory -Force -Path $fuentes | Out-Null
    if (-not (Test-Path $regFuentes)) { New-Item -Force -Path $regFuentes | Out-Null }
    $base = 'https://raw.githubusercontent.com/JetBrains/JetBrainsMono/v2.304/fonts/ttf'
    foreach ($v in @(@('Regular', 'JetBrains Mono (TrueType)'),
                     @('Bold', 'JetBrains Mono Bold (TrueType)'),
                     @('Italic', 'JetBrains Mono Italic (TrueType)'))) {
        $archivo = "JetBrainsMono-$($v[0]).ttf"
        $ruta = Join-Path $fuentes $archivo
        Invoke-WebRequest -Uri "$base/$archivo" -OutFile $ruta -UseBasicParsing
        New-ItemProperty -Force -Path $regFuentes -Name $v[1] -Value $ruta | Out-Null
    }
}

# 4. Accesos directos ---------------------------------------------------------
$shell = New-Object -ComObject WScript.Shell
$lugares = @(
    (Join-Path ([Environment]::GetFolderPath('Programs')) 'lemeit commander grafico.lnk'),
    (Join-Path ([Environment]::GetFolderPath('Desktop')) 'lemeit commander grafico.lnk')
)
foreach ($lnk in $lugares) {
    $s = $shell.CreateShortcut($lnk)
    $s.TargetPath = $Exe
    $s.WorkingDirectory = $env:USERPROFILE
    $s.IconLocation = "$Exe,0"
    $s.Description = 'Gestor de archivos de doble panel con la identidad de lemeit'
    $s.Save()
}

Write-Host ''
Write-Host "Listo. Abri 'lemeit commander grafico' desde el menu Inicio o el Escritorio."
Write-Host "Tema: $Tema   Carpeta: $Destino"
