<#
.SYNOPSIS
  Script automatizado para preparar e gerar o APK do aplicativo CCB Social Berardo (Flutter + Supabase).
#>

param(
  [string]$SupabaseUrl = "",
  [string]$SupabaseAnonKey = ""
)

$ErrorActionPreference = "Stop"

Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host "  CCB SOCIAL BERARDO - GERADOR DE APK (FLUTTER)      " -ForegroundColor Cyan
Write-Host "=====================================================" -ForegroundColor Cyan

# Verifica se o Flutter está no PATH ou em caminhos comuns
$flutterCmd = Get-Command flutter -ErrorAction SilentlyContinue
if (-not $flutterCmd) {
  $possiblePaths = @(
    "C:\src\flutter\bin\flutter.bat",
    "C:\flutter\bin\flutter.bat",
    "$env:LOCALAPPDATA\flutter\bin\flutter.bat",
    "$env:USERPROFILE\flutter\bin\flutter.bat",
    "$env:USERPROFILE\fvm\default\bin\flutter.bat"
  )
  foreach ($p in $possiblePaths) {
    if (Test-Path $p) {
      $flutterDir = Split-Path $p -Parent
      $env:PATH = "$flutterDir;$env:PATH"
      $flutterCmd = Get-Command flutter -ErrorAction SilentlyContinue
      break
    }
  }
}

if (-not $flutterCmd) {
  Write-Host "`n[!] O Flutter SDK nao foi encontrado no PATH deste computador." -ForegroundColor Yellow
  Write-Host "Voce tem 2 opcoes simples para gerar o arquivo .apk:" -ForegroundColor White
  Write-Host "  1) Sem instalar nada no PC (via GitHub Actions):" -ForegroundColor Green
  Write-Host "     Suba esta pasta para um repositorio no GitHub. O arquivo .github/workflows/build_apk.yml"
  Write-Host "     vai compilar o APK automaticamente na nuvem e disponibilizar para download na aba 'Actions'!"
  Write-Host "  2) Instalando o Flutter + Android SDK localmente:" -ForegroundColor Green
  Write-Host "     Execute: winget install -e --id Google.Flutter"
  Write-Host "     Depois rode novamente: .\gerar_apk.ps1"
  exit 1
}

Write-Host "`n[1/4] Gerando arquivos nativos Android (caso nao existam)..." -ForegroundColor Cyan
if (-not (Test-Path "android")) {
  flutter create --platforms=android --org br.org.ccbsocial --project-name ccb_social .
}

Write-Host "`n[2/4] Baixando pacotes do pubspec.yaml..." -ForegroundColor Cyan
flutter pub get

Write-Host "`n[3/4] Compilando APK Release..." -ForegroundColor Cyan
flutter build apk --release `
  --dart-define=SUPABASE_URL="$SupabaseUrl" `
  --dart-define=SUPABASE_ANON_KEY="$SupabaseAnonKey"

$apkPath = Join-Path $PSScriptRoot "build\app\outputs\flutter-apk\app-release.apk"
if (Test-Path $apkPath) {
  Write-Host "`n[4/4] APK gerado com sucesso!" -ForegroundColor Green
  Write-Host "Arquivo disponível em: $apkPath" -ForegroundColor Green
}

