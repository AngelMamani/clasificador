"""
Servidor HTTP simple para clasificación de imágenes
Flutter puede llamar a este servidor para clasificar imágenes
"""
from flask import Flask, request, jsonify
from flask_cors import CORS
from classify_image import classify_image
import os
import tempfile
import base64

app = Flask(__name__)
CORS(app)  # Permitir llamadas desde Flutter

@app.route('/classify', methods=['POST'])
def classify():
    """
    Endpoint para clasificar una imagen
    Acepta imagen como base64 o ruta de archivo
    """
    try:
        data = request.json
        
        if 'imagePath' in data:
            # Ruta de archivo
            image_path = data['imagePath']
            if not os.path.exists(image_path):
                return jsonify({"error": f"Imagen no encontrada: {image_path}"}), 404
            
            result = classify_image(image_path)
            return jsonify(result)
        
        elif 'imageBase64' in data:
            # Imagen en base64
            image_data = base64.b64decode(data['imageBase64'])
            
            # Guardar temporalmente
            with tempfile.NamedTemporaryFile(delete=False, suffix='.jpg') as tmp_file:
                tmp_file.write(image_data)
                tmp_path = tmp_file.name
            
            try:
                result = classify_image(tmp_path)
                return jsonify(result)
            finally:
                # Eliminar archivo temporal
                if os.path.exists(tmp_path):
                    os.unlink(tmp_path)
        else:
            return jsonify({"error": "Se requiere 'imagePath' o 'imageBase64'"}), 400
            
    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route('/health', methods=['GET'])
def health():
    """Endpoint de salud del servidor"""
    return jsonify({"status": "ok", "model": "loaded"})

if __name__ == '__main__':
    # Ejecutar en localhost:5000
    # Flutter puede conectarse a http://10.0.2.2:5000 (Android emulator)
    # o http://localhost:5000 (dispositivo físico en misma red)
    app.run(host='0.0.0.0', port=5000, debug=False)

