@echo off
echo Iniciando servidor Python para clasificacion...
echo.

REM Verificar si Python esta instalado
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python no esta instalado o no esta en el PATH
    pause
    exit /b 1
)

REM Verificar si las dependencias estan instaladas
echo Verificando dependencias...
pip show ultralytics >nul 2>&1
if errorlevel 1 (
    echo Instalando dependencias...
    pip install -r requirements.txt
)

REM Iniciar el servidor
echo.
echo Servidor iniciado en http://localhost:5000
echo Presiona Ctrl+C para detener el servidor
echo.
python server.py

pause

