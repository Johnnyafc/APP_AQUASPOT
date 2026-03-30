import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  // Inyectamos el Repositorio por el constructor
  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    // Asignamos qué función se ejecuta cuando llega un evento específico
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<SignInRequested>(_onSignInRequested);
    on<SignOutRequested>(_onSignOutRequested);
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatus event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading()); // Avisamos que estamos pensando
    try {
      final operator = await authRepository.getCurrentOperator();
      if (operator != null) {
        emit(Authenticated(operator)); // Ya estaba logueado
      } else {
        emit(Unauthenticated()); // No hay sesión abierta
      }
    } catch (e) {
      emit(AuthError('Error al verificar sesión: $e'));
    }
  }

  Future<void> _onSignInRequested(
    SignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading()); // Mostramos ruedita de carga en el botón
    try {
      final operator = await authRepository.signInWithEmailAndPassword(
        event.email,
        event.password,
      );
      emit(Authenticated(operator)); // ¡Éxito!
    } catch (e) {
      // Limpiamos la palabra "Exception: " para que el texto rojo sea legible para el usuario
      emit(AuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onSignOutRequested(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    await authRepository.signOut();
    emit(Unauthenticated()); // Lo botamos a la pantalla de login
  }
}
