import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/operator_entity.dart';

class OperatorModel extends OperatorEntity {
  const OperatorModel({required super.id, required super.email});

  // Fábrica que transforma el objeto User de Firebase en nuestro Operador
  factory OperatorModel.fromFirebaseUser(User firebaseUser) {
    return OperatorModel(
      id: firebaseUser.uid,
      email: firebaseUser.email ?? 'sin_correo@aquaspot.com',
    );
  }
}
