# ──────────────────────────────────────────────────────────────────────────────
# tool/setup_launcher.ps1
#
# One-command icon regeneration for all platforms.
# Run from the project root:
#   .\tool\setup_launcher.ps1
#
# What it does:
#   1. Fetches / updates packages  (flutter pub get)
#   2. Draws the kawaii icon       (dart run tool/generate_icon.dart)
#   3. Stamps icons to all targets (dart run flutter_launcher_icons)
# ──────────────────────────────────────────────────────────────────────────────

$ErrorActionPreference = "Stop"

Write-Host "`n🌸  My Waifus TicTacToe — icon setup`n" -ForegroundColor Magenta

# 1. Packages
Write-Host "📦  flutter pub get..." -ForegroundColor Cyan
flutter pub get

# 2. Generate source PNG files
Write-Host "`n🎨  Generating kawaii icon (1024×1024)..." -ForegroundColor Cyan
dart run tool/generate_icon.dart

# 3. Apply to all platforms
Write-Host "`n🚀  Applying icons to all platforms..." -ForegroundColor Cyan
dart run flutter_launcher_icons

Write-Host "`n✅  Done!  Icons are ready for Android, Web, Windows and Linux." -ForegroundColor Green
Write-Host "    Next step for Play Store:  copy android/key.properties.template → android/key.properties" -ForegroundColor Yellow
Write-Host "    and fill in your keystore credentials, then run:  flutter build appbundle --release`n" -ForegroundColor Yellow
