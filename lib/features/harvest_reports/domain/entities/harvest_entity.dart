import 'package:equatable/equatable.dart';

class HarvestEntity extends Equatable {
  final String serieMaquina;
  final String operador;
  final String camaronera;
  final int idCosecha;
  final int idPiscina;
  final double areaPiscina;
  final double gramajeCamaron;
  final double humedad;
  final int trabajadores;
  final int arreglo;
  final bool basculaCalibrada;
  final String tiempoCosecha;
  final double totalPeso;
  final int totalVolcadas;
  final int totalTinas;

  const HarvestEntity({
    required this.serieMaquina,
    required this.operador,
    required this.camaronera,
    required this.idCosecha,
    required this.idPiscina,
    required this.areaPiscina,
    required this.gramajeCamaron,
    required this.humedad,
    required this.trabajadores,
    required this.arreglo,
    required this.basculaCalibrada,
    required this.tiempoCosecha,
    required this.totalPeso,
    required this.totalVolcadas,
    required this.totalTinas,
  });

  // Equatable usa esto para saber si dos filas del Excel son exactamente la misma lectura
  // Usamos el ID de la cosecha y la máquina como "llaves primarias"
  @override
  List<Object?> get props => [
    serieMaquina,
    operador,
    camaronera,
    idCosecha,
    idPiscina,
    areaPiscina,
    gramajeCamaron,
    humedad,
    trabajadores,
    arreglo,
    basculaCalibrada,
    tiempoCosecha,
    totalPeso,
    totalVolcadas,
    totalTinas,
  ];
}
