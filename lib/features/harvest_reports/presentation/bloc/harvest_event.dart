import 'dart:typed_data';
import 'package:equatable/equatable.dart';

abstract class HarvestEvent extends Equatable {
  const HarvestEvent();
  @override
  List<Object?> get props => [];
}

class LoadHarvestsEvent extends HarvestEvent {
  final bool forceRefresh;
  const LoadHarvestsEvent({this.forceRefresh = false});
  @override
  List<Object?> get props => [forceRefresh];
}

class SearchHarvestsEvent extends HarvestEvent {
  final String query;
  const SearchHarvestsEvent(this.query);
  @override
  List<Object?> get props => [query];
}

class ImportCsvEvent extends HarvestEvent {
  final Uint8List bytes;
  const ImportCsvEvent(this.bytes);
  @override
  List<Object?> get props => [bytes];
}

class UpdateUploadProgressEvent extends HarvestEvent {
  final double progress;
  const UpdateUploadProgressEvent(this.progress);
  @override
  List<Object?> get props => [progress];
}

class ExportToCsvEvent extends HarvestEvent {}

class ExportPdfEvent extends HarvestEvent {}
