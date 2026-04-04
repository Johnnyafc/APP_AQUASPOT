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

  // EL ADAPTADOR: Convierte la entidad pura (Dominio) en un Modelo (Data)
  factory HarvestModel.fromEntity(HarvestEntity entity) {
    return HarvestModel(
      serieMaquina: entity.serieMaquina,
      operador: entity.operador,
      camaronera: entity.camaronera,
      idCosecha: entity.idCosecha,
      idPiscina: entity.idPiscina,
      areaPiscina: entity.areaPiscina,
      gramajeCamaron: entity.gramajeCamaron,
      humedad: entity.humedad,
      trabajadores: entity.trabajadores,
      arreglo: entity.arreglo,
      basculaCalibrada: entity.basculaCalibrada,
      tiempoCosecha: entity.tiempoCosecha,
      totalPeso: entity.totalPeso,
      totalVolcadas: entity.totalVolcadas,
      totalTinas: entity.totalTinas,
    );
  }

  // EL ENSAMBLADOR: Convierte el Modelo en un JSON para Firebase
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
      'fechaProcesamiento': DateTime.now()
          .toIso8601String(), // Timestamp automático
    };
  }

  // EL RECEPTOR: Cuando descargamos los datos de Firebase
  factory HarvestModel.fromJson(Map<String, dynamic> json) {
    return HarvestModel(
      serieMaquina: json['serieMaquina'] ?? 'DESCONOCIDA',
      operador: json['operador'] ?? 'N/A',
      camaronera: json['camaronera'] ?? 'Desconocida',
      idCosecha: json['idCosecha'] ?? 0,
      idPiscina: json['idPiscina'] ?? 0,
      areaPiscina: (json['areaPiscina'] ?? 0).toDouble(),
      gramajeCamaron: (json['gramajeCamaron'] ?? 0).toDouble(),
      humedad: (json['humedad'] ?? 0).toDouble(),
      trabajadores: json['trabajadores'] ?? 0,
      arreglo: json['arreglo'] ?? 0,
      basculaCalibrada: json['basculaCalibrada'] ?? false,
      tiempoCosecha: json['tiempoCosecha'] ?? '00:00:00',
      totalPeso: (json['totalPeso'] ?? 0).toDouble(),
      totalVolcadas: json['totalVolcadas'] ?? 0,
      totalTinas: json['totalTinas'] ?? 0,
    );
  }
}
