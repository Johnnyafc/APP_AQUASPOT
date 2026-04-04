// lib/features/harvest_reports/data/datasources/harvest_local_datasource.dart

abstract class HarvestLocalDataSource {
  // TODO: Implementar métodos para caché local (Hive/SQLite) en el futuro.
  // Ejemplo: Future<void> cacheHarvests(List<HarvestModel> harvests);
  // Ejemplo: Future<List<HarvestModel>> getCachedHarvests();
}

class HarvestLocalDataSourceImpl implements HarvestLocalDataSource {
  // La bomba trituradora fue desmantelada de esta capa.
  // El parseo del archivo Frankenstein de la máquina AQ-08
  // ahora se ejecuta en un Isolate dentro del Caso de Uso.
}
