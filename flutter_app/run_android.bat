@echo off
set "JAVA_HOME=C:\Users\admin\jdk17\jdk-17.0.10+7"
set "PATH=C:\flutter\bin;C:\Android\sdk\platform-tools;%PATH%"
cd /d "%~dp0"
echo Starting FF Tournament App on connected Android / Vysor device...
flutter run
pause
