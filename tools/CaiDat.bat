@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo Dang ghep file...
copy /b DoKeyBaiHat.zip.part00+DoKeyBaiHat.zip.part01+DoKeyBaiHat.zip.part02+DoKeyBaiHat.zip.part03+DoKeyBaiHat.zip.part04 DoKeyBaiHat.zip >nul
if errorlevel 1 (echo Loi ghep file & pause & exit /b 1)
echo Dang giai nen vao %LOCALAPPDATA%\DoKeyBaiHat ...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -Force -Path 'DoKeyBaiHat.zip' -DestinationPath $env:LOCALAPPDATA"
if errorlevel 1 (echo Loi giai nen & pause & exit /b 1)
echo Tao loi tat tren Desktop...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Desktop')+'\Do Key Bai Hat.lnk');$s.TargetPath=$env:LOCALAPPDATA+'\DoKeyBaiHat\Do Key Bai Hat.exe';$s.WorkingDirectory=$env:LOCALAPPDATA+'\DoKeyBaiHat';$s.Save()"
del DoKeyBaiHat.zip
echo Xong! Mo "Do Key Bai Hat" tren Desktop.
start "" "%LOCALAPPDATA%\DoKeyBaiHat\Do Key Bai Hat.exe"
pause
