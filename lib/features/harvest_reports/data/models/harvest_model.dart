import '../../domain/entities/harvest_entity.dart';

class HarvestModel extends HarvestEntity {
  const HarvestModel({
    required super.serieMaquina,
    required super.operador,
    required super.camaronera,
    required super.idCosecha,
    required super.idPiscina,
    required super.areaPiscina,
    required super.gramajeCamaron,
    required super.humedad,
    required super.trabajadores,
    required super.arreglo,
    required super.basculaCalibrada,
    required super.tiempoCosecha,
    required super.totalPeso,
    required super.totalVolcadas,
    required super.totalTinas,
  });

  // EL FILTRO DE SEÑAL: Convierte la fila del CSV (List<dynamic>) a nuestro Modelo
  factory HarvestModel.fromCsv(List<dynamic> row) {
    // Función mecatrónica para limpiar la basura de Excel (comas por puntos)
    double parseDouble(dynamic value) {
      if (value == null || value.toString().trim().isEmpty) return 0.0;
      if (value is num) return value.toDouble();
      // Si viene como "21,3", lo cambia a "21.3" y lo convierte
      final cleanString = value.toString().replaceAll(',', '.').trim();
      return double.tryParse(cleanString) ?? 0.0;
    }

    int parseInt(dynamic value) {
      if (value == null || value.toString().trim().isEmpty) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString().trim()) ?? 0;
    }

    // Mapeo estricto basado en las columnas de tu imagen
    return HarvestModel(
      serieMaquina: row.isNotEmpty ? row[0].toString().trim() : 'DESCONOCIDA',
      operador: row.length > 1 ? row[1].toString().trim() : 'N/A',
      idCosecha: row.length > 2 ? parseInt(row[2]) : 0,
      idPiscina: row.length > 3 ? parseInt(row[3]) : 0,
      areaPiscina: row.length > 4 ? parseDouble(row[4]) : 0.0,
      gramajeCamaron: row.length > 5 ? parseDouble(row[5]) : 0.0,
      humedad: row.length > 6 ? parseDouble(row[6]) : 0.0,
      trabajadores: row.length > 7 ? parseInt(row[7]) : 0,
      arreglo: row.length > 8 ? parseInt(row[8]) : 0,
      // Si en el Excel dice "SI", es true. Cualquier otra cosa es false.
      basculaCalibrada: row.length > 9
          ? row[9].toString().trim().toUpperCase() == 'SI'
          : false,
      tiempoCosecha: row.length > 10 ? row[10].toString().trim() : '00:00:00',
      totalPeso: row.length > 11 ? parseDouble(row[11]) : 0.0,
      totalVolcadas: row.length > 12 ? parseInt(row[12]) : 0,
      totalTinas: row.length > 13 ? parseInt(row[13]) : 0,
      camaronera: row.length > 14 ? row[14].toString() : 'Desconocida',
    );
  }

  // EL ENSAMBLADOR: Convierte el Modelo en un JSON (Mapa) para enviarlo a Firebase
  Map<String, dynamic> toJson() {
    return {
      'serieMaquina': serieMaquina,
      'operador': operador,
      'camaronera': camaronera,
      'idCosecha': idCosecha,
      'idPiscina': idPiscina,
      'areaPiscina': areaPiscina,
      'gramajeCamaron': gramajeCamaron,
      'humedad': humedad,
      'trabajadores': trabajadores,
      'arreglo': arreglo,
      'basculaCalibrada': basculaCalibrada,
      'tiempoCosecha': tiempoCosecha,
      'totalPeso': totalPeso,
      'totalVolcadas': totalVolcadas,
      'totalTinas': totalTinas,
      // Le inyectamos la fecha exacta en la que el sistema procesó este dato
      'fechaProcesamiento': DateTime.now().toIso8601String(),
    };
  }

  // EL RECEPTOR: Cuando descargamos los datos de Firebase para la tabla/PDF
  factory HarvestModel.fromJson(Map<String, dynamic> json) {
    return HarvestModel(
      serieMaquina: json['serieMaquina'] ?? '',
      operador: json['operador'] ?? '',
      camaronera: json['camaronera'] ?? 'Desconocida',
      idCosecha: json['idCosecha'] ?? 0,
      idPiscina: json['idPiscina'] ?? 0,
      areaPiscina: (json['areaPiscina'] ?? 0).toDouble(),
      gramajeCamaron: (json['gramajeCamaron'] ?? 0).toDouble(),
      humedad: (json['humedad'] ?? 0).toDouble(),
      trabajadores: json['trabajadores'] ?? 0,
      arreglo: json['arreglo'] ?? 0,
      basculaCalibrada: json['basculaCalibrada'] ?? false,
      tiempoCosecha: json['tiempoCosecha'] ?? '',
      totalPeso: (json['totalPeso'] ?? 0).toDouble(),
      totalVolcadas: json['totalVolcadas'] ?? 0,
      totalTinas: json['totalTinas'] ?? 0,
    );
  }
}
