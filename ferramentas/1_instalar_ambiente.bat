@echo off
rem ==========================================================
rem  1_instalar_ambiente.bat  (DOIS CLIQUES)
rem  Baixa e configura: Godot 4.8, export templates, JDK 17,
rem  Android SDK (platform-tools, build-tools 36.1.0, android-36)
rem  e a keystore de debug. Tudo fica em <raiz>\ambiente\
rem  Pode rodar de novo sem medo: o que ja existe e pulado.
rem ==========================================================
call "%~dp0_caminhos.bat"
echo.
echo Instalando ambiente em: %AMBIENTE%
echo Download total aproximado: 2 GB. Pode demorar (depende da internet).
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0instalar_ambiente.ps1" -Raiz "%RAIZ%"
if errorlevel 1 (
  echo.
  echo *** A INSTALACAO FALHOU. Copie o texto acima e mande para o Claude. ***
) else (
  echo.
  echo === Ambiente pronto! Proximo passo: 3_exportar_e_instalar.bat ===
)
echo.
pause
