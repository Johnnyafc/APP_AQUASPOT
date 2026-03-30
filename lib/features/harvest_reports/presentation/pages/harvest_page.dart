import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/harvest_entity.dart';
import '../bloc/harvest_bloc.dart';
import '../bloc/harvest_event.dart';
import '../bloc/harvest_state.dart';

class HarvestPage extends StatelessWidget {
  const HarvestPage({super.key});

  // Función mecatrónica universal (Web, Android, iOS, Windows)
  Future<void> _pickAndImportCsv(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
      withData: true, // CRÍTICO PARA WEB: Extrae el archivo a la memoria RAM
    );

    // Verificamos que tengamos los bytes crudos
    if (result != null && result.files.single.bytes != null) {
      final bytes = result.files.single.bytes!;
      // Disparamos el pulso eléctrico de bytes al BLoC
      if (context.mounted) {
        context.read<HarvestBloc>().add(ImportCsvEvent(bytes));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocProvider(
      // Inyectamos el BLoC y mandamos el pulso de arranque
      create: (_) => sl<HarvestBloc>()..add(LoadHarvestsEvent()),
      child: Scaffold(
        backgroundColor: colorScheme.surfaceVariant.withValues(alpha: 0.3),
        appBar: AppBar(
          title: const Text(
            'Registro de Cosechas',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          actions: [
            // ==========================================
            // NUEVO BOTÓN: DESCARGAR EXCEL / CSV
            // ==========================================
            BlocBuilder<HarvestBloc, HarvestState>(
              builder: (context, state) {
                return IconButton(
                  icon: const Icon(Icons.table_view),
                  tooltip: 'Descargar Tabla (Excel/CSV)',
                  onPressed: state is HarvestLoaded && state.harvests.isNotEmpty
                      ? () =>
                            context.read<HarvestBloc>().add(ExportToCsvEvent())
                      : null,
                );
              },
            ),
            // BOTÓN DEL PDF (Preparado para el siguiente motor)
            BlocBuilder<HarvestBloc, HarvestState>(
              builder: (context, state) {
                return IconButton(
                  icon: const Icon(Icons.picture_as_pdf),
                  tooltip: 'Exportar Reporte PDF',
                  onPressed: state is HarvestLoaded && state.harvests.isNotEmpty
                      ? () => context.read<HarvestBloc>().add(ExportPdfEvent())
                      : null, // Se apaga si no hay datos
                );
              },
            ),
          ],
        ),

        // BlocConsumer: Escucha para mostrar SnackBars y reconstruye la UI
        body: BlocConsumer<HarvestBloc, HarvestState>(
          listener: (context, state) {
            if (state is HarvestError) {
              // Compuerta lógica: Si el error es un mensaje de éxito, lo pintamos verde
              final isSuccess = state.message.contains('✅');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isSuccess ? state.message : '❌ ${state.message}',
                  ),
                  backgroundColor: isSuccess ? Colors.green : Colors.red,
                ),
              );
            }
            if (state is HarvestLoaded) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✅ Datos sincronizados con Aquaspot Cloud.'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
          builder: (context, state) {
            // PANTALLA DE CARGA
            if (state is HarvestLoading) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            }

            // PANTALLA DE DATOS CARGADOS
            if (state is HarvestLoaded) {
              if (state.harvests.isEmpty) {
                return const Center(
                  child: Text(
                    'No hay reportes de cosecha. Importa un CSV de la máquina.',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                );
              }

              // LA TABLA INDUSTRIAL PAGINADA
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ENVOLTURIO CRÍTICO: Scroll Horizontal para que entren las 14 columnas sin crashear
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      // Ancho mínimo forzado para que la tabla respire en web
                      width: 1500,
                      child: PaginatedDataTable(
                        header: const Text(
                          'Historial de Operaciones',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        rowsPerPage: 10,
                        columnSpacing: 20,
                        showCheckboxColumn: false,
                        // AQUÍ ESTÁN LAS 14 COLUMNAS EXACTAS
                        columns: const [
                          DataColumn(label: Text('MÁQUINA')),
                          DataColumn(label: Text('OPERADOR')),
                          DataColumn(label: Text('CAMARONERA')),
                          DataColumn(label: Text('ID COS.')),
                          DataColumn(
                            label: Text(
                              'PISCINA',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(label: Text('ÁREA (ha)')),
                          DataColumn(
                            label: Text(
                              'GRAMAJE (g)',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          DataColumn(label: Text('HUMEDAD (%)')),
                          DataColumn(label: Text('TRABAJADORES')),
                          DataColumn(label: Text('ARREGLO')),
                          DataColumn(label: Text('BÁSCULA CAL.')),
                          DataColumn(label: Text('TIEMPO')),
                          DataColumn(label: Text('VOLCADAS')),
                          DataColumn(label: Text('TINAS')),
                          DataColumn(
                            label: Text(
                              'PESO TOTAL (lb)',
                              style: TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                        source: _HarvestDataSource(state.harvests),
                      ),
                    ),
                  ),
                ],
              );
            }

            // PANTALLA DE ERROR O INICIAL
            return const Center(child: Text('Esperando telemetría...'));
          },
        ),

        // EL BOTÓN DE IMPORTACIÓN MASIVA
        floatingActionButton: Builder(
          builder: (context) {
            return FloatingActionButton.extended(
              onPressed: () => _pickAndImportCsv(context),
              icon: const Icon(Icons.upload_file),
              label: const Text('Importar CSV'),
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
            );
          },
        ),
      ),
    );
  }
}

// =============================================================================
// MOTOR VISUAL DE LA TABLA (DataTableSource)
// =============================================================================
class _HarvestDataSource extends DataTableSource {
  final List<HarvestEntity> _data;

  _HarvestDataSource(this._data);

  @override
  DataRow? getRow(int index) {
    if (index >= _data.length) return null;
    final harvest = _data[index];

    // AQUÍ ESTÁN LAS 14 CELDAS EXACTAS CONECTADAS A LAS COLUMNAS
    return DataRow(
      cells: [
        DataCell(Text(harvest.serieMaquina)),
        DataCell(Text(harvest.operador)),
        DataCell(Text(harvest.camaronera)),
        DataCell(Text(harvest.idCosecha.toString())),
        DataCell(Text('P-${harvest.idPiscina}')),
        DataCell(Text(harvest.areaPiscina.toString())),
        DataCell(Text(harvest.gramajeCamaron.toString())),
        DataCell(Text(harvest.humedad.toString())),
        DataCell(Text(harvest.trabajadores.toString())),
        DataCell(Text(harvest.arreglo.toString())),
        // Pintamos de verde si está calibrada, rojo si no
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: harvest.basculaCalibrada
                  ? Colors.green.withValues(alpha: 0.2)
                  : Colors.red.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              harvest.basculaCalibrada ? 'SÍ' : 'NO',
              style: TextStyle(
                color: harvest.basculaCalibrada
                    ? Colors.green[800]
                    : Colors.red[800],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        DataCell(Text(harvest.tiempoCosecha)),
        DataCell(Text(harvest.totalVolcadas.toString())),
        DataCell(Text(harvest.totalTinas.toString())),
        DataCell(
          Text(
            harvest.totalPeso.toStringAsFixed(2),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blueAccent,
            ),
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => _data.length;

  @override
  int get selectedRowCount => 0;
}
