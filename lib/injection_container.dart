import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ===========================================================================
// IMPORTS DE AUTENTICACIÓN
// ===========================================================================
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

// ===========================================================================
// IMPORTS DE COSECHAS (AQUASPOT CORE)
// ===========================================================================
import 'features/harvest_reports/data/datasources/harvest_local_datasource.dart';
import 'features/harvest_reports/data/datasources/harvest_remote_datasource.dart';
import 'features/harvest_reports/data/repositories/harvest_repository_impl.dart';
import 'features/harvest_reports/domain/repositories/harvest_repository.dart';
import 'features/harvest_reports/domain/usecases/export_pdf_usecase.dart';
import 'features/harvest_reports/domain/usecases/get_harvests_usecase.dart';
import 'features/harvest_reports/domain/usecases/import_csv_usecase.dart';
import 'features/harvest_reports/domain/usecases/export_csv_usecase.dart'; // <-- NUEVO MOTOR EXCEL
import 'features/harvest_reports/presentation/bloc/harvest_bloc.dart';

// sl = Service Locator (Nuestro riel DIN)
final sl = GetIt.instance;

Future<void> init() async {
  // ===========================================================================
  // 1. MÓDULO DE AUTENTICACIÓN (El Lector RFID)
  // ===========================================================================

  sl.registerFactory(() => AuthBloc(authRepository: sl()));

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(firebaseAuth: sl()),
  );

  // ===========================================================================
  // 2. MÓDULO DE COSECHAS (El Motor de Procesamiento Masivo)
  // ===========================================================================

  // -- BLOC --
  sl.registerFactory(
    () => HarvestBloc(
      importCsv: sl(),
      getHarvests: sl(),
      exportPdf: sl(),
      exportCsvUseCase: sl(), // <-- CABLE CONECTADO
    ),
  );

  // -- CASOS DE USO (Contactores Lógicos) --
  sl.registerLazySingleton(() => ImportCsvUseCase(sl()));
  sl.registerLazySingleton(() => GetHarvestsUseCase(sl()));
  sl.registerLazySingleton(() => ExportPdfUseCase());
  sl.registerLazySingleton(() => ExportCsvUseCase()); // <-- MOTOR ENERGIZADO

  // -- REPOSITORIO (El Supervisor) --
  sl.registerLazySingleton<HarvestRepository>(
    () => HarvestRepositoryImpl(localDataSource: sl(), remoteDataSource: sl()),
  );

  // -- DATA SOURCES (Las Bombas de Datos) --
  sl.registerLazySingleton<HarvestLocalDataSource>(
    () => HarvestLocalDataSourceImpl(),
  );

  sl.registerLazySingleton<HarvestRemoteDataSource>(
    () => HarvestRemoteDataSourceImpl(firestore: sl()),
  );

  // ===========================================================================
  // 3. EXTERNAL (Librerías de terceros e Infraestructura de Google)
  // ===========================================================================

  // Firebase Auth
  sl.registerLazySingleton(() => FirebaseAuth.instance);

  // Firestore (Nuestra base de datos NoSQL para las cosechas)
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
}
