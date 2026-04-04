// lib/features/harvest_reports/presentation/widgets/harvest_data_source.dart

import 'package:flutter/material.dart';
import '../../domain/entities/harvest_entity.dart';
import '../../../../core/utils/date_formatter.dart';

class HarvestDataSource extends DataTableSource {
  final BuildContext context;
  final List<HarvestEntity> harvests;

  HarvestDataSource(this.context, this.harvests);

  @override
  DataRow? getRow(int index) {
    if (index >= harvests.length) return null;
    final h = harvests[index];
    final isEven = index % 2 == 0;

    return DataRow.byIndex(
      index: index,
      // Zebra Striping para no perder la vista entre filas
      color: WidgetStateProperty.all(
        isEven ? Colors.transparent : Colors.grey.withAlpha(10),
      ),
      cells: [
        DataCell(
          Text(
            h.serieMaquina,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
        DataCell(Text(h.operador)),
        DataCell(Text(h.camaronera.isEmpty ? 'N/A' : h.camaronera)),
        DataCell(Text('${h.idCosecha}')),
        DataCell(_buildPiscinaBadge(h.idPiscina)),
        DataCell(Text(h.areaPiscina.toStringAsFixed(1))),
        DataCell(Text(h.gramajeCamaron.toStringAsFixed(1))),
        DataCell(Text('${h.humedad}%')),
        DataCell(Text('${h.trabajadores}')),
        DataCell(_buildStatusChip(h.basculaCalibrada)),
        DataCell(Text(TimeFormatter.normalizePLC_Time(h.tiempoCosecha))),
        DataCell(Text('${h.totalVolcadas}')),
        DataCell(Text('${h.totalTinas}')),
        DataCell(_buildWeightText(h.totalPeso)),
      ],
    );
  }

  Widget _buildPiscinaBadge(int id) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade50,
        shape: BoxShape.circle,
      ),
      child: Text(
        'P$id',
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatusChip(bool calibrated) {
    // Definimos los colores manualmente ya que Emerald y Rose no existen en el SDK estándar
    final Color bgColor = calibrated
        ? const Color(0xFFECFDF5)
        : const Color(0xFFFFF1F2);
    final Color borderColor = calibrated
        ? const Color(0xFFA7F3D0)
        : const Color(0xFFFECDD3);
    final Color textColor = calibrated
        ? const Color(0xFF047857)
        : const Color(0xFFBE123C);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        calibrated ? 'LISTO' : 'REVISAR',
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildWeightText(double weight) {
    return Text(
      weight.toStringAsFixed(2),
      style: const TextStyle(
        color: Colors.blueAccent,
        fontWeight: FontWeight.w900,
        fontSize: 14,
      ),
    );
  }

  @override
  bool get isRowCountApproximate => false;
  @override
  int get rowCount => harvests.length;
  @override
  int get selectedRowCount => 0;
}
