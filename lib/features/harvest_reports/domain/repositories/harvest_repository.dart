import 'dart:typed_data';
import '../entities/harvest_entity.dart';

abstract class HarvestRepository {
  // Ahora recibe bytes en lugar de File
  Future<List<HarvestEntity>> importCsvAndSaveToCloud(Uint8List bytes);
  Future<List<HarvestEntity>> getHarvestReports();
}
