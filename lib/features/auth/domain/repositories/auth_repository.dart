import '../entities/operator_entity.dart';

abstract class AuthRepository {
  // Función para iniciar sesión
  Future<OperatorEntity> signInWithEmailAndPassword(
    String email,
    String password,
  );

  // Función para cerrar sesión
  Future<void> signOut();

  // Función para saber si alguien ya dejó la sesión abierta (para no pedir login cada vez)
  Future<OperatorEntity?> getCurrentOperator();
}
