@echo off
chcp 65001 > nul
setlocal EnableDelayedExpansion

:: ══════════════════════════════════════════════════════════════
:: سكريبت تثبيت Cloudflare Tunnel - Windows
:: ══════════════════════════════════════════════════════════════

title Cloudflare Tunnel Installer - Mini App

echo.
echo ╔════════════════════════════════════════════════════════╗
echo ║   🌐 Cloudflare Tunnel Installer for Windows          ║
echo ║   Mini App - بوت النتائج الجامعية                      ║
echo ╚════════════════════════════════════════════════════════╝
echo.

:: ══════════════════════════════════════
:: الخطوة 1: التحقق من صلاحيات المسؤول
:: ══════════════════════════════════════
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 📋 الخطوة 1: التحقق من الصلاحيات
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [!] يجب تشغيل هذا السكريبت كمسؤول ^(Administrator^)
    echo.
    echo     اضغط كليك يمين على الملف واختر "Run as administrator"
    echo.
    pause
    exit /b 1
)
echo [✓] صلاحيات المسؤول متوفرة

:: ══════════════════════════════════════
:: الخطوة 2: التحقق من وجود Cloudflared
:: ══════════════════════════════════════
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 📥 الخطوة 2: تحميل Cloudflared
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

set "CLOUDFLARED_PATH=C:\cloudflared"
set "CLOUDFLARED_EXE=%CLOUDFLARED_PATH%\cloudflared.exe"

if exist "%CLOUDFLARED_EXE%" (
    echo [!] Cloudflared مثبت بالفعل
    "%CLOUDFLARED_EXE%" --version
    echo.
    set /p REINSTALL="هل تريد إعادة التثبيت؟ (y/n): "
    if /i not "!REINSTALL!"=="y" goto :skip_download
)

:: إنشاء المجلد
if not exist "%CLOUDFLARED_PATH%" mkdir "%CLOUDFLARED_PATH%"

:: تحديد المعمارية
if "%PROCESSOR_ARCHITECTURE%"=="AMD64" (
    set "DOWNLOAD_URL=https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe"
    echo [i] نظام 64-bit
) else (
    set "DOWNLOAD_URL=https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-386.exe"
    echo [i] نظام 32-bit
)

:: تحميل الملف
echo [i] جاري التحميل...
echo     %DOWNLOAD_URL%
echo.

:: استخدام PowerShell للتحميل
powershell -Command "& {Invoke-WebRequest -Uri '%DOWNLOAD_URL%' -OutFile '%CLOUDFLARED_EXE%'}"

if exist "%CLOUDFLARED_EXE%" (
    echo [✓] تم التحميل بنجاح
) else (
    echo [✗] فشل التحميل!
    echo     جرب التحميل يدوياً من:
    echo     https://developers.cloudflare.com/cloudflare-one/connections/connect-apps/install-and-setup/installation/
    pause
    exit /b 1
)

:skip_download

:: إضافة للـ PATH
echo.
echo [i] إضافة Cloudflared للـ PATH...
setx PATH "%PATH%;%CLOUDFLARED_PATH%" /M > nul 2>&1
set "PATH=%PATH%;%CLOUDFLARED_PATH%"
echo [✓] تم إضافة المسار

:: التحقق من التثبيت
echo.
"%CLOUDFLARED_EXE%" --version
echo [✓] التحقق من التثبيت: نجح

:: ══════════════════════════════════════
:: الخطوة 3: إعداد مجلد الإعدادات
:: ══════════════════════════════════════
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 📁 الخطوة 3: إعداد المجلدات
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

set "CONFIG_PATH=%USERPROFILE%\.cloudflared"
if not exist "%CONFIG_PATH%" mkdir "%CONFIG_PATH%"
echo [✓] مجلد الإعدادات: %CONFIG_PATH%

:: ══════════════════════════════════════
:: الخطوة 4: اختيار طريقة التشغيل
:: ══════════════════════════════════════
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 🎯 الخطوة 4: اختيار طريقة التشغيل
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.
echo اختر طريقة التشغيل:
echo.
echo   1) 🚀 سريع ^(Quick Tunnel^) - رابط مؤقت يتغير كل مرة
echo   2) 🔒 دائم ^(Named Tunnel^) - رابط ثابت مع دومين خاص
echo.
set /p TUNNEL_TYPE="اختر (1 أو 2): "

if "%TUNNEL_TYPE%"=="1" goto :quick_tunnel
if "%TUNNEL_TYPE%"=="2" goto :named_tunnel
goto :quick_tunnel

:: ══════════════════════════════════════
:: الطريقة السريعة
:: ══════════════════════════════════════
:quick_tunnel
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 🚀 التشغيل السريع ^(Quick Tunnel^)
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

set /p PORT="أدخل رقم البورت (افتراضي: 5000): "
if "%PORT%"=="" set PORT=5000

echo.
echo [i] تأكد أن Mini App يعمل على البورت %PORT%
echo [i] جاري إنشاء النفق...
echo.
echo ═══════════════════════════════════════════════════════
echo   اضغط Ctrl+C لإيقاف النفق
echo ═══════════════════════════════════════════════════════
echo.

"%CLOUDFLARED_EXE%" tunnel --url http://localhost:%PORT%
goto :end

:: ══════════════════════════════════════
:: الطريقة الدائمة
:: ══════════════════════════════════════
:named_tunnel
echo.
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 🔒 إعداد النفق الدائم ^(Named Tunnel^)
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

:: تسجيل الدخول
echo.
echo [i] الخطوة 4.1: تسجيل الدخول لـ Cloudflare
echo [!] سيفتح المتصفح - سجل دخول واختر الدومين
echo.
pause

"%CLOUDFLARED_EXE%" tunnel login
echo [✓] تم تسجيل الدخول بنجاح

:: إنشاء النفق
echo.
echo [i] الخطوة 4.2: إنشاء النفق
set /p TUNNEL_NAME="أدخل اسم النفق (مثال: miniapp-bot): "
if "%TUNNEL_NAME%"=="" set TUNNEL_NAME=miniapp-bot

"%CLOUDFLARED_EXE%" tunnel create %TUNNEL_NAME%
echo [✓] تم إنشاء النفق: %TUNNEL_NAME%

:: إعداد الدومين
echo.
echo [i] الخطوة 4.3: إعداد الدومين
set /p DOMAIN="أدخل الدومين الفرعي الكامل (مثال: miniapp.yourdomain.com): "
set /p PORT="أدخل رقم البورت (افتراضي: 5000): "
if "%PORT%"=="" set PORT=5000

:: الحصول على معرف النفق
for /f "tokens=1" %%a in ('"%CLOUDFLARED_EXE%" tunnel list ^| findstr %TUNNEL_NAME%') do set TUNNEL_ID=%%a
echo [i] معرف النفق: %TUNNEL_ID%

:: إنشاء ملف الإعدادات
echo.
echo [i] الخطوة 4.4: إنشاء ملف الإعدادات

(
echo # Cloudflare Tunnel Configuration
echo # Mini App - بوت النتائج الجامعية
echo.
echo tunnel: %TUNNEL_ID%
echo credentials-file: %CONFIG_PATH%\%TUNNEL_ID%.json
echo.
echo ingress:
echo   - hostname: %DOMAIN%
echo     service: http://localhost:%PORT%
echo   - service: http_status:404
) > "%CONFIG_PATH%\config.yml"

echo [✓] تم إنشاء ملف الإعدادات: %CONFIG_PATH%\config.yml

:: ربط الدومين
echo.
echo [i] الخطوة 4.5: ربط الدومين بـ DNS
"%CLOUDFLARED_EXE%" tunnel route dns %TUNNEL_NAME% %DOMAIN%
echo [✓] تم ربط الدومين: %DOMAIN%

:: إنشاء سكريبت التشغيل
echo.
echo [i] الخطوة 4.6: إنشاء سكريبت التشغيل

(
echo @echo off
echo title Cloudflare Tunnel - %TUNNEL_NAME%
echo echo جاري تشغيل النفق...
echo echo الرابط: https://%DOMAIN%
echo echo.
echo "%CLOUDFLARED_EXE%" tunnel run %TUNNEL_NAME%
echo pause
) > "%CLOUDFLARED_PATH%\start_tunnel.bat"

echo [✓] تم إنشاء سكريبت التشغيل: %CLOUDFLARED_PATH%\start_tunnel.bat

:: تثبيت كخدمة Windows (اختياري)
echo.
set /p INSTALL_SERVICE="هل تريد تثبيت النفق كخدمة Windows (يعمل تلقائياً)؟ (y/n): "

if /i "%INSTALL_SERVICE%"=="y" (
    echo [i] جاري تثبيت الخدمة...
    "%CLOUDFLARED_EXE%" service install
    echo [✓] تم تثبيت الخدمة
    
    net start cloudflared
    echo [✓] تم تشغيل الخدمة
)

:: ملخص
echo.
echo ╔════════════════════════════════════════════════════════╗
echo ║                  ✅ تم الإعداد بنجاح!                  ║
echo ╚════════════════════════════════════════════════════════╝
echo.
echo 📋 ملخص الإعدادات:
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo   🏷️  اسم النفق:    %TUNNEL_NAME%
echo   🆔 معرف النفق:   %TUNNEL_ID%
echo   🌐 الرابط:        https://%DOMAIN%
echo   🔌 البورت المحلي: %PORT%
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.
echo 📌 طرق التشغيل:
echo   1. سكريبت:  %CLOUDFLARED_PATH%\start_tunnel.bat
echo   2. أمر:     cloudflared tunnel run %TUNNEL_NAME%
if /i "%INSTALL_SERVICE%"=="y" (
echo   3. خدمة:    net start cloudflared
)
echo.
echo 🎯 الخطوة التالية:
echo   1. تأكد أن Mini App يعمل: python mini_app/app.py
echo   2. أضف الرابط في BotFather: https://%DOMAIN%
echo.

:end
echo [✓] انتهى السكريبت بنجاح! 🎉
echo.
pause
