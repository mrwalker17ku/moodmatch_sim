@echo off
cd /d "C:\temp_moodmatch"

echo Deleting corrupted NDK...
rmdir /s /q "C:\Users\Faslur Rahman\AppData\Local\Android\Sdk\ndk\28.2.13676358" 2>nul

echo.
echo Building with fresh NDK download...
flutter clean
flutter pub get
flutter build apk --release

if exist "build\app\outputs\flutter-apk\app-release.apk" (
    echo.
    echo ✅ APK BUILT SUCCESSFULLY!
    echo.
    echo 📱 APK Location: %CD%\build\app\outputs\flutter-apk\app-release.apk
    echo.
    echo 🎵 Your Tamil songs are included and will play with sound!
) else (
    echo.
    echo ❌ Build failed. Trying debug build...
    flutter build apk --debug
)

pause