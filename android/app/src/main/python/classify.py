"""
Script Python para clasificación usando YOLO
Se ejecuta directamente en Android usando Chaquopy
Similar a deteccion_video.py pero para clasificación
"""
from ultralytics import YOLO
import os
import json

# Ruta del modelo - se copiará desde assets
_model_path = None
_model = None

def get_model_path():
    """Obtiene la ruta del modelo best.pt desde assets"""
    global _model_path
    
    if _model_path is not None and os.path.exists(_model_path):
        return _model_path
    
    # Chaquopy permite acceder a assets
    from android import mActivity
    from jnius import autoclass
    
    context = mActivity.getApplicationContext()
    files_dir = context.getFilesDir().getAbsolutePath()
    model_path = os.path.join(files_dir, "best.pt")
    
    # Si el modelo no existe, copiarlo desde assets
    if not os.path.exists(model_path):
        try:
            AssetManager = autoclass('android.content.res.AssetManager')
            asset_manager = context.getAssets()
            input_stream = asset_manager.open("lib/best.pt")
            
            # Leer y escribir
            data = input_stream.read()
            with open(model_path, 'wb') as f:
                f.write(data)
            input_stream.close()
        except Exception as e:
            raise Exception(f"Error al copiar modelo desde assets: {str(e)}")
    
    if not os.path.exists(model_path):
        raise Exception("Modelo best.pt no encontrado después de copiar desde assets")
    
    _model_path = model_path
    return _model_path

def load_model():
    """Carga el modelo YOLO - similar a deteccion_video.py"""
    global _model
    if _model is None:
        model_path = get_model_path()
        _model = YOLO(model_path)
    return _model

def classify_image(image_path):
    """
    Clasifica una imagen usando el modelo YOLO
    
    Args:
        image_path: Ruta a la imagen a clasificar
        
    Returns:
        dict: Resultado de la clasificación
    """
    try:
        model = load_model()
        
        # Realizar la inferencia
        results = model(image_path)
        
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
                "classNames": list(class_names.values()) if isinstance(class_names, dict) else class_names
            }
        else:
            return {
                "error": "No se obtuvieron resultados de la clasificación"
            }
    except Exception as e:
        return {
            "error": f"Error al clasificar: {str(e)}"
        }

