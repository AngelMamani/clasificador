import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user.model.dart';
import '../repositories/auth.repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;

  AppUser? _user;
  bool _isLoading = false;
  String? _errorMessage;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void init() {
    _repository.authStateChanges().listen((event) {
      if (event != null && event.email != 'amamanim@unamad.edu.pe') {
        signOut();
        _user = null;
      } else {
        _user = event;
      }
      notifyListeners();
    });
  }

  Future<void> signInWithGoogle() async {
    // ignore: avoid_print
    print('[PROVIDER] signInWithGoogle iniciado');
    _setLoading(true);
    _errorMessage = null;
    notifyListeners();

    try {
      // ignore: avoid_print
      print('[PROVIDER] Llamando repository.signInWithGoogle()...');
      final result = await _repository.signInWithGoogle();
      
      if (result == null) {
        // ignore: avoid_print
        print('[PROVIDER] Usuario canceló el login');
        _errorMessage = null;
      } else {
        // ignore: avoid_print
        print('[PROVIDER] Login exitoso, usuario: ${result.email}');
      }
    } catch (error, stackTrace) {
      // ignore: avoid_print
      print('[PROVIDER] ERROR en signInWithGoogle: $error');
      // ignore: avoid_print
      print('[PROVIDER] Tipo de error: ${error.runtimeType}');
      
      String errorDetail = 'Error desconocido';
      if (error is FirebaseAuthException) {
        // ignore: avoid_print
        print('[PROVIDER] FirebaseAuthException - code: ${error.code}, message: ${error.message}');
        errorDetail = 'Código: ${error.code}. ${error.message ?? "Sin mensaje"}';
      } else {
        errorDetail = error.toString();
      }
      
      // ignore: avoid_print
      print('[PROVIDER] Stack trace: $stackTrace');
      _errorMessage = 'Error al iniciar sesión con Google.\n$errorDetail';
    } finally {
      _setLoading(false);
      notifyListeners();
      // ignore: avoid_print
      print('[PROVIDER] signInWithGoogle finalizado, isLoading=$_isLoading, errorMessage=$_errorMessage');
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
  }

  void _setLoading(bool value) {
    _isLoading = value;
  }
}


