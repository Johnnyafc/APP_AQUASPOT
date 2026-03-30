import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

// 1. Cuando la app arranca, verificamos si ya había iniciado sesión antes
class CheckAuthStatus extends AuthEvent {}

// 2. Cuando el operador le da tap al botón de "Ingresar"
class SignInRequested extends AuthEvent {
  final String email;
  final String password;

  const SignInRequested(this.email, this.password);

  @override
  List<Object> get props => [email, password];
}

// 3. Cuando el operador le da a "Cerrar Sesión"
class SignOutRequested extends AuthEvent {}
