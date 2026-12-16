param([string]$Defines = 'config/defines.local.json')
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not (Test-Path -LiteralPath $Defines)) { throw 'Falta la configuración pública de Supabase.' }
$config = Get-Content -LiteralPath $Defines -Raw | ConvertFrom-Json
$allowed = @('SUPABASE_URL', 'SUPABASE_PUBLISHABLE_KEY')
foreach ($property in $config.PSObject.Properties.Name) {
  if ($property -notin $allowed) { throw "Variable no permitida en Flutter: $property" }
}
if ($config.SUPABASE_URL -notmatch '^https://[^/]+/?$' -or $config.SUPABASE_PUBLISHABLE_KEY -notmatch '^sb_publishable_') {
  throw 'Completa la URL HTTPS y la clave pública sb_publishable_ del proyecto existente.'
}
flutter build web --release "--dart-define-from-file=$Defines"
if ($LASTEXITCODE -ne 0) { throw 'Falló la compilación Web.' }
foreach ($asset in 'vercel.json','index.html','sqlite3.wasm','drift_worker.js','main.dart.js') {
  if (-not (Test-Path -LiteralPath "build/web/$asset")) { throw "Falta $asset en el paquete Web." }
}
Write-Output 'Paquete listo en build/web. Revisa y ejecuta: vercel build/web'
