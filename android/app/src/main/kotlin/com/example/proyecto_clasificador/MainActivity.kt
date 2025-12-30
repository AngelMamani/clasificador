package com.example.proyecto_clasificador

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
// Importaciones de Chaquopy comentadas temporalmente
// import com.chaquo.python.Python
// import com.chaquo.python.android.AndroidPlatform

class MainActivity : FlutterActivity() {
    private val CHANNEL = "yolo_classifier"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Inicializar Python si no está inicializado (comentado hasta que Chaquopy esté configurado)
        // if (!Python.isStarted()) {
        //     Python.start(AndroidPlatform(this))
        // }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "classify" -> {
                    val imagePath = call.argument<String>("imagePath")
                    
                    if (imagePath != null) {
                        // Temporalmente deshabilitado hasta que Chaquopy esté configurado
                        // Por ahora retornar error para que use el servidor Python
                        result.error(
                            "PYTHON_NOT_AVAILABLE", 
                            "Python embebido no disponible. Usa el servidor Python local.",
                            null
                        )
                        
                        // Código para cuando Chaquopy esté funcionando:
                        // try {
                        //     val python = Python.getInstance()
                        //     val classifyModule = python.getModule("classify")
                        //     val pyResult = classifyModule.callAttr("classify_image", imagePath)
                        //     val resultMap = mutableMapOf<String, Any>()
                        //     val pyDict = pyResult.asMap()
                        //     for ((key, value) in pyDict) {
                        //         when (value) {
                        //             is Number -> resultMap[key.toString()] = value
                        //             is String -> resultMap[key.toString()] = value
                        //             is List<*> -> {
                        //                 val list = value.map { 
                        //                     when (it) {
                        //                         is Number -> it.toDouble()
                        //                         else -> it.toString()
                        //                     }
                        //                 }
                        //                 resultMap[key.toString()] = list
                        //             }
                        //             else -> resultMap[key.toString()] = value.toString()
                        //         }
                        //     }
                        //     result.success(resultMap)
                        // } catch (e: Exception) {
                        //     result.error("CLASSIFICATION_ERROR", e.message, null)
                        // }
                    } else {
                        result.error("INVALID_ARGUMENT", "Image path is null", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
}
