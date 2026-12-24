@echo off
setlocal
cd /d "%~dp0Bin" || exit /b 1
if not exist "asi\" mkdir "asi" || exit /b 1
set "EMI_ASI=1"
start "" "Multi Theft Auto.exe" "mtasa://127.0.0.1:22010"
