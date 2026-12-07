# preparar_android.ps1 - AA4 (Grupo 1): genera los archivos de Android e iOS y el APK de SaborPedidos.
#
# Uso (desde la carpeta sabor_pedidos, en PowerShell):
#   powershell -ExecutionPolicy Bypass -File .\preparar_android.ps1 -ApiUrl https://TU-API.onrender.com
#
# -ApiUrl es la direccion de la API que usara el APK instalado:
#   - API en Render:            https://sabor-pedidos-api.onrender.com  (funciona en cualquier celular)
#   - API en tu PC (mismo Wi-Fi): http://192.168.1.20:3000             (usa la IP de tu PC)
#   - Emulador de Android:      http://10.0.2.2:3000

param(
    [string]$ApiUrl = "http://10.0.2.2:3000"
)

$ErrorActionPreference = "Stop"

function Paso($texto) { Write-Host "`n==> $texto" -ForegroundColor Cyan }

if (-not (Test-Path "pubspec.yaml")) {
    Write-Host "Ejecuta este script dentro de la carpeta sabor_pedidos." -ForegroundColor Red
    exit 1
}

# 1) Archivos fuente de las plataformas (no reemplaza lib/ ni test/: flutter create no pisa archivos existentes).
if (-not (Test-Path "android")) {
    Paso "Generando las carpetas android/ e ios/ con flutter create"
    flutter create --platforms=android,ios --org pe.edu.certus.grupo1 --project-name sabor_pedidos .
} else {
    Paso "La carpeta android/ ya existe; se conserva"
}

# 2) Permisos de red en el AndroidManifest principal.
#    flutter create solo pone el permiso INTERNET en los manifiestos de debug y profile,
#    por eso el APK de release no podria conectarse a la API sin este cambio.
Paso "Agregando el permiso INTERNET, el trafico HTTP y el nombre SaborPedidos al AndroidManifest"
$manifest = (Resolve-Path "android\app\src\main\AndroidManifest.xml").Path
$xml = [IO.File]::ReadAllText($manifest)
if ($xml -notmatch 'android\.permission\.INTERNET') {
    $xml = $xml -replace '(<manifest[^>]*>)', "`$1`r`n    <uses-permission android:name=`"android.permission.INTERNET`"/>"
}
if ($xml -notmatch 'usesCleartextTraffic') {
    # Necesario solo si la API usa http:// (PC o emulador). Con https:// (Render) no hace falta, pero no estorba.
    $xml = $xml -replace '<application', '<application android:usesCleartextTraffic="true"'
}
$xml = $xml -replace 'android:label="sabor_pedidos"', 'android:label="SaborPedidos"'
[IO.File]::WriteAllText($manifest, $xml)

# 3) Dependencias, analisis y pruebas antes de compilar.
Paso "flutter pub get"
flutter pub get
Paso "flutter analyze"
flutter analyze
Paso "flutter test"
flutter test
if ($LASTEXITCODE -ne 0) {
    Write-Host "Hay pruebas que fallan. Corrigelas antes de generar el APK." -ForegroundColor Red
    exit 1
}

# 4) APK de release apuntando a la API indicada.
Paso "Generando el APK de release con API_URL=$ApiUrl (la primera vez tarda varios minutos)"
flutter build apk --release --dart-define=API_URL=$ApiUrl

$apk = "build\app\outputs\flutter-apk\app-release.apk"
if (Test-Path $apk) {
    Copy-Item $apk "..\SaborPedidos_v1.3.0.apk" -Force
    Paso "Listo: APK copiado en ..\SaborPedidos_v1.3.0.apk"
} else {
    Write-Host "No se encontro el APK. Revisa los mensajes de error de arriba." -ForegroundColor Red
    exit 1
}
