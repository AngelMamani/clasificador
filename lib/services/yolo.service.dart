import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:http/http.dart' as http;
import 'config.service.dart';

class YOLOService {
  static const MethodChannel _channel = MethodChannel('yolo_classifier');
  
  // URL del servidor Python (se carga desde ConfigService)
  static String? _serverUrl;
  static bool _useServer = false;

  static const List<String> _classes = [
    'amarillento',
    'impecable',
    'malogrado',
    'ojos',
  ];

  Future<Map<String, dynamic>?> classifyImage(String imagePath) async {
    try {
      final imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        throw Exception('Imagen no encontrada: $imagePath');
      }

      // Intentar usar Python embebido primero (Chaquopy)
      if (!_useServer) {
        try {
          final result = await _channel.invokeMethod('classify', {
            'imagePath': imagePath,
          }).timeout(const Duration(seconds: 5));

          if (result != null) {
            final resultMap = result as Map<dynamic, dynamic>;
            
            if (resultMap.containsKey('error')) {
              throw Exception(resultMap['error']);
            }

            final classIndex = resultMap['classIndex'] as int;
            final confidence = resultMap['confidence'] as double;
            final probabilities = resultMap['probabilities'] as List<dynamic>;
            final classNames = resultMap['classNames'] as List<dynamic>? ?? _classes;

            return {
              'class': classNames[classIndex] as String,
              'confidence': confidence,
              'probabilities': Map.fromIterables(
                classNames.map((n) => n.toString()),
                probabilities.map((p) => p as double),
              ),
            };
          }
        } on PlatformException {
          // Si falla, usar servidor Python como fallback
          _useServer = true;
        } catch (_) {
          // Si falla, usar servidor Python como fallback
          _useServer = true;
        }
      }

      // Fallback: usar servidor Python
      if (_useServer) {
        return await _classifyViaServer(imagePath);
      }

      return null;
    } catch (e) {
      throw Exception('Error en clasificación: $e');
    }
  }

  /// Recarga la configuración del servidor
  static Future<void> reloadConfig() async {
    _serverUrl = await ConfigService.getServerUrl();
  }

  /// Obtiene la URL del servidor (carga desde configuración si es necesario)
  static Future<String> _getServerUrl() async {
    if (_serverUrl == null) {
      await reloadConfig();
    }
    return _serverUrl!;
  }

  /// Verifica si el servidor está disponible (método estático para uso externo)
  static Future<bool> checkServerAvailable() async {
    try {
      final serverUrl = await _getServerUrl();
      final response = await http.get(
        Uri.parse('$serverUrl/health'),
      ).timeout(const Duration(seconds: 3));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> _classifyViaServer(String imagePath) async {
    try {
      final serverUrl = await _getServerUrl();
      
      // Verificar que el servidor esté disponible primero
      final isServerAvailable = await checkServerAvailable();
      if (!isServerAvailable) {
        throw Exception(
          'Servidor Python no disponible.\n\n'
          'Por favor, ejecuta el servidor Python:\n'
          '1. cd python_server\n'
          '2. pip install -r requirements.txt\n'
          '3. python server.py\n\n'
          'El servidor debe estar en: $serverUrl\n'
          'Puedes configurar la IP en Ajustes > Configurar'
        );
      }

      // Leer la imagen y convertirla a base64
      final imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        throw Exception('Imagen no encontrada: $imagePath');
      }

      final imageBytes = await imageFile.readAsBytes();
      final imageBase64 = base64Encode(imageBytes);

      // Enviar la imagen como base64
      final response = await http.post(
        Uri.parse('$serverUrl/classify'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'imageBase64': imageBase64}),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 404) {
        throw Exception('Endpoint no encontrado. Verifica que el servidor esté corriendo correctamente.');
      }

      if (response.statusCode != 200) {
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          throw Exception(errorData['error'] ?? 'Error del servidor (${response.statusCode})');
        } catch (_) {
          throw Exception('Error del servidor: ${response.statusCode} - ${response.body}');
        }
      }

      final result = jsonDecode(response.body) as Map<String, dynamic>;
      
      if (result.containsKey('error')) {
        throw Exception(result['error']);
      }

      final classIndex = result['classIndex'] as int;
      final confidence = result['confidence'] as double;
      final probabilities = result['probabilities'] as List<dynamic>;
      final classNames = result['classNames'] as List<dynamic>? ?? _classes;

      return {
        'class': classNames[classIndex] as String,
        'confidence': confidence,
        'probabilities': Map.fromIterables(
          classNames.map((n) => n.toString()),
          probabilities.map((p) => p as double),
        ),
      };
    } on SocketException {
      final serverUrl = await _getServerUrl();
      throw Exception(
        'No se puede conectar al servidor Python.\n\n'
        'Asegúrate de que:\n'
        '1. El servidor esté ejecutándose (python server.py)\n'
        '2. La URL sea correcta: $serverUrl\n'
        '3. Configura la IP correcta en Ajustes > Configurar'
      );
    } catch (e) {
      if (e.toString().contains('Servidor Python no disponible')) {
        rethrow;
      }
      throw Exception('Error al conectar con servidor Python: $e');
    }
  }

  Future<Map<String, dynamic>?> classifyImageBytes(Uint8List imageBytes) async {
    try {
      final directory = await getTemporaryDirectory();
      final tempFile = File(path.join(directory.path, 'temp_classify.jpg'));
      await tempFile.writeAsBytes(imageBytes);

      final result = await classifyImage(tempFile.path);

      await tempFile.delete();

      return result;
    } catch (e) {
      throw Exception('Error al clasificar bytes: $e');
    }
  }

  List<String> get classes => _classes;
}

