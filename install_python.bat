@echo off
title Cai dat Python tu dong
echo ========================================================
echo          DANG CAI DAT PYTHON TU DONG CHO WINDOWS
echo ========================================================
echo.
echo Dang su dung Windows Winget de tai va cai Python 3.12...
echo (Vui long doi khoang 30s - 1 phut, hoan toan tu dong)
echo.

winget install Python.Python.3.12 --accept-package-agreements --accept-source-agreements

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================================
    echo  [THANH CONG] Da cai dat Python thanh cong!
    echo  Bay gio ban co the mo file start.bat de chay game.
    echo ========================================================
) else (
    echo.
    echo [Loi] Khong the tu dong cai bang winget.
    echo Dang mo trinh duyet den trang tai Python chinh thuc...
    start https://www.python.org/downloads/
)

echo.
pause
