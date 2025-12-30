# Convertir best.pt a TFLite

Para usar el modelo best.pt en Flutter, necesitas convertirlo a formato TFLite.

## Opción 1: Usando Ultralytics (Recomendado)

En tu notebook de Colab, después de entrenar el modelo, ejecuta:

```python
from ultralytics import YOLO

# Cargar el modelo entrenado
model = YOLO('runs/classify/castañas_yolo11/weights/best.pt')

# Exportar a TFLite
model.export(format='tflite', imgsz=224)
```

Esto generará un archivo `best.tflite` que puedes usar en Flutter.

## Opción 2: Usando PyTorch Mobile

Si prefieres mantener el formato .pt, necesitarás:
1. Agregar PyTorch Mobile al proyecto Android
2. Implementar la carga del modelo en Kotlin
3. Procesar las imágenes con PyTorch Mobile

Esta opción es más compleja pero mantiene el formato original.

