@echo off
rem ==========================================================
rem  2_abrir_godot.bat  (DOIS CLIQUES)
rem  Abre o editor da Godot ja com o projeto e com Java/Android
rem  configurados. Use SEMPRE este .bat para abrir a Godot.
rem ==========================================================
call "%~dp0_caminhos.bat"
if not exist "%GODOT_EXE%" (
  echo Godot nao encontrada. Rode primeiro 1_instalar_ambiente.bat
  pause
  exit /b 1
)
start "" "%GODOT_EXE%" --editor --path "%PROJETO%"
