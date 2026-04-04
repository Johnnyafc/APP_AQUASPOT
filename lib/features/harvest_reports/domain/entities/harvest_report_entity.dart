import 'dart:math';
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';
import 'harvest_entity.dart';

/// Modelo interno para el resumen de la tabla inferior
class HourlySummary {
  final String label;
  final double totalPeso;
  final int volcadas;
  final double flujo;

  HourlySummary({
    required this.label,
    required this.totalPeso,
    required this.volcadas,
    required this.flujo,
  });
}

class HarvestReportEntity extends Equatable {
  final int idCosecha;
  final List<HarvestEntity> volcadas;

  const HarvestReportEntity({required this.idCosecha, required this.volcadas});

  // --- DATOS GENERALES ---
  String get camaronera =>
      volcadas.isNotEmpty ? volcadas.first.camaronera : 'N/A';
  String get piscina =>
      volcadas.isNotEmpty ? 'P${volcadas.first.idPiscina}' : 'N/A';
  double get hectareas =>
      volcadas.isNotEmpty ? volcadas.first.areaPiscina : 0.0;

  // --- RESULTADOS TOTALES ---
  double get totalCosechadoBruto =>
      volcadas.fold(0, (sum, item) => sum + item.totalPeso);
  int get totalVolcadas => volcadas.length;

  /// Flujo promedio real basado en el tiempo transcurrido
  double get flujoPromedio {
    if (volcadas.length < 2) return 0.0;
    final format = DateFormat("dd.MM.yyyy HH:mm:ss");
    try {
      final inicio = format.parse(volcadas.first.tiempoCosecha);
      final fin = format.parse(volcadas.last.tiempoCosecha);
      final diffMin = fin.difference(inicio).inMinutes;
      return diffMin > 0 ? totalCosechadoBruto / diffMin : totalCosechadoBruto;
    } catch (e) {
      return totalCosechadoBruto / volcadas.length;
    }
  }

  /// Desviación Estándar de los pesos de las volcadas
  double get desviacionEstandar {
    if (volcadas.isEmpty) return 0.0;
    final double media = totalCosechadoBruto / volcadas.length;
    final double sumaVarianzas = volcadas.fold(
      0,
      (sum, item) => sum + pow(item.totalPeso - media, 2),
    );
    return sqrt(sumaVarianzas / volcadas.length);
  }

  /// LÓGICA DE AGRUPAMIENTO HORARIO (Paso 5)
  List<HourlySummary> get resumenHorario {
    if (volcadas.isEmpty) return [];
    final format = DateFormat("dd.MM.yyyy HH:mm:ss");
    final Map<String, List<HarvestEntity>> grupos = {};

    for (var v in volcadas) {
      try {
        final date = format.parse(v.tiempoCosecha);
        // Agrupamos por Día y Hora (ej: "18/04 22:00")
        final String key = "${date.day}/${date.month} ${date.hour}:00";
        grupos.putIfAbsent(key, () => []).add(v);
      } catch (e) {
        continue;
      }
    }

    return grupos.entries.map((entry) {
      final pesoTotal = entry.value.fold(
        0.0,
        (sum, item) => sum + item.totalPeso,
      );
      return HourlySummary(
        label: entry.key,
        totalPeso: pesoTotal,
        volcadas: entry.value.length,
        flujo: pesoTotal / 60, // Lb/min promedio en esa hora
      );
    }).toList();
  }

  @override
  List<Object?> get props => [idCosecha, volcadas];
}
