import 'dart:io';
import '../entities/harvest_entity.dart';

class ExportPdfUseCase {
  Future<File> call(List<HarvestEntity> harvests) async {
    // Aquí meteremos el código duro de la librería 'pdf' para dibujar celdas,
    // inyectar el logo de la camaronera y calcular totales.
    throw UnimplementedError(
      'El motor de impresión PDF aún no está calibrado, ingeniero.',
    );
  }
}
