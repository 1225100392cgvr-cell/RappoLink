@echo off
cd /d "%~dp0"
set FL=C:\Flutter\flutter\bin\flutter.bat
if not exist "%FL%" set FL=flutter
echo === WEB > web_log2.txt
echo Iniciando RappoLink en http://localhost:8100 (cierra esta ventana para detenerlo)
call "%FL%" run -d web-server --web-port 8100 >> web_log2.txt 2>&1
