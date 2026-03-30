import 'dart:convert';
import 'dart:typed_data';
import 'package:csv/csv.dart';
import '../models/harvest_model.dart';

abstract class HarvestLocalDataSource {
  Future<List<HarvestModel>> parseCsvBytes(Uint8List bytes);
}

class HarvestLocalDataSourceImpl implements HarvestLocalDataSource {
  @override
  Future<List<HarvestModel>> parseCsvBytes(Uint8List bytes) async {
    try {
      // 1. Transformamos la energía cruda (bytes) en Texto (String)
      final csvString = utf8.decode(bytes);

      // 2. Usamos el convertidor síncrono de la librería CSV
      final fields = const CsvToListConverter(
        fieldDelimiter: ';',
        shouldParseNumbers: false,
      ).convert(csvString);

      if (fields.isEmpty)
        throw Exception('El archivo CSV está completamente vacío.');

      // 3. Volamos las cabeceras
      fields.removeAt(0);

      // 4. Filtramos basura de Excel
      final validRows = fields
          .where((row) => row.isNotEmpty && row[0].toString().trim().isNotEmpty)
          .toList();

      // 5. Mapeamos al modelo
      return validRows.map((row) => HarvestModel.fromCsv(row)).toList();
    } catch (e) {
      throw Exception('Fallo en el PLC de lectura CSV: $e');
    }
  }
}
