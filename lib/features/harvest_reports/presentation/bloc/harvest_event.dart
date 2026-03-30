import 'dart:typed_data'; // La librería universal de bytes
import 'package:equatable/equatable.dart';

abstract class HarvestEvent extends Equatable {
  const HarvestEvent();

  @override
  List<Object?> get props => [];
}

class LoadHarvestsEvent extends HarvestEvent {}

// El nuevo evento universal
class ImportCsvEvent extends HarvestEvent {
  final Uint8List bytes; // Energía cruda

  const ImportCsvEvent(this.bytes);

  @override
  List<Object?> get props => [bytes];
}

class ExportPdfEvent extends HarvestEvent {}

class ExportToCsvEvent extends HarvestEvent {}
