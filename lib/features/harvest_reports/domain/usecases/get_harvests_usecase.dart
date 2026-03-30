import '../entities/harvest_entity.dart';
import '../repositories/harvest_repository.dart';

class GetHarvestsUseCase {
  final HarvestRepository repository;

  GetHarvestsUseCase(this.repository);

  Future<List<HarvestEntity>> call() async {
    return await repository.getHarvestReports();
  }
}
