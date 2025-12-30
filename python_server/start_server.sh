#!/bin/bash

echo "Iniciando servidor Python para clasificación..."
echo ""

# Verificar si Python está instalado
if ! command -v python3 &> /dev/null; then
    echo "ERROR: Python3 no está instalado"
    exit 1
fi

# Verificar dependencias
echo "Verificando dependencias..."
if ! python3 -c "import ultralytics" 2>/dev/null; then
    echo "Instalando dependencias..."
    pip3 install -r requirements.txt
fi

# Iniciar el servidor
echo ""
echo "Servidor iniciado en http://localhost:5000"
echo "Presiona Ctrl+C para detener el servidor"
echo ""
python3 server.py

