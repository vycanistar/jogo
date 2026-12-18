@echo off
rem ==========================================================
rem  rodar_testes.bat  (DOIS CLIQUES)
rem  Roda os testes automaticos no PC (sem celular).
rem ==========================================================
call "%~dp0_caminhos.bat"
"%GODOT_CONSOLE%" --headless --path "%PROJETO%" --import >nul 2>&1
"%GODOT_CONSOLE%" --headless --path "%PROJETO%" -s res://testes/teste_fumaca.gd
if errorlevel 1 (echo. & echo *** TESTE FALHOU ***) else (echo. & echo === TODOS OS TESTES PASSARAM ===)
pause
