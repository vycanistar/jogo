@echo off
rem ==========================================================
rem  criar_versao.bat  (DOIS CLIQUES)
rem  Copia o projeto + docs + ferramentas para versoes\vX.Y.Z\
rem  (a versao e lida de projeto\project.godot)
rem ==========================================================
setlocal
call "%~dp0_caminhos.bat"
for /f "tokens=2 delims==" %%V in ('findstr /b /c:"config/version=" "%PROJETO%\project.godot"') do set "VER=%%~V"
if not defined VER set "VER=sem-versao"
set "DEST=%RAIZ%\versoes\v%VER%"
if exist "%DEST%" (
  echo A pasta %DEST% ja existe. Nada foi alterado.
  pause
  exit /b 1
)
echo Criando copia em %DEST% ...
robocopy "%PROJETO%" "%DEST%\projeto" /E /XD .godot android /NFL /NDL /NJH /NJS >nul
robocopy "%RAIZ%\docs" "%DEST%\docs" /E /NFL /NDL /NJH /NJS >nul
robocopy "%RAIZ%\ferramentas" "%DEST%\ferramentas" /E /NFL /NDL /NJH /NJS >nul
robocopy "%RAIZ%\servidor" "%DEST%\servidor" /E /NFL /NDL /NJH /NJS >nul
if exist "%APK%" copy "%APK%" "%DEST%\" >nul
echo === Versao v%VER% salva em %DEST% ===
pause
