import 'package:equatable/equatable.dart';
import '../../domain/entities/harvest_entity.dart';

abstract class HarvestState extends Equatable {
  const HarvestState();

  @override
  List<Object?> get props => [];
}

class HarvestSuccessMessage extends HarvestState {
  final String message;
  const HarvestSuccessMessage(this.message);

  @override
  List<Object?> get props => [message];
}

class HarvestInitial extends HarvestState {}

class HarvestLoading extends HarvestState {
  final double progress;
  final String message;

  const HarvestLoading({this.progress = 0.0, this.message = 'Procesando...'});

  @override
  List<Object?> get props => [progress, message];
}

// =========================================================================
// REGISTRO DE DATOS: Ahora con soporte para filtrado en memoria
// =========================================================================
class HarvestLoaded extends HarvestState {
  // La "Verdad Absoluta": Todos los datos traídos de la nube/caché
  final List<HarvestEntity> harvests;

  // La "Vista Actual": Lo que el buscador permite ver
  final List<HarvestEntity> filteredHarvests;

  const HarvestLoaded({
    required this.harvests,
    List<HarvestEntity>? filteredHarvests,
  }) : filteredHarvests =
           filteredHarvests ?? harvests; // Si no hay filtro, mostramos todo

  @override
  // Agregamos ambos a los props para que el BlocBuilder detecte el cambio de filtro
  List<Object?> get props => [harvests, filteredHarvests];
}

class HarvestError extends HarvestState {
  final String message;
  const HarvestError(this.message);

  @override
  List<Object?> get props => [message];
}
