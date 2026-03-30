import 'dart:typed_data';
import '../entities/harvest_entity.dart';
import '../repositories/harvest_repository.dart';

class ImportCsvUseCase {
  final HarvestRepository repository;

  ImportCsvUseCase(this.repository);

  Future<List<HarvestEntity>> call(Uint8List bytes) async {
    return await repository.importCsvAndSaveToCloud(bytes);
  }
}
