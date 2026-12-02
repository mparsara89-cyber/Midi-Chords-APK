Midi Chords - نسخه اندروید
==========================

محتویات:
- www/index.html       : همان برنامه (بدون تغییر محتوا)
- android-res/         : آیکون‌های برنامه (از لوگوی جدید)
- capacitor.config.json / package.json : تنظیمات پروژه
- Build-Android.ps1    : ساخت خودکار فایل APK روی ویندوز
- .github/workflows/build-apk.yml : ساخت APK روی GitHub (بدون نصب چیزی)

روش ۱ - ساخت روی ویندوز:
1) Node.js (LTS) از https://nodejs.org
2) JDK 17 (Temurin) از https://adoptium.net
3) Android Studio از https://developer.android.com/studio  (یک‌بار باز کنید تا SDK دانلود شود)
4) در همین پوشه PowerShell باز کنید و اجرا کنید:
     Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
     .\Build-Android.ps1
5) خروجی: Midi-Chords-1.0.1.apk در همین پوشه

روش ۲ - بدون نصب هیچ ابزاری (GitHub):
1) یک مخزن (Repository) خصوصی در github.com بسازید و تمام فایل‌های این پوشه را آپلود کنید.
2) تب Actions > Build Android APK > Run workflow
3) بعد از چند دقیقه، فایل Midi-Chords-APK را از بخش Artifacts دانلود کنید.

نصب روی گوشی:
فایل APK را به گوشی منتقل کنید، باز کنید و اجازه «نصب از منابع ناشناس» را بدهید.

نکته: فونت‌های برنامه از Google Fonts بارگذاری می‌شوند؛ بدون اینترنت از فونت پیش‌فرض گوشی استفاده می‌شود.
