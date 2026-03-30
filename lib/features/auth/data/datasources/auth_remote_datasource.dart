import 'package:firebase_auth/firebase_auth.dart';
import '../models/operator_model.dart';

// Creamos una interfaz por si mañana cambias Firebase por otro backend (AWS, Supabase, etc.)
abstract class AuthRemoteDataSource {
  Future<OperatorModel> signInWithEmailAndPassword(
    String email,
    String password,
  );
  Future<void> signOut();
  Future<OperatorModel?> getCurrentOperator();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;

  // Inyectamos la instancia de Firebase por el constructor
  AuthRemoteDataSourceImpl({required this.firebaseAuth});

  @override
  Future<OperatorModel> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final userCredential = await firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        // Convertimos el "User" sucio de Firebase en nuestro "OperatorModel" limpio
        return OperatorModel.fromFirebaseUser(userCredential.user!);
      } else {
        throw Exception('Usuario no encontrado tras la autenticación.');
      }
    } on FirebaseAuthException catch (e) {
      // Manejo de errores específicos de Firebase
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        throw Exception(
          'Credenciales incorrectas. Revisa el correo o la contraseña.',
        );
      }
      throw Exception('Error del servidor: ${e.message}');
    } catch (e) {
      throw Exception('Error inesperado: $e');
    }
  }

  @override
  Future<void> signOut() async {
    await firebaseAuth.signOut();
  }

  @override
  Future<OperatorModel?> getCurrentOperator() async {
    final user = firebaseAuth.currentUser;
    if (user != null) {
      return OperatorModel.fromFirebaseUser(user);
    }
    return null; // Nadie tiene la sesión iniciada
  }
}
