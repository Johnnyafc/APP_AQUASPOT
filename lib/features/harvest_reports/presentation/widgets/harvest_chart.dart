import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/harvest_report_entity.dart';

class HarvestChart extends StatelessWidget {
  final HarvestReportEntity reporte;

  const HarvestChart({super.key, required this.reporte});

  // --- FUNCIÓN DE PARSEO SEGURO ---
  DateTime? _safeParse(String dateStr, DateFormat format) {
    try {
      return format.parse(dateStr);
    } catch (e) {
      // Si el dato es algo como "9Hor:11 Min...", devolvemos null para ignorarlo
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final DateFormat dateFormat = DateFormat("dd.MM.yyyy HH:mm:ss");

    // Obtenemos solo las volcadas que TIENEN fechas válidas
    final volcadasValidas = reporte.volcadas
        .where((v) => _safeParse(v.tiempoCosecha, dateFormat) != null)
        .toList();

    if (volcadasValidas.length < 2) {
      return const SizedBox(
        height: 350,
        child: Center(
          child: Text("Datos de tiempo insuficientes para graficar"),
        ),
      );
    }

    final double minX = _getMinX(dateFormat, volcadasValidas);
    final double maxX = _getMaxX(dateFormat, volcadasValidas);
    final double dynamicInterval = _calculateDynamicInterval(minX, maxX);

    return Container(
      height: 380,
      padding: const EdgeInsets.only(right: 25, top: 20, bottom: 10, left: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: LineChart(
        LineChartData(
          minX: minX,
          maxX: maxX,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            horizontalInterval: 50,
            verticalInterval: dynamicInterval,
            getDrawingHorizontalLine: (value) =>
                FlLine(color: Colors.grey[100]!, strokeWidth: 1),
            getDrawingVerticalLine: (value) =>
                FlLine(color: Colors.grey[200]!, strokeWidth: 0.5),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 45,
                interval: dynamicInterval,
                getTitlesWidget: (value, meta) {
                  final date = DateTime.fromMillisecondsSinceEpoch(
                    value.toInt(),
                  );
                  return SideTitleWidget(
                    meta: meta,
                    space: 8,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          DateFormat('HH:mm').format(date),
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        Text(
                          DateFormat('dd/MM').format(date),
                          style: TextStyle(
                            fontSize: 8,
                            color: Colors.blueGrey[400],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              axisNameWidget: const Text(
                "Flujo Lb/min",
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
              ),
              sideTitles: SideTitles(
                showTitles: true,
                interval: 50,
                reservedSize: 45,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(
                    value.toInt().toString(),
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(color: Colors.grey[300]!),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: _generateFlowSpots(dateFormat, volcadasValidas),
              isCurved: true,
              color: Colors.orangeAccent,
              barWidth: 2,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.orangeAccent.withAlpha(15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- LÓGICA CORREGIDA ---

  double _getMinX(DateFormat format, List<dynamic> validas) {
    final firstDate = _safeParse(validas.first.tiempoCosecha, format)!;
    final rounded = DateTime(
      firstDate.year,
      firstDate.month,
      firstDate.day,
      firstDate.hour,
    );
    return rounded.millisecondsSinceEpoch.toDouble();
  }

  double _getMaxX(DateFormat format, List<dynamic> validas) {
    final lastDate = _safeParse(validas.last.tiempoCosecha, format)!;
    final rounded = DateTime(
      lastDate.year,
      lastDate.month,
      lastDate.day,
      lastDate.hour + 1,
    );
    return rounded.millisecondsSinceEpoch.toDouble();
  }

  double _calculateDynamicInterval(double min, double max) {
    final double durationHours = (max - min) / (1000 * 60 * 60);
    if (durationHours <= 12) return 1800000;
    if (durationHours <= 48) return 14400000;
    return 28800000;
  }

  List<FlSpot> _generateFlowSpots(DateFormat format, List<dynamic> validas) {
    List<FlSpot> spots = [];
    for (int i = 1; i < validas.length; i++) {
      final t1 = _safeParse(validas[i - 1].tiempoCosecha, format);
      final t2 = _safeParse(validas[i].tiempoCosecha, format);

      if (t1 != null && t2 != null) {
        final diff = t2.difference(t1).inSeconds;
        if (diff > 0) {
          final flujo = validas[i].totalPeso / (diff / 60);
          if (flujo < 1500)
            spots.add(FlSpot(t2.millisecondsSinceEpoch.toDouble(), flujo));
        }
      }
    }
    return spots;
  }
}
