import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user.model.dart';

class AuthRepository {
  AuthRepository({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  static const String _allowedEmail = 'amamanim@unamad.edu.pe';

  Stream<AppUser?> authStateChanges() {
    return _firebaseAuth.authStateChanges().map(_mapUser);
  }

  AppUser? _mapUser(User? user) {
    if (user == null) {
      return null;
    }
    
    if (user.email != _allowedEmail) {
      return null;
    }
    
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
    );
  }

  Future<AppUser?> signInWithGoogle() async {
    // ignore: avoid_print
    print('[AUTH] Iniciando signInWithGoogle...');
    
    try {
      // ignore: avoid_print
      print('[AUTH] Llamando _googleSignIn.signIn()...');
      final googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        // ignore: avoid_print
        print('[AUTH] Usuario canceló el login de Google');
        return null;
      }

      // ignore: avoid_print
      print('[AUTH] Google user obtenido: ${googleUser.email}');
      
      if (googleUser.email != _allowedEmail) {
        // ignore: avoid_print
        print('[AUTH] ERROR: Correo no autorizado. Esperado: $_allowedEmail, Recibido: ${googleUser.email}');
        await _googleSignIn.signOut();
        throw Exception('Solo se permite el acceso con el correo: $_allowedEmail');
      }

      // ignore: avoid_print
      print('[AUTH] Obteniendo autenticación de Google...');
      final googleAuth = await googleUser.authentication;
      
      // ignore: avoid_print
      print('[AUTH] Google auth obtenida - accessToken: ${googleAuth.accessToken != null ? "OK" : "NULL"}, idToken: ${googleAuth.idToken != null ? "OK" : "NULL"}');

      // ignore: avoid_print
      print('[AUTH] Creando credential de Firebase...');
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // ignore: avoid_print
      print('[AUTH] Autenticando con Firebase...');
      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user == null) {
        // ignore: avoid_print
        print('[AUTH] ERROR: userCredential.user es null');
        await _firebaseAuth.signOut();
        await _googleSignIn.signOut();
        throw Exception('Usuario no autorizado');
      }

      if (user.email != _allowedEmail) {
        // ignore: avoid_print
        print('[AUTH] ERROR: Correo de Firebase no autorizado. Esperado: $_allowedEmail, Recibido: ${user.email}');
        await _firebaseAuth.signOut();
        await _googleSignIn.signOut();
        throw Exception('Solo se permite el acceso con el correo: $_allowedEmail');
      }

      // ignore: avoid_print
      print('[AUTH] SUCCESS: Auth user email=${user.email} uid=${user.uid}');

      return _mapUser(user);
    } catch (e, stackTrace) {
      // ignore: avoid_print
      print('[AUTH] EXCEPTION en signInWithGoogle: $e');
      // ignore: avoid_print
      print('[AUTH] Tipo de error: ${e.runtimeType}');
      if (e is FirebaseAuthException) {
        // ignore: avoid_print
        print('[AUTH] FirebaseAuthException - code: ${e.code}, message: ${e.message}');
      }
      // ignore: avoid_print
      print('[AUTH] Stack trace: $stackTrace');
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await _googleSignIn.signOut();
  }
}


