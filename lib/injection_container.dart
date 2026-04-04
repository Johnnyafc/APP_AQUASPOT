import 'dart:ui';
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
import 'features/harvest_reports/data/datasources/harvest_remote_datasource_impl.dart';
import 'features/harvest_reports/data/repositories/harvest_repository_impl.dart';
import 'features/harvest_reports/domain/repositories/harvest_repository.dart';
// ELIMINADO: Import de ExportPdfUseCase (Principio YAGNI aplicado)
import 'features/harvest_reports/domain/usecases/get_harvests_usecase.dart';
import 'features/harvest_reports/domain/usecases/import_csv_usecase.dart';
import 'features/harvest_reports/domain/usecases/export_csv_usecase.dart';
import 'features/harvest_reports/presentation/bloc/harvest_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ===========================================================================
  // 1. MÓDULO DE AUTENTICACIÓN
  // ===========================================================================
  sl.registerFactory(() => AuthBloc(authRepository: sl()));

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(firebaseAuth: sl()),
  );

  // ===========================================================================
  // 2. MÓDULO DE COSECHAS (El Motor AQ-08)
  // ===========================================================================

  // -- BLOC (Cerebro de Control) --
  sl.registerFactory(
    () => HarvestBloc(
      importCsv: sl(),
      getHarvests: sl(),
      exportCsvUseCase:
          sl(), // PDF ELIMINADO AQUÍ: El constructor ahora solo recibe 3 cables
    ),
  );

  // -- CASOS DE USO (Contactores de Lógica) --
  sl.registerLazySingleton(() => ImportCsvUseCase(sl()));
  sl.registerLazySingleton(() => GetHarvestsUseCase(sl()));
  // ELIMINADO: Singleton de ExportPdfUseCase
  sl.registerLazySingleton(() => ExportCsvUseCase());

  // -- REPOSITORIO (Supervisor de Planta) --
  sl.registerLazySingleton<HarvestRepository>(
    () => HarvestRepositoryImpl(localDataSource: sl(), remoteDataSource: sl()),
  );

  // -- DATA SOURCES (Bombas de Succión) --
  sl.registerLazySingleton<HarvestLocalDataSource>(
    () => HarvestLocalDataSourceImpl(),
  );

  sl.registerLazySingleton<HarvestRemoteDataSource>(
    () => HarvestRemoteDataSourceImpl(firestore: sl()),
  );

  // ===========================================================================
  // 3. EXTERNAL (Suministro Eléctrico / Firebase)
  // ===========================================================================
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
}
