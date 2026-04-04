import 'dart:ui';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/harvest_report_entity.dart';
import '../widgets/harvest_chart.dart';
import '../../../../core/utils/pdf_generator_service.dart';
import '../bloc/harvest_bloc.dart';
import '../bloc/harvest_event.dart';

class HarvestDetailPage extends StatelessWidget {
  final HarvestReportEntity reporte;

  const HarvestDetailPage({super.key, required this.reporte});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Reporte de Cosecha #${reporte.idCosecha}'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () => _showExportMenu(context),
            tooltip: 'Exportar Reporte',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. FILA DE RESUMEN SUPERIOR
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: _buildGeneralDataCard(context)),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: _buildResultsCard(context)),
              ],
            ),
            const SizedBox(height: 24),

            // 2. SECCIÓN DE LA CURVA (TIEMPO REAL)
            _buildSectionTitle("CURVA DE COSECHA (PESO POR TIEMPO)"),
            const SizedBox(height: 12),
            HarvestChart(reporte: reporte),
            const SizedBox(height: 24),

            // 3. TABLA DE RESUMEN DE COSECHA (AGRUPADO)
            _buildSectionTitle("RESUMEN DE COSECHA (POR BLOQUES)"),
            const SizedBox(height: 12),
            _buildHourlySummaryTable(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 14,
        color: Colors.blueGrey,
        letterSpacing: 1.1,
      ),
    );
  }

  Widget _buildGeneralDataCard(BuildContext context) {
    final meta = reporte.volcadas.first;
    return _InfoCard(
      title: "DATOS GENERALES",
      icon: Icons.assignment_outlined,
      children: [
        _infoRow("CAMARONERA", reporte.camaronera),
        _infoRow("ID PISCINA", reporte.piscina),
        _infoRow("HECTÁREAS", "${reporte.hectareas} Ha"),
        _infoRow("GRAMAJE", "${meta.gramajeCamaron}g"),
        _infoRow("FECHA", meta.tiempoCosecha.split(' ')[0]),
        _infoRow("OPERADOR", meta.operador),
      ],
    );
  }

  Widget _buildResultsCard(BuildContext context) {
    return _InfoCard(
      title: "RESULTADOS",
      icon: Icons.analytics_outlined,
      headerColor: Colors.blue[700],
      children: [
        _infoRow(
          "TOTAL (LB)",
          reporte.totalCosechadoBruto.toStringAsFixed(2),
          isBold: true,
        ),
        _infoRow("VOLCADAS", "${reporte.totalVolcadas}"),
        _infoRow(
          "FLUJO PROM.",
          "${reporte.flujoPromedio.toStringAsFixed(2)} LB/min",
        ),
        _infoRow(
          "DESV. ESTÁNDAR",
          "${reporte.desviacionEstandar.toStringAsFixed(2)} LB",
          color: Colors.blue[900],
        ),
        _infoRow("HUMEDAD PROM.", "${reporte.volcadas.first.humedad}%"),
      ],
    );
  }

  Widget _buildHourlySummaryTable() {
    final resumen = reporte.resumenHorario;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Table(
        border: TableBorder.symmetric(
          inside: BorderSide(color: Colors.grey[200]!),
        ),
        children: [
          const TableRow(
            decoration: BoxDecoration(color: Color(0xFFF8FAFC)),
            children: [
              _Cell("Bloque / Hora", isHeader: true),
              _Cell("Peso (Lb)", isHeader: true),
              _Cell("Flujo Neto", isHeader: true),
            ],
          ),
          if (resumen.isEmpty)
            const TableRow(children: [_Cell("-"), _Cell("-"), _Cell("-")]),
          ...resumen.map(
            (item) => TableRow(
              children: [
                _Cell(item.label),
                _Cell(item.totalPeso.toStringAsFixed(2)),
                _Cell("${item.flujo.toStringAsFixed(2)} Lb/min"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(
    String label,
    String value, {
    bool isBold = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: color ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  void _showExportMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
            title: const Text('Exportar Reporte a PDF'),
            onTap: () {
              Navigator.pop(bottomSheetContext); // Cierra el menú inferior
              // Llama al servicio para generar y mostrar el PDF del reporte actual
              PdfGeneratorService.generarReporteCosecha(reporte);
            },
          ),
          ListTile(
            leading: const Icon(Icons.table_chart, color: Colors.green),
            title: const Text('Exportar Datos Generales a CSV'),
            onTap: () {
              Navigator.pop(bottomSheetContext); // Cierra el menú inferior
              // Llama al BLoC para exportar el CSV general
              context.read<HarvestBloc>().add(ExportToCsvEvent());
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  final Color? headerColor;

  const _InfoCard({
    required this.title,
    required this.icon,
    required this.children,
    this.headerColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[300]!),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: headerColor ?? Colors.blueGrey[800],
            child: Row(
              children: [
                Icon(icon, size: 16, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  final String text;
  final bool isHeader;
  const _Cell(this.text, {this.isHeader = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 10,
          fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
          color: isHeader ? Colors.blueGrey[900] : Colors.black87,
        ),
      ),
    );
  }
}
