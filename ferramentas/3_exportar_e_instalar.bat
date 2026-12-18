@echo off
rem ==========================================================
rem  3_exportar_e_instalar.bat  (DOIS CLIQUES)
rem  1) Gera o APK de debug pela linha de comando da Godot
rem  2) Instala no celular conectado por USB (adb install -r)
rem  3) Abre o jogo no celular
rem ==========================================================
setlocal
call "%~dp0_caminhos.bat"

if not exist "%GODOT_CONSOLE%" (
  echo Godot nao encontrada. Rode primeiro 1_instalar_ambiente.bat
  goto :erro
)
if not exist "%BUILD%" mkdir "%BUILD%"
if exist "%APK%" del "%APK%"

echo.
echo [1/4] Importando recursos do projeto...
"%GODOT_CONSOLE%" --headless --path "%PROJETO%" --import
echo.
echo [2/4] Exportando APK de debug...
"%GODOT_CONSOLE%" --headless --path "%PROJETO%" --export-debug "Android" "%APK%"
if not exist "%APK%" (
  echo.
  echo *** O APK NAO FOI GERADO. Copie as mensagens acima e mande para o Claude. ***
  goto :erro
)
echo APK gerado: %APK%

echo.
echo [3/4] Procurando o celular...
"%ADB%" start-server >nul 2>&1
set "ACHOU="
for /f "skip=1 tokens=1,2" %%A in ('adb devices') do (
  if "%%B"=="device" set "ACHOU=%%A"
  if "%%B"=="unauthorized" (
    echo Celular encontrado mas NAO AUTORIZADO.
    echo Desbloqueie o Samsung e toque em "Permitir" na janela de Depuracao USB.
    goto :erro
  )
)
if not defined ACHOU (
  echo Nenhum celular encontrado. Confira: cabo USB de dados, Depuracao USB ligada,
  echo e o modo USB do celular em "Transferir arquivos". Depois rode este .bat de novo.
  echo ^(O APK ja esta pronto em %APK% ^)
  goto :erro
)
echo Celular: %ACHOU%

echo.
echo [4/4] Instalando e abrindo no celular...
"%ADB%" install -r "%APK%"
if errorlevel 1 (
  echo *** Falha ao instalar. Se aparecer INSTALL_FAILED_UPDATE_INCOMPATIBLE,
  echo     desinstale o app "Operacao Sertao" do celular e rode de novo. ***
  goto :erro
)
"%ADB%" shell monkey -p %PACOTE% -c android.intent.category.LAUNCHER 1 >nul 2>&1
echo.
echo === PRONTO! O jogo deve estar abrindo no celular. ===
echo.
pause
exit /b 0

:erro
echo.
pause
exit /b 1
