# Instalación de Chaquopy para ejecutar Python en Android

## Problema actual
Chaquopy requiere configuración adicional para funcionar con Flutter. El error indica que no encuentra el plugin de Android Gradle.

## Solución temporal: Usar servidor Python local

Mientras se resuelve la configuración de Chaquopy, puedes usar el servidor Python local:

1. **Iniciar servidor Python:**
```bash
cd python_server
pip install -r requirements.txt
python server.py
```

2. **En Flutter**, el servicio ya está configurado para conectarse a `http://10.0.2.2:5000` (Android Emulator)

## Solución permanente: Configurar Chaquopy correctamente

Si quieres que Python se ejecute directamente en el dispositivo (sin servidor), necesitas:

1. **Verificar versión de Gradle** - Chaquopy puede requerir una versión específica
2. **Agregar dependencias explícitas** en build.gradle
3. **Configurar el classpath correctamente**

### Alternativa: Usar versión compatible de Chaquopy

Puede que necesites una versión diferente de Chaquopy o una configuración específica para Flutter.

