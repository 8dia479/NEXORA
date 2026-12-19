@echo off
setlocal EnableExtensions
title NEXORA - Windows Release Builder

for %%I in ("%~dp0.") do set "SOURCE_DIR=%%~fI"
cd /d "%SOURCE_DIR%"
echo.
echo ========================================
echo       NEXORA Windows Release Build
echo ========================================
echo.

where cmake >nul 2>nul
if errorlevel 1 (
    echo [ERROR] CMake was not found. Install CMake 3.20 or newer and add it to PATH.
    goto :fail
)

set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" (
    echo [ERROR] Visual Studio Installer / vswhere.exe was not found.
    echo Install Visual Studio with the "Desktop development with C++" workload.
    goto :fail
)

for /f "usebackq tokens=*" %%i in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VS_PATH=%%i"

if not defined VS_PATH (
    echo [ERROR] No Visual Studio C++ toolchain was found.
    echo Install the MSVC x64/x86 build tools workload.
    goto :fail
)

if not exist "%VS_PATH%\Common7\Tools\VsDevCmd.bat" (
    echo [ERROR] VsDevCmd.bat was not found in:
    echo %VS_PATH%
    goto :fail
)

echo [1/3] Initializing Visual Studio C++ environment...
call "%VS_PATH%\Common7\Tools\VsDevCmd.bat" -arch=x64 -host_arch=x64
if errorlevel 1 (
    echo [ERROR] Failed to initialize the MSVC environment.
    goto :fail
)

where ninja >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Ninja was not found in PATH.
    echo Install Ninja or add its folder to PATH, then run this script again.
    goto :fail
)

echo.
echo [2/3] Configuring NEXORA (Ninja / MSVC / Release)...
cmake -S "%SOURCE_DIR%" -B "%SOURCE_DIR%\build\windows-ninja-release" -G Ninja -DCMAKE_BUILD_TYPE=Release
if errorlevel 1 (
    echo.
    echo [ERROR] CMake configuration failed.
    echo If this build folder was configured with another generator,
    echo remove build\windows-ninja-release and run this script again.
    goto :fail
)

echo.
echo [3/3] Compiling NEXORA...
cmake --build "%SOURCE_DIR%\build\windows-ninja-release" --parallel 6
if errorlevel 1 (
    echo.
    echo [ERROR] Build failed. Review the compiler error messages above.
    goto :fail
)

echo.
echo ========================================
echo             BUILD SUCCESS
echo ========================================
echo.
echo Output files:
echo   %SOURCE_DIR%\build\windows-ninja-release\NEXORA.exe
echo   %SOURCE_DIR%\build\windows-ninja-release\NEXORA_Subprocess.exe
echo.
if exist "%SOURCE_DIR%\build\windows-ninja-release\NEXORA.exe" (
    echo Starting NEXORA...
    start "" "%SOURCE_DIR%\build\windows-ninja-release\NEXORA.exe"
)
echo.
pause
exit /b 0

:fail
echo.
echo Build did not complete.
echo.
pause
exit /b 1
