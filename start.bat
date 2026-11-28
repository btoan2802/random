@echo off
title Wheel of Names Server
cd /d "%~dp0"

echo ========================================================
echo          KHOI CHAY WHEEL OF NAMES
echo ========================================================
echo.

:: 1. Kiem tra xem may da co Python that su (khong phai file ao cua Windows Store)
python -c "import http.server" >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo [OK] Da tim thay Python!
    echo Dang khoi chay server tai http://localhost:8000/ ...
    start http://localhost:8000/
    python -m http.server 8000
    goto :eof
)

:: 2. Neu chua co Python, su dung PowerShell co san tren moi may Windows
echo [Chu y] May ban chua cai Python (hoac Python chua them vao PATH).
echo Dang tu dong khoi chay bang PowerShell co san tren Windows...
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0server.ps1" -Port 8000

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ========================================================
    echo Co loi khi khoi chay PowerShell.
    echo Ban co muon tu dong cai Python bang Windows Winget khong?
    echo ========================================================
    set /p choice="Nhap Y de cai Python (hoac N de thoat): "
    if /i "%choice%"=="Y" (
        echo Dang tai va cai dat Python 3.12...
        winget install Python.Python.3.12 --accept-package-agreements --accept-source-agreements
        echo.
        echo Da cai xong! Vui long dong cua so nay va mo lai start.bat.
    )
    pause
)
