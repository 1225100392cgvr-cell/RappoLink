@echo off
cd /d "%~dp0"
set FL=C:\Flutter\flutter\bin\flutter.bat
if not exist "%FL%" set FL=flutter
echo === INICIO %date% %time% > revisar_log.txt
echo === PUB >> revisar_log.txt
call "%FL%" pub get >> revisar_log.txt 2>&1
echo === ANALYZE >> revisar_log.txt
call "%FL%" analyze --no-fatal-infos >> revisar_log.txt 2>&1
echo === TEST >> revisar_log.txt
call "%FL%" test >> revisar_log.txt 2>&1
echo === FIN >> revisar_log.txt
