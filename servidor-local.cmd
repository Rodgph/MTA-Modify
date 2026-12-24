@echo off
setlocal
cd /d "%~dp0Bin\server" || exit /b 1
if not exist "mods\deathmatch\desenvolvimento.conf" exit /b 1
"MTA Server64.exe" --config desenvolvimento.conf --ip 127.0.0.1
