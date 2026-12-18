@echo off
rem ==========================================================
rem  _caminhos.bat - define os caminhos usados pelos outros .bat
rem  (nao precisa abrir este arquivo; os outros chamam ele)
rem ==========================================================

rem Pasta raiz = pasta acima de "ferramentas" (ex.: C:\JogoTiro)
for %%I in ("%~dp0..") do set "RAIZ=%%~fI"

set "PROJETO=%RAIZ%\projeto"
set "AMBIENTE=%RAIZ%\ambiente"
set "BUILD=%RAIZ%\build"

set "GODOT_VERSAO=4.8"
set "GODOT_DIR=%AMBIENTE%\godot"
set "GODOT_EXE=%GODOT_DIR%\Godot_v4.8-stable_win64.exe"
set "GODOT_CONSOLE=%GODOT_DIR%\Godot_v4.8-stable_win64_console.exe"

set "JAVA_HOME=%AMBIENTE%\jdk17"
set "ANDROID_HOME=%AMBIENTE%\android-sdk"
set "ANDROID_SDK_ROOT=%ANDROID_HOME%"
set "ADB=%ANDROID_HOME%\platform-tools\adb.exe"

rem Keystore de DEBUG (so para testes; a de RELEASE da Play Store sera outra, na Fase 9)
set "GODOT_ANDROID_KEYSTORE_DEBUG_PATH=%AMBIENTE%\debug.keystore"
set "GODOT_ANDROID_KEYSTORE_DEBUG_USER=androiddebugkey"
set "GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD=android"

set "APK=%BUILD%\OperacaoSertao_debug.apk"
set "PACOTE=com.seekengenharia.operacaosertao"

set "PATH=%JAVA_HOME%\bin;%ANDROID_HOME%\platform-tools;%PATH%"
