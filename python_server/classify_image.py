"""
Servidor Python para clasificación de imágenes usando YOLO
Similar a deteccion_video.py pero para clasificación
"""
from ultralytics import YOLO
import cv2
import numpy as np
import sys
import json
import os

# Cargar el modelo YOLO
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
MODEL_PATH = os.path.join(BASE_DIR, "best.pt")

# Verificar si el modelo existe
if not os.path.exists(MODEL_PATH):
    MODEL_PATH = os.path.join(BASE_DIR, "..", "lib", "best.pt")
    if not os.path.exists(MODEL_PATH):
        MODEL_PATH = os.path.join(BASE_DIR, "..", "Google Colab", "best.pt")

if not os.path.exists(MODEL_PATH):
    print(json.dumps({"error": f"Modelo no encontrado. Buscado en: {MODEL_PATH}"}), file=sys.stderr)
    sys.exit(1)

model = YOLO(MODEL_PATH)

def classify_image(image_path):
    """
    Clasifica una imagen usando el modelo YOLO
    
    Args:
        image_path: Ruta a la imagen a clasificar
        
    Returns:
        dict: Resultado de la clasificación con clase, confianza y probabilidades
    """
    try:
        # Leer la imagen
        image = cv2.imread(image_path)
        if image is None:
            return {
                "error": f"No se pudo leer la imagen: {image_path}"
            }
        
        # Realizar la inferencia
        results = model(image)
        
        # Para clasificación, YOLO devuelve probs
        if len(results) > 0 and hasattr(results[0], 'probs'):
            probs = results[0].probs.data.cpu().numpy()
            class_index = int(results[0].probs.top1)
            confidence = float(probs[class_index])
            
            # Obtener nombres de las clases
            class_names = results[0].names if hasattr(results[0], 'names') else [
                'amarillento', 'impecable', 'malogrado', 'ojos'
            ]
            
            # Convertir probabilidades a lista
            probabilities = [float(p) for p in probs]
            
            return {
                "classIndex": class_index,
                "class": class_names[class_index] if class_index < len(class_names) else str(class_index),
                "confidence": confidence,
                "probabilities": probabilities,
                "classNames": class_names if isinstance(class_names, list) else list(class_names.values())
            }
        else:
            return {
                "error": "No se obtuvieron resultados de la clasificación"
            }
    except Exception as e:
        return {
            "error": f"Error al clasificar: {str(e)}"
        }

if __name__ == "__main__":
    # Modo de línea de comandos para pruebas
    if len(sys.argv) > 1:
        image_path = sys.argv[1]
        result = classify_image(image_path)
        print(json.dumps(result))
    else:
        # Modo servidor HTTP (se implementará después)
        print(json.dumps({"error": "Especifica la ruta de la imagen como argumento"}))

