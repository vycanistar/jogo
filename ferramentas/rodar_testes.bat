@echo off
rem ==========================================================
rem  rodar_testes.bat  (DOIS CLIQUES)
rem  Roda os testes automaticos no PC (sem celular):
rem   1) teste de fumaca (o menu abre)
rem   2) teste de jogabilidade (movimento, pulo, vault, queda, tiros, recarga)
rem ==========================================================
call "%~dp0_caminhos.bat"
"%GODOT_CONSOLE%" --headless --path "%PROJETO%" --import >nul 2>&1
set "FALHOU="
echo === Teste de fumaca ===
"%GODOT_CONSOLE%" --headless --path "%PROJETO%" -s res://testes/teste_fumaca.gd
if errorlevel 1 set "FALHOU=1"
echo.
echo === Teste de jogabilidade ===
"%GODOT_CONSOLE%" --headless --path "%PROJETO%" res://testes/teste_jogabilidade.tscn
if errorlevel 1 set "FALHOU=1"
echo.
if defined FALHOU (echo *** ALGUM TESTE FALHOU - mande o texto acima para o Claude ***) else (echo === TODOS OS TESTES PASSARAM ===)
pause
