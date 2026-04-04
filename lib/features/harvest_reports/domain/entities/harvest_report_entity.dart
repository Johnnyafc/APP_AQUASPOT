import 'dart:math';
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';
import 'harvest_entity.dart';

/// Modelo para las filas de la tabla de resumen horario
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
  final int idPiscina;
  final List<HarvestEntity> volcadas;

  static final _format = DateFormat("dd.MM.yyyy HH:mm:ss");

  // El constructor auto-limpia y ordena cronológicamente al crearse
  HarvestReportEntity({
    required this.idCosecha,
    required this.idPiscina,
    required List<HarvestEntity> volcadas,
  }) : volcadas = _prepareVolcadas(volcadas);

  /// Limpia datos corruptos y ordena matemáticamente por fecha
  static List<HarvestEntity> _prepareVolcadas(List<HarvestEntity> rawList) {
    // 1. Filtramos: Solo fechas que el sistema pueda entender
    final List<HarvestEntity> cleanList = rawList.where((v) {
      try {
        _format.parse(v.tiempoCosecha);
        return true;
      } catch (_) {
        return false;
      }
    }).toList();

    // 2. Ordenamos: Matemáticamente por DateTime (No por texto)
    cleanList.sort((a, b) {
      final dateA = _format.parse(a.tiempoCosecha);
      final dateB = _format.parse(b.tiempoCosecha);
      return dateA.compareTo(dateB);
    });

    return cleanList;
  }

  // ===========================================================================
  // GETTERS DE DATOS GENERALES (CORREGIDOS PARA TU UI)
  // ===========================================================================
  String get camaronera =>
      volcadas.isNotEmpty ? volcadas.first.camaronera : 'N/A';

  // Se mantiene como "piscina" para que tu harvest_detail_page no de error
  String get piscina =>
      volcadas.isNotEmpty ? 'P${volcadas.first.idPiscina}' : 'N/A';

  double get hectareas =>
      volcadas.isNotEmpty ? volcadas.first.areaPiscina : 0.0;

  double get totalCosechadoBruto =>
      volcadas.fold(0, (sum, item) => sum + item.totalPeso);

  int get totalVolcadas => volcadas.length;

  // ===========================================================================
  // REGLAS DE NEGOCIO: CONTINUIDAD Y SEGMENTACIÓN
  // ===========================================================================

  /// Divide la cosecha en bloques si hay pausas > 12 horas (Raleos o Fallas)
  List<List<HarvestEntity>> get segmentosCosecha {
    if (volcadas.isEmpty) return [];

    List<List<HarvestEntity>> segmentos = [];
    List<HarvestEntity> segmentoActual = [volcadas.first];

    for (int i = 1; i < volcadas.length; i++) {
      try {
        final t1 = _format.parse(volcadas[i - 1].tiempoCosecha);
        final t2 = _format.parse(volcadas[i].tiempoCosecha);

        if (t2.difference(t1).inHours >= 12) {
          segmentos.add(segmentoActual);
          segmentoActual = [volcadas[i]];
        } else {
          segmentoActual.add(volcadas[i]);
        }
      } catch (e) {
        continue;
      }
    }
    segmentos.add(segmentoActual);
    return segmentos;
  }

  // ===========================================================================
  // CÁLCULOS ESTADÍSTICOS
  // ===========================================================================

  double get flujoPromedio {
    if (volcadas.length < 2) return 0.0;
    try {
      final inicio = _format.parse(volcadas.first.tiempoCosecha);
      final fin = _format.parse(volcadas.last.tiempoCosecha);
      final diffMin = fin.difference(inicio).inMinutes;
      return diffMin > 0 ? totalCosechadoBruto / diffMin : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  double get desviacionEstandar {
    if (volcadas.isEmpty) return 0.0;
    final double media = totalCosechadoBruto / volcadas.length;
    final double sumaVarianzas = volcadas.fold(0, (sum, item) {
      return sum + pow(item.totalPeso - media, 2);
    });
    return sqrt(sumaVarianzas / volcadas.length);
  }

  // ===========================================================================
  // LÓGICA DE AGRUPAMIENTO PARA TABLA
  // ===========================================================================
  List<HourlySummary> get resumenHorario {
    if (volcadas.isEmpty) return [];

    final Map<String, List<HarvestEntity>> grupos = {};

    for (var v in volcadas) {
      try {
        final date = _format.parse(v.tiempoCosecha);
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
        flujo: pesoTotal / 60,
      );
    }).toList();
  }

  @override
  List<Object?> get props => [idCosecha, idPiscina, volcadas];
}
