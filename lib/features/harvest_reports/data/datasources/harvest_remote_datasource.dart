import '../models/harvest_model.dart';

abstract class HarvestRemoteDataSource {
  /// Inyecta un lote de cosechas en la nube de forma atómica.
  Future<void> saveHarvestBatch(
    List<HarvestModel> harvests, {
    void Function(double)? onProgress,
  });

  // Agregamos el parámetro a la interfaz
  Future<List<HarvestModel>> getAllHarvests({bool forceRefresh = false});
}
