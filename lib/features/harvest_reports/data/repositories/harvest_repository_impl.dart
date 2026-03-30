import 'dart:typed_data';
import '../../domain/entities/harvest_entity.dart';
import '../../domain/repositories/harvest_repository.dart';
import '../datasources/harvest_local_datasource.dart';
import '../datasources/harvest_remote_datasource.dart';

class HarvestRepositoryImpl implements HarvestRepository {
  final HarvestLocalDataSource localDataSource;
  final HarvestRemoteDataSource remoteDataSource;

  HarvestRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<List<HarvestEntity>> importCsvAndSaveToCloud(Uint8List bytes) async {
    try {
      // Pasamos los bytes a la bomba trituradora
      final harvests = await localDataSource.parseCsvBytes(bytes);
      await remoteDataSource.saveHarvestBatch(harvests);
      return harvests;
    } catch (e) {
      throw Exception('Fallo en el flujo de importación: $e');
    }
  }

  @override
  Future<List<HarvestEntity>> getHarvestReports() async {
    try {
      // Delegamos la tarea de descarga al DataSource Remoto
      return await remoteDataSource.getAllHarvests();
    } catch (e) {
      throw Exception('Fallo al descargar el historial: $e');
    }
  }
}
