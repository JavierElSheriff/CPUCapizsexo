@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0actualizar_y_probar.ps1" %*
if errorlevel 1 (
    echo Revisa el error anterior.
    pause
    exit /b 1
)
