@echo off
setlocal enabledelayedexpansion
title Free Fire Tournament App Launcher

echo ========================================================
echo       FREE FIRE TOURNAMENT - WEB RUNNER
echo ========================================================
echo.

:: 1. Check and Start MySQL
tasklist /fi "imagename eq mysqld.exe" | findstr /i "mysqld.exe" >nul
if %errorlevel% neq 0 (
    echo [*] Starting MySQL Database...
    start /b "" "C:\xampp\mysql\bin\mysqld.exe" --defaults-file="C:\xampp\mysql\bin\my.ini" --standalone
    timeout /t 2 /nobreak >nul
) else (
    echo [v] MySQL Database is running.
)

:: 2. Check and Start Apache
tasklist /fi "imagename eq httpd.exe" | findstr /i "httpd.exe" >nul
if %errorlevel% neq 0 (
    echo [*] Starting Apache Web Server...
    start /b "" "C:\xampp\apache\bin\httpd.exe" -d "C:\xampp\apache"
    timeout /t 2 /nobreak >nul
) else (
    echo [v] Apache Web Server is running.
)

:: 3. Check and Start Web Host on Port 5050
netstat -ano | findstr ":5050" | findstr "LISTENING" >nul
if %errorlevel% neq 0 (
    echo [*] Starting Flutter Web Host on http://localhost:5050...
    start /b "" php -S 0.0.0.0:5050 -t "C:\xampp\htdocs\ff-tournament\flutter_app\build\web" "C:\xampp\htdocs\ff-tournament\flutter_app\web_router.php"
    timeout /t 2 /nobreak >nul
) else (
    echo [v] Flutter Web Host is active on http://localhost:5050.
)

:: 4. Launch Chrome
echo.
echo [*] Opening Free Fire Tournament in Google Chrome...
start "" "C:\Program Files\Google\Chrome\Application\chrome.exe" "http://localhost:5050"

echo.
echo ========================================================
echo [SUCCESS] App is open at http://localhost:5050
echo ========================================================
timeout /t 4 >nul
