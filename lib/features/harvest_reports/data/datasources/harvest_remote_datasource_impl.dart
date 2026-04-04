import '../../domain/entities/harvest_entity.dart';
import '../../domain/repositories/harvest_repository.dart';
import '../datasources/harvest_local_datasource.dart';
import '../datasources/harvest_remote_datasource.dart';
import '../models/harvest_model.dart';

class HarvestRepositoryImpl implements HarvestRepository {
  final HarvestLocalDataSource localDataSource;
  final HarvestRemoteDataSource remoteDataSource;

  HarvestRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<List<HarvestEntity>> getHarvestReports({
    bool forceRefresh = false,
  }) async {
    try {
      // Pasamos el interruptor al DataSource Remoto (que ahora maneja la caché)
      return await remoteDataSource.getAllHarvests(forceRefresh: forceRefresh);
    } catch (e) {
      throw Exception('Fallo al descargar el historial: $e');
    }
  }

  @override
  Future<void> saveMultipleHarvestsToCloud(
    List<HarvestEntity> harvests, {
    void Function(double progress)? onProgress,
  }) async {
    try {
      // 1. MAPEAMOS: Convertimos la lista de Entidades puras a Modelos serializables
      final List<HarvestModel> models = harvests
          .map((entity) => HarvestModel.fromEntity(entity))
          .toList();

      // 2. INYECTAMOS: Pasamos los modelos y puenteamos el callback al DataSource
      await remoteDataSource.saveHarvestBatch(models, onProgress: onProgress);
    } catch (e) {
      throw Exception('Fallo al subir el lote de cosechas: $e');
    }
  }
}
