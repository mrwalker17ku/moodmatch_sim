@echo off
cd /d "C:\moodmatch_simple"

echo Creating Android configuration files...

:: Create directories
mkdir "android\app\src\main\kotlin\com\example\moodmatch_simple" 2>nul
mkdir "android\app\src\main\res\values" 2>nul

:: Create MainActivity.kt
echo package com.example.moodmatch_simple

import io.flutter.embedding.android.FlutterActivity

class MainActivity: FlutterActivity() {
} > "android\app\src\main\kotlin\com\example\moodmatch_simple\MainActivity.kt"

:: Create styles.xml
echo ^<?xml version="1.0" encoding="utf-8"?^> > "android\app\src\main\res\values\styles.xml"
echo ^<resources^> >> "android\app\src\main\res\values\styles.xml"
echo     ^<style name="LaunchTheme" parent="@android:style/Theme.Black.NoTitleBar"^> >> "android\app\src\main\res\values\styles.xml"
echo         ^<item name="android:windowBackground"^>@drawable/launch_background^</item^> >> "android\app\src\main\res\values\styles.xml"
echo         ^<item name="android:windowFullscreen"^>true^</item^> >> "android\app\src\main\res\values\styles.xml"
echo     ^</style^> >> "android\app\src\main\res\values\styles.xml"
echo. >> "android\app\src\main\res\values\styles.xml"
echo     ^<style name="NormalTheme" parent="@android:style/Theme.Black.NoTitleBar"^> >> "android\app\src\main\res\values\styles.xml"
echo         ^<item name="android:windowBackground"^>?android:colorBackground^</item^> >> "android\app\src\main\res\values\styles.xml"
echo         ^<item name="android:colorBackground"^>@android:color/white^</item^> >> "android\app\src\main\res\values\styles.xml"
echo     ^</style^> >> "android\app\src\main\res\values\styles.xml"
echo ^</resources^> >> "android\app\src\main\res\values\styles.xml"

echo.
echo ✅ Android configuration files created!
echo.
echo Now run: flutter clean ^&^& flutter pub get ^&^& flutter build apk --release
echo.

pause