import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_harvests_usecase.dart';
import '../../domain/usecases/import_csv_usecase.dart';
import '../../domain/usecases/export_csv_usecase.dart';
import 'harvest_event.dart';
import 'harvest_state.dart';

class HarvestBloc extends Bloc<HarvestEvent, HarvestState> {
  final ImportCsvUseCase importCsv;
  final GetHarvestsUseCase getHarvests;
  final ExportCsvUseCase exportCsvUseCase;

  HarvestBloc({
    required this.importCsv,
    required this.getHarvests,
    required this.exportCsvUseCase,
  }) : super(HarvestInitial()) {
    on<LoadHarvestsEvent>(_onLoadHarvests);
    on<ImportCsvEvent>(_onImportCsv);
    on<UpdateUploadProgressEvent>(_onUpdateProgress);
    on<SearchHarvestsEvent>(_onSearchHarvests);
    on<ExportToCsvEvent>(_onExportToCsv);
  }

  void _onSearchHarvests(
    SearchHarvestsEvent event,
    Emitter<HarvestState> emit,
  ) {
    if (state is HarvestLoaded) {
      final currentState = state as HarvestLoaded;

      // Normalizamos la búsqueda: "2025-04" o "2025.04" -> "2025/04"
      final query = event.query
          .toLowerCase()
          .trim()
          .replaceAll('-', '/')
          .replaceAll('.', '/');

      if (query.isEmpty) {
        emit(
          HarvestLoaded(
            harvests: currentState.harvests,
            filteredHarvests: currentState.harvests,
          ),
        );
        return;
      }

      final filtered = currentState.harvests.where((h) {
        // 1. Campos de texto
        final machine = h.serieMaquina.toLowerCase();
        final farm = h.camaronera.toLowerCase();
        final operator = h.operador.toLowerCase();
        final id = h.idCosecha.toString();

        // 2. Lógica de Fecha (Soporta YYYY/MM/DD, DD/MM/YYYY, YYYY/MM)
        final rawDate = h.tiempoCosecha.split(' ')[0]; // "18.04.2025"
        final parts = rawDate.split('.'); // ["18", "04", "2025"]

        bool matchFecha = false;
        if (parts.length == 3) {
          final d = parts[0];
          final m = parts[1];
          final y = parts[2];
          final formats = [
            "$y/$m/$d", // 2025/04/18
            "$d/$m/$y", // 18/04/2025
            "$y/$m", // 2025/04
            "$m/$y", // 04/2025
            y, // 2025
          ];
          matchFecha = formats.any((f) => f.contains(query));
        }

        return machine.contains(query) ||
            farm.contains(query) ||
            operator.contains(query) ||
            id.contains(query) ||
            matchFecha;
      }).toList();

      emit(
        HarvestLoaded(
          harvests: currentState.harvests,
          filteredHarvests: filtered,
        ),
      );
    }
  }

  // ... (Mantén _onLoadHarvests, _onImportCsv, _onUpdateProgress e _onExportToCsv igual que antes)
  Future<void> _onLoadHarvests(
    LoadHarvestsEvent event,
    Emitter<HarvestState> emit,
  ) async {
    emit(const HarvestLoading(message: "Cargando telemetría..."));
    try {
      final harvests = await getHarvests(forceRefresh: event.forceRefresh);
      emit(HarvestLoaded(harvests: harvests));
    } catch (e) {
      emit(HarvestError(e.toString()));
    }
  }

  Future<void> _onImportCsv(
    ImportCsvEvent event,
    Emitter<HarvestState> emit,
  ) async {
    emit(
      const HarvestLoading(progress: 0.0, message: "Sincronizando datos..."),
    );
    try {
      await importCsv(
        event.bytes,
        onProgress: (p) => add(UpdateUploadProgressEvent(p)),
      );
      add(const LoadHarvestsEvent(forceRefresh: true));
    } catch (e) {
      emit(HarvestError(e.toString()));
    }
  }

  void _onUpdateProgress(
    UpdateUploadProgressEvent event,
    Emitter<HarvestState> emit,
  ) {
    emit(
      HarvestLoading(
        progress: event.progress,
        message: "Procesando: ${(event.progress * 100).toInt()}%",
      ),
    );
  }

  Future<void> _onExportToCsv(
    ExportToCsvEvent event,
    Emitter<HarvestState> emit,
  ) async {
    if (state is HarvestLoaded) {
      final s = state as HarvestLoaded;
      try {
        await exportCsvUseCase(s.filteredHarvests);
        emit(const HarvestSuccessMessage("✅ CSV exportado con éxito."));
        emit(
          HarvestLoaded(
            harvests: s.harvests,
            filteredHarvests: s.filteredHarvests,
          ),
        );
      } catch (e) {
        emit(HarvestError(e.toString()));
      }
    }
  }
}
