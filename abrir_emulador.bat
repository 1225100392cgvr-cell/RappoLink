@echo off
cd /d "%~dp0"
set FL=C:\Flutter\flutter\bin\flutter.bat
set SDK=C:\Users\Cris_\AppData\Local\Android\sdk
set ADB=%SDK%\platform-tools\adb.exe
echo === EMULADOR > emu_log.txt
echo Cerrando emuladores anteriores...
taskkill /f /im qemu-system-x86_64.exe >nul 2>&1
taskkill /f /im emulator.exe >nul 2>&1
taskkill /f /im crashpad_handler.exe >nul 2>&1
timeout /t 3 /nobreak >nul
start "Emulador Android" /min cmd /c ""%SDK%\emulator\emulator.exe" -avd medium_phone -no-snapshot-load -no-boot-anim -gpu swiftshader_indirect -feature -Vulkan > "%~dp0emu_out.txt" 2>&1"
echo Esperando a que encienda el emulador (puede tardar 2-4 minutos)...
set /a N=0
:espera
set /a N+=1
if %N% GTR 120 (echo === TIEMPO AGOTADO >> emu_log.txt & goto fin)
"%ADB%" shell getprop sys.boot_completed 2>nul | findstr "1" >nul
if errorlevel 1 (timeout /t 3 /nobreak >nul & goto espera)
echo === ENCENDIDO >> emu_log.txt
"%ADB%" devices >> emu_log.txt 2>&1
echo Compilando e instalando RappoLink...
call "%FL%" run -d emulator-5554 >> emu_log.txt 2>&1
:fin
echo === FIN >> emu_log.txt
