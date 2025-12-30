import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/yolo.service.dart';

class ClassificationScreen extends StatefulWidget {
  const ClassificationScreen({super.key});

  @override
  State<ClassificationScreen> createState() => _ClassificationScreenState();
}

class _ClassificationScreenState extends State<ClassificationScreen> {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  bool _isDetecting = false;
  Map<String, dynamic>? _lastResult;
  final YOLOService _yoloService = YOLOService();
  Timer? _detectionTimer;
  int _frameCount = 0;
  double _fps = 0.0;
  DateTime? _startTime;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      // Limpiar cámara anterior si existe
      if (_cameraController != null) {
        await _stopCamera();
      }

      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _cameraController = CameraController(
          _cameras![0],
          ResolutionPreset.medium,
          enableAudio: false,
          imageFormatGroup: ImageFormatGroup.jpeg,
        );

        await _cameraController!.initialize();
        
        if (mounted && _cameraController != null && _cameraController!.value.isInitialized) {
          setState(() {
            _isInitialized = true;
          });
          _startDetection();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No se encontraron cámaras disponibles'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al inicializar cámara: $e'),
            action: SnackBarAction(
              label: 'Reintentar',
              onPressed: () {
                _initializeCamera();
              },
            ),
          ),
        );
      }
    }
  }

  void _startDetection() {
    _startTime = DateTime.now();
    _frameCount = 0;
    _detectionTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cameraController != null && 
          _cameraController!.value.isInitialized &&
          !_isDetecting) {
        _captureAndClassify();
      }
    });
  }

  Future<void> _captureAndClassify() async {
    if (_isDetecting || 
        _cameraController == null || 
        !_cameraController!.value.isInitialized) {
      return;
    }

    if (!mounted) return;

    setState(() => _isDetecting = true);
    _frameCount++;

    try {
      final image = await _cameraController!.takePicture();
      final file = File(image.path);

      if (!await file.exists()) {
        if (mounted) {
          setState(() => _isDetecting = false);
        }
        return;
      }

      final result = await _yoloService.classifyImage(file.path);

      if (mounted) {
        setState(() {
          _lastResult = result;
          if (_startTime != null) {
            final elapsed = DateTime.now().difference(_startTime!);
            if (elapsed.inSeconds > 0) {
              _fps = _frameCount / elapsed.inSeconds;
            }
          }
        });
      }

      try {
        await file.delete();
      } catch (_) {
        // Ignorar errores al eliminar archivo temporal
      }
    } catch (e) {
      if (mounted) {
        print('[ERROR] Error en detección: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: ${e.toString().replaceAll('Exception: ', '')}',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red.shade700,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Cerrar',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isDetecting = false);
      }
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);

      if (image != null && mounted) {
        setState(() => _isDetecting = true);

        final result = await _yoloService.classifyImage(image.path);

        if (mounted) {
          setState(() {
            _lastResult = result;
            _isDetecting = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDetecting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: ${e.toString().replaceAll('Exception: ', '')}',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red.shade700,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Cerrar',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _detectionTimer?.cancel();
    _stopCamera();
    super.dispose();
  }

  Future<void> _stopCamera() async {
    try {
      if (_cameraController != null) {
        if (_cameraController!.value.isInitialized) {
          await _cameraController!.dispose();
        }
        _cameraController = null;
      }
    } catch (e) {
      print('Error al detener cámara: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) async {
        if (didPop) {
          _detectionTimer?.cancel();
          _detectionTimer = null;
          await _stopCamera();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Detección en Tiempo Real'),
          centerTitle: true,
        ),
        body: _isInitialized && 
                _cameraController != null && 
                _cameraController!.value.isInitialized
            ? Stack(
                children: [
                  Positioned.fill(
                    child: CameraPreview(_cameraController!),
                  ),
                if (_lastResult != null)
                  Positioned(
                    top: 20,
                    left: 20,
                    right: 20,
                    child: _ResultCard(result: _lastResult!),
                  ),
                Positioned(
                  bottom: 20,
                  left: 20,
                  right: 20,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_fps > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'FPS: ${_fps.toStringAsFixed(1)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          FloatingActionButton(
                            onPressed: _pickImageFromGallery,
                            heroTag: 'gallery',
                            backgroundColor: colorScheme.primaryContainer,
                            child: Icon(
                              Icons.photo_library,
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                          FloatingActionButton(
                            onPressed: _isDetecting ? null : _captureAndClassify,
                            heroTag: 'capture',
                            backgroundColor: colorScheme.primary,
                            child: _isDetecting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Icon(
                                    Icons.camera_alt,
                                    color: colorScheme.onPrimary,
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                ],
              )
            : Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(
                      'Inicializando cámara...',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final Map<String, dynamic> result;

  Color _getColorForClass(String className) {
    switch (className.toLowerCase()) {
      case 'impecable':
        return Colors.green;
      case 'malogrado':
        return Colors.red;
      case 'ojos':
        return Colors.orange;
      case 'amarillento':
        return Colors.yellow.shade700;
      default:
        return Colors.grey;
    }
  }

  String _getLabelForClass(String className) {
    switch (className.toLowerCase()) {
      case 'impecable':
        return 'Impecable';
      case 'malogrado':
        return 'Malogrado';
      case 'ojos':
        return 'Con Ojos';
      case 'amarillento':
        return 'Amarillento';
      default:
        return className;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final className = result['class'] as String;
    final confidence = result['confidence'] as double;
    final probabilities = result['probabilities'] as Map<String, double>;
    final color = _getColorForClass(className);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.check_circle, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getLabelForClass(className),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${(confidence * 100).toStringAsFixed(1)}% confianza',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...probabilities.entries.map((entry) {
            final isSelected = entry.key == className;
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 100,
                    child: Text(
                      _getLabelForClass(entry.key),
                      style: TextStyle(
                        color: isSelected ? color : Colors.white70,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: entry.value,
                      backgroundColor: Colors.white24,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isSelected ? color : Colors.white54,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 50,
                    child: Text(
                      '${(entry.value * 100).toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: isSelected ? color : Colors.white70,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
