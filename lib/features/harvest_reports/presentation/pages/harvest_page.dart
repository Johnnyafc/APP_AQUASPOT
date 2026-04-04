import 'dart:ui';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import '../../../../injection_container.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/harvest_entity.dart';
import '../../domain/entities/harvest_report_entity.dart';
import '../bloc/harvest_bloc.dart';
import '../bloc/harvest_event.dart';
import '../bloc/harvest_state.dart';
import 'harvest_detail_page.dart';

class MyCustomScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
  };
}

class HarvestPage extends StatelessWidget {
  const HarvestPage({super.key});

  Future<void> _pickAndImportCsv(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
      withData: true,
    );

    if (result != null && result.files.single.bytes != null) {
      final bytes = result.files.single.bytes!;
      if (context.mounted) {
        context.read<HarvestBloc>().add(ImportCsvEvent(bytes));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isMobile = MediaQuery.of(context).size.width < 600;

    return BlocProvider(
      create: (_) => sl<HarvestBloc>()..add(const LoadHarvestsEvent()),
      child: Builder(
        builder: (context) {
          return Scaffold(
            backgroundColor: colorScheme.surfaceContainerHighest.withAlpha(76),
            appBar: AppBar(
              title: Text(
                isMobile ? 'Cosechas AQ-08' : 'Registro de Cosechas AQ-08',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: isMobile
                      ? IconButton(
                          onPressed: () => _pickAndImportCsv(context),
                          icon: const Icon(
                            Icons.upload_file,
                            color: Colors.white,
                          ),
                          tooltip: 'Importar CSV',
                        )
                      : TextButton.icon(
                          onPressed: () => _pickAndImportCsv(context),
                          icon: const Icon(
                            Icons.upload_file,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'IMPORTAR CSV',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.white.withAlpha(40),
                          ),
                        ),
                ),
              ],
            ),
            body: BlocConsumer<HarvestBloc, HarvestState>(
              listener: (context, state) {
                if (state is HarvestError) {
                  final isSuccess = state.message.contains('✅');
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isSuccess ? state.message : '❌ ${state.message}',
                      ),
                      backgroundColor: isSuccess ? Colors.green : Colors.red,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is HarvestLoading) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(color: Colors.blueGrey),
                        const SizedBox(height: 24),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 350),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: state.progress,
                              minHeight: 12,
                              backgroundColor: Colors.grey[300],
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.blueAccent,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          state.message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (state is HarvestLoaded) {
                  return _ResponsiveHarvestTable(
                    harvests: state.filteredHarvests,
                  );
                }

                return const Center(child: Text('Esperando datos...'));
              },
            ),
          );
        },
      ),
    );
  }
}

class _ResponsiveHarvestTable extends StatefulWidget {
  final List<HarvestEntity> harvests;
  const _ResponsiveHarvestTable({required this.harvests});

  @override
  State<_ResponsiveHarvestTable> createState() =>
      _ResponsiveHarvestTableState();
}

class _ResponsiveHarvestTableState extends State<_ResponsiveHarvestTable> {
  late ScrollController _verticalController;
  late ScrollController _horizontalController;
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _verticalController = ScrollController();
    _horizontalController = ScrollController();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final tableWidth = max(screenWidth - 32, 1400.0);

    return ScrollConfiguration(
      behavior: MyCustomScrollBehavior(),
      child: Scrollbar(
        controller: _verticalController,
        thumbVisibility: true,
        child: ListView(
          controller: _verticalController,
          padding: const EdgeInsets.all(16),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    context.read<HarvestBloc>().add(SearchHarvestsEvent(value));
                  },
                  decoration: InputDecoration(
                    hintText:
                        'Buscar por ID, Máquina, Camaronera o Fecha (YYYY/MM)...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Colors.blueAccent,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              context.read<HarvestBloc>().add(
                                const SearchHarvestsEvent(''),
                              );
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
            ),

            // --- INICIO DE LA MEJORA DEL SCROLL LATERAL ---
            Theme(
              data: Theme.of(context).copyWith(
                scrollbarTheme: ScrollbarThemeData(
                  thumbVisibility: WidgetStateProperty.all(true),
                  trackVisibility: WidgetStateProperty.all(true),
                  interactive: true,
                  thickness: WidgetStateProperty.all(12.0),
                  thumbColor: WidgetStateProperty.all(
                    Colors.blueGrey.withAlpha(150),
                  ),
                  radius: const Radius.circular(8),
                  crossAxisMargin: 2,
                ),
              ),
              child: Scrollbar(
                controller: _horizontalController,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  controller: _horizontalController,
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: tableWidth,
                    child: PaginatedDataTable(
                      showCheckboxColumn: false,
                      header: Text(
                        widget.harvests.isEmpty
                            ? 'Sin coincidencias'
                            : 'Cosechas Filtradas (${widget.harvests.length})',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      rowsPerPage: isMobile ? 5 : 10,
                      showFirstLastButtons: true,
                      columns: _buildColumns(),
                      source: _HarvestDataSource(context, widget.harvests),
                    ),
                  ),
                ),
              ),
            ),

            // --- FIN DE LA MEJORA DEL SCROLL LATERAL ---
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  List<DataColumn> _buildColumns() {
    const style = TextStyle(fontWeight: FontWeight.bold, fontSize: 12);
    return const [
      DataColumn(label: Text('MÁQUINA', style: style)),
      DataColumn(label: Text('OPERADOR', style: style)),
      DataColumn(label: Text('CAMARONERA', style: style)),
      DataColumn(label: Text('ID COS.', style: style), numeric: true),
      DataColumn(label: Text('PISCINA', style: style)),
      DataColumn(label: Text('ÁREA', style: style), numeric: true),
      DataColumn(label: Text('GRAMAJE', style: style), numeric: true),
      DataColumn(label: Text('HUMEDAD', style: style), numeric: true),
      DataColumn(label: Text('TRAB.', style: style), numeric: true),
      DataColumn(label: Text('ARREGLO', style: style), numeric: true),
      DataColumn(label: Text('BÁSCULA', style: style)),
      DataColumn(label: Text('TIEMPO', style: style)),
      DataColumn(label: Text('VOLCADAS', style: style), numeric: true),
      DataColumn(label: Text('TINAS', style: style), numeric: true),
      DataColumn(label: Text('PESO TOTAL', style: style), numeric: true),
    ];
  }
}

class _HarvestDataSource extends DataTableSource {
  final List<HarvestEntity> _data;
  final BuildContext context;
  final DateFormat _dateFormat = DateFormat("dd.MM.yyyy HH:mm:ss");

  _HarvestDataSource(this.context, this._data);

  @override
  DataRow? getRow(int index) {
    if (index >= _data.length) return null;
    final h = _data[index];
    final isEven = index % 2 == 0;

    return DataRow.byIndex(
      index: index,
      onSelectChanged: (selected) {
        if (selected != null && selected) {
          final state = context.read<HarvestBloc>().state;

          if (state is HarvestLoaded) {
            // --- NAVEGACIÓN BLINDADA (Con "Llave Compuesta") ---
            String? anioActual;
            try {
              // Intentamos extraer el año de forma segura
              anioActual = _dateFormat.parse(h.tiempoCosecha).year.toString();
            } catch (_) {}

            final historiaCompleta = state.harvests.where((v) {
              // 1. Condición base obligatoria: Mismo ID y misma Piscina
              bool coincide =
                  (v.idCosecha == h.idCosecha && v.idPiscina == h.idPiscina);

              // 2. Condición adicional: Mismo Año (Si se pudo extraer correctamente)
              if (coincide && anioActual != null) {
                try {
                  final anioVolcada = _dateFormat
                      .parse(v.tiempoCosecha)
                      .year
                      .toString();
                  coincide = (anioVolcada == anioActual);
                } catch (_) {}
              }
              return coincide;
            }).toList();

            // Si encontró volcadas, navega a la página del reporte
            if (historiaCompleta.isNotEmpty) {
              final reporte = HarvestReportEntity(
                idCosecha: h.idCosecha,
                idPiscina: h.idPiscina,
                volcadas: historiaCompleta,
              );

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => HarvestDetailPage(reporte: reporte),
                ),
              );
            }
          }
        }
      },
      color: WidgetStateProperty.resolveWith<Color?>(
        (states) => isEven ? Colors.transparent : Colors.grey.withAlpha(15),
      ),
      cells: [
        DataCell(
          Text(
            h.serieMaquina,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        DataCell(Text(h.operador)),
        DataCell(Text(h.camaronera.trim().isEmpty ? 'N/A' : h.camaronera)),
        DataCell(Text('${h.idCosecha}')),
        DataCell(Text('P${h.idPiscina}')),
        DataCell(Text(h.areaPiscina.toStringAsFixed(1))),
        DataCell(Text(h.gramajeCamaron.toStringAsFixed(0))),
        DataCell(Text('${h.humedad}%')),
        DataCell(Text('${h.trabajadores}')),
        DataCell(Text('${h.arreglo}')),
        DataCell(_buildStatusChip(h.basculaCalibrada)),
        DataCell(Text(TimeFormatter.normalizePLC_Time(h.tiempoCosecha))),
        DataCell(Text('${h.totalVolcadas}')),
        DataCell(Text('${h.totalTinas}')),
        DataCell(
          Text(
            h.totalPeso.toStringAsFixed(2),
            style: const TextStyle(
              color: Colors.blue,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(bool calibrated) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: calibrated ? const Color(0xFFECFDF5) : const Color(0xFFFFF1F2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: calibrated ? const Color(0xFFA7F3D0) : const Color(0xFFFECDD3),
        ),
      ),
      child: Text(
        calibrated ? 'LISTO' : 'REVISAR',
        style: TextStyle(
          color: calibrated ? const Color(0xFF047857) : const Color(0xFFBE123C),
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  bool get isRowCountApproximate => false;
  @override
  int get rowCount => _data.length;
  @override
  int get selectedRowCount => 0;
}
