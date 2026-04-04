import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../../features/harvest_reports/domain/entities/harvest_report_entity.dart';

class PdfGeneratorService {
  /// Genera y descarga el PDF del reporte de cosecha
  static Future<void> generarReporteCosecha(HarvestReportEntity reporte) async {
    final pdf = pw.Document();

    // 1. CARGAR FUENTES CON SOPORTE UNICODE (Acentos, ñ, etc.)
    // Esto soluciona el error de "Helvetica has no Unicode support"
    final fontRegular = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    final myTheme = pw.ThemeData.withFont(base: fontRegular, bold: fontBold);

    // Obtenemos los datos para mostrar
    final fecha = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());
    final maquina = reporte.volcadas.isNotEmpty
        ? reporte.volcadas.first.serieMaquina
        : 'N/A';
    final operador = reporte.volcadas.isNotEmpty
        ? reporte.volcadas.first.operador
        : 'N/A';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        theme: myTheme, // <--- Aplicamos el tema con la fuente segura
        build: (pw.Context context) {
          return [
            _buildHeader(reporte, fecha),
            pw.SizedBox(height: 20),
            _buildDatosGenerales(reporte, maquina, operador),
            pw.SizedBox(height: 20),
            _buildEstadisticas(reporte),
            pw.SizedBox(height: 30),
            _buildTablaResumen(reporte),
            pw.SizedBox(height: 50),
            _buildFirmas(),
          ];
        },
        footer: (pw.Context context) {
          return pw.Container(
            alignment: pw.Alignment.centerRight,
            margin: const pw.EdgeInsets.only(top: 10.0),
            child: pw.Text(
              'Página ${context.pageNumber} de ${context.pagesCount}',
              style: const pw.TextStyle(color: PdfColors.grey),
            ),
          );
        },
      ),
    );

    // 2. GENERAMOS LOS BYTES DEL PDF
    final Uint8List pdfBytes = await pdf.save();

    // 3. DESCARGA / COMPARTIR (Soluciona el crash de Platform.operatingSystem)
    // En Web: Descarga el archivo al PC.
    // En Móvil: Abre la ventana de "Compartir por WhatsApp, Correo, etc."
    final String fileName =
        'Reporte_Cosecha_${reporte.idCosecha}_P${reporte.idPiscina}.pdf';
    await Printing.sharePdf(bytes: pdfBytes, filename: fileName);
  }

  // ===========================================================================
  // WIDGETS DEL PDF
  // ===========================================================================

  static pw.Widget _buildHeader(
    HarvestReportEntity reporte,
    String fechaImpresion,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'REPORTE OFICIAL DE COSECHA',
          style: pw.TextStyle(
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blue900,
          ),
        ),
        pw.Divider(color: PdfColors.blue900, thickness: 2),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'ID Cosecha: ${reporte.idCosecha}',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              'Fecha Emisión: $fechaImpresion',
              style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildDatosGenerales(
    HarvestReportEntity reporte,
    String maquina,
    String operador,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: const pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _infoText('Camaronera:', reporte.camaronera),
                _infoText('Piscina:', 'P${reporte.idPiscina}'),
                _infoText('Área:', '${reporte.hectareas} Ha'),
              ],
            ),
          ),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _infoText('Máquina:', maquina),
                _infoText('Operador:', operador),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildEstadisticas(HarvestReportEntity reporte) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Métricas de Rendimiento',
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            _kpiBox(
              'Peso Total',
              '${reporte.totalCosechadoBruto.toStringAsFixed(2)} Lb',
            ),
            _kpiBox(
              'Flujo Promedio',
              '${reporte.flujoPromedio.toStringAsFixed(1)} Lb/min',
            ),
            _kpiBox('Volcadas Totales', '${reporte.totalVolcadas}'),
          ],
        ),
      ],
    );
  }

  static pw.Widget _kpiBox(String label, String value) {
    return pw.Container(
      width: 150,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue800,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildTablaResumen(HarvestReportEntity reporte) {
    final datos = reporte.resumenHorario;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Resumen de Extracción por Hora',
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 10),
        pw.TableHelper.fromTextArray(
          context: null,
          headerStyle: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.white,
          ),
          headerDecoration: const pw.BoxDecoration(
            color: PdfColors.blueGrey800,
          ),
          cellAlignment: pw.Alignment.centerRight,
          cellAlignments: {0: pw.Alignment.centerLeft},
          data: <List<String>>[
            <String>[
              'Bloque / Hora',
              'Volcadas',
              'Flujo (Lb/min)',
              'Peso Total (Lb)',
            ],
            ...datos.map(
              (item) => [
                item.label,
                item.volcadas.toString(),
                item.flujo.toStringAsFixed(2),
                item.totalPeso.toStringAsFixed(2),
              ],
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildFirmas() {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
      children: [
        _espacioFirma('Firma Operador AQ-08'),
        _espacioFirma('Firma Biólogo/Jefe Campamento'),
      ],
    );
  }

  static pw.Widget _espacioFirma(String cargo) {
    return pw.Column(
      children: [
        pw.Container(width: 200, height: 1, color: PdfColors.black),
        pw.SizedBox(height: 5),
        pw.Text(cargo, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
      ],
    );
  }

  static pw.Widget _infoText(String label, String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        children: [
          pw.Text(
            '$label ',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(text),
        ],
      ),
    );
  }
}
