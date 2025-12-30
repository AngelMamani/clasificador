# Servidor Python para Clasificación

Este servidor permite usar el modelo `best.pt` directamente desde Python, similar a `deteccion_video.py`.

## Instalación

1. Instala las dependencias:
```bash
pip install -r requirements.txt
```

2. Asegúrate de que `best.pt` esté en una de estas ubicaciones:
   - `python_server/best.pt`
   - `lib/best.pt`
   - `Google Colab/best.pt`

## Uso

### Modo servidor HTTP (recomendado para Flutter)

```bash
python server.py
```

El servidor se ejecutará en `http://localhost:5000`

### Modo línea de comandos (para pruebas)

```bash
python classify_image.py ruta/a/imagen.jpg
```

## Endpoints

- `POST /classify` - Clasifica una imagen
  - Body: `{"imagePath": "/ruta/a/imagen.jpg"}` o `{"imageBase64": "..."}`
  - Response: `{"classIndex": 0, "class": "impecable", "confidence": 0.95, "probabilities": [...]}`

- `GET /health` - Verifica que el servidor esté funcionando

## Conectar desde Flutter

En Flutter, el servicio se conectará a:
- Android Emulator: `http://10.0.2.2:5000`
- Dispositivo físico (misma red): `http://[IP_DEL_PC]:5000`
- Localhost: `http://localhost:5000`

