import '../../domain/entities/operator_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  // Inyectamos el DataSource por el constructor
  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<OperatorEntity> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    // Aquí el Repositorio delega el trabajo pesado al DataSource.
    // Como el BLoC va a estar escuchando, si esto falla, el error sube directo al BLoC.
    return await remoteDataSource.signInWithEmailAndPassword(email, password);
  }

  @override
  Future<void> signOut() async {
    return await remoteDataSource.signOut();
  }

  @override
  Future<OperatorEntity?> getCurrentOperator() async {
    return await remoteDataSource.getCurrentOperator();
  }
}
