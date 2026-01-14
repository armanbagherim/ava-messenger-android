@echo off
setlocal enabledelayedexpansion

echo === شروع آماده‌سازی وب FluffyChat ===

:: 1. چک کردن Rust
rustc --version >nul 2>&1
if %errorlevel% neq 0 (
  echo Rust پیدا نشد! داره نصب می‌شه...
  powershell -Command "Invoke-WebRequest -Uri https://static.rust-lang.org/rustup/dist/x86_64-pc-windows-msvc/rustup-init.exe -OutFile rustup-init.exe"
  rustup-init.exe -y
  set "PATH=%USERPROFILE%\.cargo\bin;%PATH%"
) else (
  echo Rust نصب هست:
  rustc --version
)

rustup update
rustup target add wasm32-unknown-unknown

:: 2. استخراج نسخه flutter_vodozemac با PowerShell (بدون نیاز به yq)
echo در حال خواندن نسخه flutter_vodozemac از pubspec.yaml...
for /f "delims=" %%i in ('powershell -Command "(Get-Content ..\pubspec.yaml | Select-String 'flutter_vodozemac:').Line"') do set "line=%%i"
set "version=!line:*flutter_vodozemac:!"
set "version=!version:"=!"
set "version=!version:^=!"
set "version=!version: =!"

if "!version!"=="" (
  echo خطا: نسخه flutter_vodozemac در pubspec.yaml پیدا نشد یا خط اشتباهه!
  echo مثال درست:
  echo flutter_vodozemac: ^0.1.0
  echo یا
  echo flutter_vodozemac: "0.1.0"
  pause
  exit /b 1
)

echo نسخه پیدا شده: !version!

:: 3. پاک کردن فولدر قدیمی
if exist .vodozemac rmdir /s /q .vodozemac

:: 4. clone repo
echo در حال clone کردن repo...
git clone https://github.com/famedly/dart-vodozemac.git -b v!version! .vodozemac >nul 2>&1
if %errorlevel% neq 0 (
  echo branch v!version! پیدا نشد، fallback به main...
  git clone https://github.com/famedly/dart-vodozemac.git .vodozemac
)

cd .vodozemac

:: 5. نصب flutter_rust_bridge_codegen (با --force اگر قبلاً نصب بود)
echo نصب flutter_rust_bridge_codegen...
cargo install flutter_rust_bridge_codegen --locked --force

:: 6. generate و build
echo generate کد...
flutter_rust_bridge_codegen generate

echo build برای وب...
flutter_rust_bridge_codegen build --web --release

cd ..

:: 7. کپی فایل‌ها
echo کپی فایل‌های vodozemac...
if not exist ..\assets\vodozemac mkdir ..\assets\vodozemac
copy .vodozemac\dart\web\pkg\vodozemac_bindings_dart.* ..\assets\vodozemac\ >nul 2>&1
if %errorlevel% neq 0 (
  echo هشدار: فایل‌های vodozemac کپی نشد — شاید build موفق نبود
) else (
  echo فایل‌ها با موفقیت کپی شدن
)

rmdir /s /q .vodozemac

:: 8. native_imaging
echo دانلود و نصب native_imaging...
cd ..\web
powershell -Command "Invoke-WebRequest -Uri 'https://github.com/famedly/dart_native_imaging/releases/download/v0.2.1/native_imaging.zip' -OutFile native_imaging.zip"
powershell -Command "Expand-Archive -Path native_imaging.zip -DestinationPath . -Force"
move js\* . >nul 2>&1
rmdir js 2>nul
del native_imaging.zip
cd ..

:: 9. pub get
echo flutter pub get...
flutter pub get

:: 10. کامپایل native_executor اگر وجود داشته باشه
if exist web\native_executor.dart (
  echo کامپایل native_executor.dart...
  dart compile js web\native_executor.dart -o web\native_executor.js -m
) else (
  echo فایل native_executor.dart وجود نداره — احتمالاً لازم نیست
)

echo === آماده‌سازی وب تمام شد! ===
echo حالا از روت پروژه بزن:
echo flutter build web --release
echo یا
echo flutter run -d chrome

pause