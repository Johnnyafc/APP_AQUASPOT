// lib/features/harvest_reports/presentation/widgets/harvest_data_table.dart

import 'package:flutter/material.dart';
import '../../domain/entities/harvest_entity.dart';
import 'harvest_data_source.dart';

class HarvestDataTable extends StatelessWidget {
  final List<HarvestEntity> harvests;
  final VoidCallback onImportPressed;

  const HarvestDataTable({
    super.key,
    required this.harvests,
    required this.onImportPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final dataSource = HarvestDataSource(context, harvests);

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: PaginatedDataTable(
          header: Row(
            children: [
              Icon(Icons.analytics_outlined, color: colorScheme.primary),
              const SizedBox(width: 12),
              const Text(
                'Panel de Telemetría de Cosecha',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
            ],
          ),
          actions: [
            FilledButton.icon(
              onPressed: onImportPressed,
              icon: const Icon(Icons.add_to_photos_outlined, size: 18),
              label: const Text('Sincronizar AQ-08'),
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
          rowsPerPage: 10,
          columnSpacing: 24,
          horizontalMargin: 24,
          headingRowHeight: 56,
          dataRowMinHeight: 48,
          dataRowMaxHeight: 52,
          // COLOR DE LA CABECERA (Industrial Look)
          headingRowColor: MaterialStateProperty.all(
            colorScheme.primaryContainer.withOpacity(0.4),
          ),
          source: dataSource,
          columns: _buildColumns(colorScheme),
        ),
      ),
    );
  }

  List<DataColumn> _buildColumns(ColorScheme colorScheme) {
    TextStyle headerStyle = TextStyle(
      fontWeight: FontWeight.bold,
      color: colorScheme.onSurfaceVariant,
      fontSize: 12,
      letterSpacing: 1.1,
    );

    return [
      DataColumn(label: Text('MÁQUINA', style: headerStyle)),
      DataColumn(label: Text('OPERADOR', style: headerStyle)),
      DataColumn(label: Text('CAMARONERA', style: headerStyle)),
      DataColumn(label: Text('ID COS.', style: headerStyle), numeric: true),
      DataColumn(label: Text('PISCINA', style: headerStyle)),
      DataColumn(label: Text('ÁREA (HA)', style: headerStyle), numeric: true),
      DataColumn(label: Text('GRAMAJE (G)', style: headerStyle), numeric: true),
      DataColumn(label: Text('HUMEDAD (%)', style: headerStyle), numeric: true),
      DataColumn(label: Text('TRAB.', style: headerStyle), numeric: true),
      DataColumn(label: Text('BÁSCULA', style: headerStyle)),
      DataColumn(label: Text('TIEMPO', style: headerStyle)),
      DataColumn(label: Text('VOLCADAS', style: headerStyle), numeric: true),
      DataColumn(label: Text('TINAS', style: headerStyle), numeric: true),
      DataColumn(
        label: Text('PESO TOTAL (LB)', style: headerStyle),
        numeric: true,
      ),
    ];
  }
}
