import '../entities/harvest_entity.dart';

abstract class HarvestRepository {
  // 1. Modificamos la firma para obligar a la capa de Datos a recibir el interruptor
  Future<List<HarvestEntity>> getHarvestReports({bool forceRefresh = false});

  // 2. Guarda la lista ya procesada, ahora con un puerto para telemetría de carga
  Future<void> saveMultipleHarvestsToCloud(
    List<HarvestEntity> harvests, {
    void Function(double progress)? onProgress,
  });
}
