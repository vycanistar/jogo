# ==========================================================
#  instalar_ambiente.ps1 — chamado pelo 1_instalar_ambiente.bat
#  Instala tudo dentro de <Raiz>\ambiente\ (nada vai para o sistema).
#  Pode ser rodado várias vezes: etapas já concluídas são puladas.
# ==========================================================
param([Parameter(Mandatory = $true)][string]$Raiz)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # deixa o Invoke-WebRequest muito mais rápido
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# ---------- Versões (mudar aqui quando atualizar) ----------
$GodotVersion   = '4.8'
$GodotTag       = "$GodotVersion-stable"
$TemplatesDir   = "$GodotVersion.stable"
$BuildTools     = '36.1.0'    # exigido pela Godot 4.8
$AndroidPlatform = 'android-36'
$CmdlineFallback = 'commandlinetools-win-17093898_latest.zip'

$Ambiente   = Join-Path $Raiz 'ambiente'
$Downloads  = Join-Path $Ambiente '_downloads'
$GodotDir   = Join-Path $Ambiente 'godot'
$JdkDir     = Join-Path $Ambiente 'jdk17'
$SdkDir     = Join-Path $Ambiente 'android-sdk'
$Keystore   = Join-Path $Ambiente 'debug.keystore'

New-Item -ItemType Directory -Force -Path $Ambiente, $Downloads | Out-Null

function Write-Etapa([string]$texto) { Write-Host "`n==== $texto ====" -ForegroundColor Cyan }

# Baixa um arquivo mostrando progresso (curl.exe vem no Windows 10/11).
function Get-Arquivo([string]$url, [string]$destino) {
    if (Test-Path $destino) { Write-Host "Já baixado: $destino"; return }
    Write-Host "Baixando $url"
    $tmp = "$destino.parcial"
    if (Get-Command curl.exe -ErrorAction SilentlyContinue) {
        & curl.exe -L --fail --retry 3 -C - -o $tmp $url
        if ($LASTEXITCODE -ne 0) { throw "Falha no download: $url" }
    } else {
        Invoke-WebRequest -Uri $url -OutFile $tmp -UseBasicParsing
    }
    Move-Item -Force $tmp $destino
}

# Descompacta um .zip (usa tar.exe, bem mais rápido que Expand-Archive).
function Expand-Zip([string]$zip, [string]$destino) {
    New-Item -ItemType Directory -Force -Path $destino | Out-Null
    if (Get-Command tar.exe -ErrorAction SilentlyContinue) {
        & tar.exe -xf $zip -C $destino
        if ($LASTEXITCODE -ne 0) { throw "Falha ao descompactar $zip" }
    } else {
        Expand-Archive -Force -Path $zip -DestinationPath $destino
    }
}

# ---------- 1. Godot ----------
Write-Etapa "1/5 Godot $GodotTag"
$godotExe = Join-Path $GodotDir "Godot_v$GodotTag`_win64.exe"
if (-not (Test-Path $godotExe)) {
    $zip = Join-Path $Downloads "Godot_v$GodotTag`_win64.exe.zip"
    Get-Arquivo "https://github.com/godotengine/godot/releases/download/$GodotTag/Godot_v$GodotTag`_win64.exe.zip" $zip
    Expand-Zip $zip $GodotDir
}
# Arquivo "._sc_" = modo autocontido: a Godot guarda configurações e templates
# em ambiente\godot\editor_data\ (não mexe no AppData do Windows).
New-Item -ItemType File -Force -Path (Join-Path $GodotDir '._sc_') | Out-Null
Write-Host "OK: $godotExe"

# ---------- 2. Export templates (só os de Android) ----------
Write-Etapa "2/5 Export templates $TemplatesDir (download de ~1,3 GB, só na primeira vez)"
$tplDir = Join-Path $GodotDir "editor_data\export_templates\$TemplatesDir"
if (-not (Test-Path (Join-Path $tplDir 'android_debug.apk'))) {
    $tpz = Join-Path $Downloads "Godot_v$GodotTag`_export_templates.tpz"
    Get-Arquivo "https://github.com/godotengine/godot/releases/download/$GodotTag/Godot_v$GodotTag`_export_templates.tpz" $tpz
    New-Item -ItemType Directory -Force -Path $tplDir | Out-Null
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $arq = [System.IO.Compression.ZipFile]::OpenRead($tpz)
    try {
        foreach ($e in $arq.Entries) {
            # Extrai só o necessário para Android (economiza ~1 GB de disco)
            if ($e.FullName -match '^templates/(android_.*|version\.txt)$') {
                $alvo = Join-Path $tplDir $e.Name
                [System.IO.Compression.ZipFileExtensions]::ExtractToFile($e, $alvo, $true)
                Write-Host "  extraído: $($e.Name)"
            }
        }
    } finally { $arq.Dispose() }
    Remove-Item -Force $tpz   # o .tpz não é mais necessário
}
Write-Host "OK: $tplDir"

# ---------- 3. JDK 17 (Eclipse Temurin) ----------
Write-Etapa '3/5 Java JDK 17 (Eclipse Temurin)'
if (-not (Test-Path (Join-Path $JdkDir 'bin\java.exe'))) {
    $zip = Join-Path $Downloads 'jdk17.zip'
    Get-Arquivo 'https://api.adoptium.net/v3/binary/latest/17/ga/windows/x64/jdk/hotspot/normal/eclipse' $zip
    $tmp = Join-Path $Downloads 'jdk17_tmp'
    if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
    Expand-Zip $zip $tmp
    $interna = Get-ChildItem $tmp -Directory | Select-Object -First 1   # ex.: jdk-17.0.x+y
    if (Test-Path $JdkDir) { Remove-Item -Recurse -Force $JdkDir }
    Move-Item $interna.FullName $JdkDir
    Remove-Item -Recurse -Force $tmp
}
$env:JAVA_HOME = $JdkDir
$env:PATH = "$JdkDir\bin;$env:PATH"
Write-Host "OK: $JdkDir"

# ---------- 4. Android SDK ----------
Write-Etapa "4/5 Android SDK (platform-tools, build-tools $BuildTools, $AndroidPlatform)"
$sdkmanager = Join-Path $SdkDir 'cmdline-tools\latest\bin\sdkmanager.bat'
if (-not (Test-Path $sdkmanager)) {
    $nome = $CmdlineFallback
    try {   # descobre a versão mais nova das command-line tools no repositório do Google
        $xml = (Invoke-WebRequest -UseBasicParsing 'https://dl.google.com/android/repository/repository2-1.xml').Content
        $achados = [regex]::Matches($xml, 'commandlinetools-win-(\d+)_latest\.zip') |
            Sort-Object { [int64]$_.Groups[1].Value } -Descending
        if ($achados.Count -gt 0) { $nome = $achados[0].Value }
    } catch { Write-Host 'Usando versão padrão das command-line tools.' }
    $zip = Join-Path $Downloads $nome
    Get-Arquivo "https://dl.google.com/android/repository/$nome" $zip
    $tmp = Join-Path $Downloads 'cmdline_tmp'
    if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
    Expand-Zip $zip $tmp
    $destino = Join-Path $SdkDir 'cmdline-tools\latest'
    New-Item -ItemType Directory -Force -Path (Split-Path $destino) | Out-Null
    if (Test-Path $destino) { Remove-Item -Recurse -Force $destino }
    Move-Item (Join-Path $tmp 'cmdline-tools') $destino
    Remove-Item -Recurse -Force $tmp
}
$env:ANDROID_HOME = $SdkDir
Write-Host 'Aceitando licenças do Android SDK...'
('y' + [Environment]::NewLine) * 30 | & $sdkmanager --sdk_root="$SdkDir" --licenses | Out-Null
Write-Host 'Instalando pacotes (pode levar alguns minutos)...'
& $sdkmanager --sdk_root="$SdkDir" 'platform-tools' "build-tools;$BuildTools" "platforms;$AndroidPlatform"
if ($LASTEXITCODE -ne 0) { throw 'sdkmanager falhou ao instalar os pacotes.' }
if (-not (Test-Path (Join-Path $SdkDir 'platform-tools\adb.exe'))) { throw 'adb.exe não foi instalado.' }
Write-Host "OK: $SdkDir"

# ---------- 5. Keystore de debug ----------
Write-Etapa '5/5 Keystore de debug'
if (-not (Test-Path $Keystore)) {
    & (Join-Path $JdkDir 'bin\keytool.exe') -genkeypair -v -keystore $Keystore `
        -storepass android -keypass android -alias androiddebugkey `
        -keyalg RSA -keysize 2048 -validity 10000 `
        -dname 'CN=Android Debug,O=Android,C=US' | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'keytool falhou ao criar a keystore.' }
}
Write-Host "OK: $Keystore"

Remove-Item -Recurse -Force $Downloads -ErrorAction SilentlyContinue
Write-Host "`nTudo instalado em $Ambiente" -ForegroundColor Green
exit 0
