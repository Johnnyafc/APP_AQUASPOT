import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_harvests_usecase.dart';
import '../../domain/usecases/import_csv_usecase.dart';
import '../../domain/usecases/export_pdf_usecase.dart';
import '../../domain/usecases/export_csv_usecase.dart'; // <-- LA NUEVA LIBRERÍA
import 'harvest_event.dart';
import 'harvest_state.dart';

class HarvestBloc extends Bloc<HarvestEvent, HarvestState> {
  final ImportCsvUseCase importCsv;
  final GetHarvestsUseCase getHarvests;
  final ExportPdfUseCase exportPdf;
  final ExportCsvUseCase exportCsvUseCase; // <-- EL NUEVO CONTACTOR

  HarvestBloc({
    required this.importCsv,
    required this.getHarvests,
    required this.exportPdf,
    required this.exportCsvUseCase, // <-- OBLIGAMOS A INYECTARLO
  }) : super(HarvestInitial()) {
    on<LoadHarvestsEvent>(_onLoadHarvests);
    on<ImportCsvEvent>(_onImportCsv);
    on<ExportPdfEvent>(_onExportPdf);
    on<ExportToCsvEvent>(_onExportToCsv); // <-- ESCUCHAMOS EL BOTÓN DE EXCEL
  }

  Future<void> _onLoadHarvests(
    LoadHarvestsEvent event,
    Emitter<HarvestState> emit,
  ) async {
    // Encendemos la luz amarilla de carga
    emit(const HarvestLoading("Descargando telemetría de cosechas..."));
    try {
      // Disparamos el motor de descarga
      final harvests = await getHarvests();
      // Encendemos la luz verde con la lista de datos
      emit(HarvestLoaded(harvests));
    } catch (e) {
      emit(HarvestError(e.toString()));
    }
  }

  Future<void> _onImportCsv(
    ImportCsvEvent event,
    Emitter<HarvestState> emit,
  ) async {
    emit(const HarvestLoading("Triturando archivo e inyectando a Firebase..."));
    try {
      // Disparamos el motor de inyección pesada
      final harvests = await importCsv(event.bytes);
      // Al terminar, la tabla se actualiza sola con los nuevos datos
      emit(HarvestLoaded(harvests));
    } catch (e) {
      emit(HarvestError(e.toString()));
    }
  }

  Future<void> _onExportPdf(
    ExportPdfEvent event,
    Emitter<HarvestState> emit,
  ) async {
    // Aquí implementaremos el motor del PDF más adelante.
    emit(const HarvestError("El generador de PDF está en mantenimiento."));
  }

  // ==========================================================
  // NUEVO MOTOR: EXPORTACIÓN A EXCEL (CSV UNIVERSAL)
  // ==========================================================
  Future<void> _onExportToCsv(
    ExportToCsvEvent event,
    Emitter<HarvestState> emit,
  ) async {
    // Solo podemos exportar si hay datos cargados en la memoria
    if (state is HarvestLoaded) {
      final currentHarvests = (state as HarvestLoaded).harvests;
      try {
        await exportCsvUseCase(currentHarvests);
        // Usamos el estado de Error para mandar un mensaje verde rápido al SnackBar
        // y luego regresamos al estado Loaded para que la tabla no desaparezca
        emit(const HarvestError("✅ Archivo descargado con éxito."));
        emit(HarvestLoaded(currentHarvests));
      } catch (e) {
        emit(HarvestError("Error al exportar tabla: $e"));
        emit(HarvestLoaded(currentHarvests));
      }
    }
  }
}
