@echo off
rem ==========================================================
rem  ver_log_celular.bat  (DOIS CLIQUES)
rem  Mostra as mensagens da Godot vindas do celular e salva em
rem  <raiz>\build\log_celular.txt  -> mande esse arquivo ao Claude.
rem  Para parar: Ctrl+C (ou feche a janela).
rem ==========================================================
call "%~dp0_caminhos.bat"
if not exist "%BUILD%" mkdir "%BUILD%"
"%ADB%" logcat -c
echo Gravando log em %BUILD%\log_celular.txt
echo Abra o jogo no celular agora. Ctrl+C para parar.
echo.
powershell -NoProfile -Command "& '%ADB%' logcat -s godot:V GodotPlugin:V AndroidRuntime:E DEBUG:V *:F | Tee-Object -FilePath '%BUILD%\log_celular.txt'"
pause
