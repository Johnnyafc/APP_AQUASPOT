import '../entities/harvest_entity.dart';
import '../repositories/harvest_repository.dart';

class GetHarvestsUseCase {
  final HarvestRepository repository;

  GetHarvestsUseCase(this.repository);

  // Perforamos el ducto: aceptamos el parámetro y lo enviamos hacia abajo
  Future<List<HarvestEntity>> call({bool forceRefresh = false}) async {
    return await repository.getHarvestReports(forceRefresh: forceRefresh);
  }
}
