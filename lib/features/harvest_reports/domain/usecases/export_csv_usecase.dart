import 'dart:convert';
import 'dart:typed_data';
import 'package:csv/csv.dart';
import 'package:file_saver/file_saver.dart';
import '../entities/harvest_entity.dart';

class ExportCsvUseCase {
  Future<void> call(List<HarvestEntity> harvests) async {
    if (harvests.isEmpty) throw Exception("No hay datos para exportar.");

    // 1. Armamos las cabeceras con tildes y todo
    List<List<dynamic>> rows = [
      [
        'Máquina',
        'Operador',
        'Camaronera',
        'ID Cosecha',
        'ID Piscina',
        'Área (ha)',
        'Gramaje (g)',
        'Humedad (%)',
        'Trabajadores',
        'Arreglo',
        'Báscula Calibrada',
        'Tiempo',
        'Volcadas',
        'Tinas',
        'Peso Total (lb)',
      ],
    ];

    // 2. Extraemos la energía de cada entidad y la ponemos en la fila
    for (var h in harvests) {
      rows.add([
        h.serieMaquina,
        h.operador,
        h.camaronera,
        h.idCosecha,
        h.idPiscina,
        h.areaPiscina,
        h.gramajeCamaron,
        h.humedad,
        h.trabajadores,
        h.arreglo,
        h.basculaCalibrada ? 'SÍ' : 'NO',
        h.tiempoCosecha,
        h.totalVolcadas,
        h.totalTinas,
        h.totalPeso,
      ]);
    }

    // 3. Convertimos la tabla a un texto gigante separado por punto y coma (;)
    String csvData = const ListToCsvConverter(
      fieldDelimiter: ';',
    ).convert(rows);

    // =========================================================================
    // LA CURA CONTRA EXCEL: Inyectamos el prefijo BOM (Byte Order Mark) \uFEFF
    // Esto obliga a Windows y a Excel a leer el archivo en UTF-8 nativo
    // =========================================================================
    String csvDataWithBOM = '\uFEFF$csvData';

    // 4. Transformamos el texto a Bytes con el BOM incluido
    Uint8List bytes = Uint8List.fromList(utf8.encode(csvDataWithBOM));

    // 5. Disparamos la descarga universal
    await FileSaver.instance.saveFile(
      name: 'Reporte_Aquaspot_${DateTime.now().millisecondsSinceEpoch}',
      bytes: bytes,
      ext: 'csv',
      mimeType: MimeType.csv,
    );
  }
}
