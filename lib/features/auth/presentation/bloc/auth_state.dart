import 'package:equatable/equatable.dart';
import '../../domain/entities/operator_entity.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

// 1. Estado inicial (milisegundos antes de saber qué pasa)
class AuthInitial extends AuthState {}

// 2. Muestra la ruedita de carga (CircularProgressIndicator)
class AuthLoading extends AuthState {}

// 3. ¡Entró! Tenemos los datos del operador listos para inyectar en el Excel después
class Authenticated extends AuthState {
  final OperatorEntity operator;

  const Authenticated(this.operator);

  @override
  List<Object?> get props => [operator];
}

// 4. No hay sesión (Debe mostrar la pantalla de Login con los campos vacíos)
class Unauthenticated extends AuthState {}

// 5. Contraseña mal, sin internet, etc. (Muestra un mensaje rojo)
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
