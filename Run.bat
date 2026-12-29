@echo off
chcp 65001 >nul
cd /d "%~dp0"
title Smart-OEPNV Planer - Schnellstart
echo(
echo === Smart-OEPNV Planer starten ===

where dotnet >nul 2>&1
if errorlevel 1 (
    echo FEHLER: dotnet SDK nicht gefunden. Bitte .NET 8 SDK installieren.
    pause
    exit /b 1
)

set "EXE=src\SmartOepnv.Planer\bin\Debug\net8.0-windows10.0.17763\Smart-OEPNV-Planer.exe"
set "CSPROJ=src\SmartOepnv.Planer\SmartOepnv.Planer.csproj"
set "APPSHARED=%~dp0..\SmartOepnv.Shared\src\SmartOepnv.AppShared"

echo Beende ggf. laufenden Planer und Build-Server...
taskkill /IM "Smart-OEPNV-Planer.exe" /F >nul 2>&1
rem MSBuild/VBCSCompiler halten sonst SmartOepnv.AppShared.dll fest (CS2012).
dotnet build-server shutdown >nul 2>&1

rem Wait until process is gone - otherwise DLLs stay locked and MSBuild retries ~10s each.
set /a _wait=0
:wait_kill
tasklist /FI "IMAGENAME eq Smart-OEPNV-Planer.exe" 2>nul | find /I "Smart-OEPNV-Planer.exe" >nul
if errorlevel 1 goto kill_done
set /a _wait+=1
if %_wait% GEQ 20 goto kill_done
ping -n 2 127.0.0.1 >nul
goto wait_kill
:kill_done
if %_wait% GTR 0 ping -n 2 127.0.0.1 >nul

rem Remove orphan WPF temp projects that slow/break the build
if exist "%APPSHARED%\*_wpftmp.csproj" del /q "%APPSHARED%\*_wpftmp.csproj" 2>nul

echo Baue Debug-Version (inkrementell)...
dotnet build "%CSPROJ%" -c Debug -v q --nologo
if errorlevel 1 (
    echo Build fehlgeschlagen.
    pause
    exit /b 1
)

if not exist "%~dp0%EXE%" (
    echo EXE nicht gefunden: %EXE%
    pause
    exit /b 1
)

echo Starte: %EXE%
start "" "%~dp0%EXE%"
echo Planer wurde gestartet.
exit /b 0
