import 'package:equatable/equatable.dart';
import '../../domain/entities/harvest_entity.dart';

abstract class HarvestState extends Equatable {
  const HarvestState();

  @override
  List<Object?> get props => [];
}

class HarvestInitial extends HarvestState {}

// LED Parpadeando: El sistema está trabajando (le pasamos un mensaje dinámico)
class HarvestLoading extends HarvestState {
  final String message;
  const HarvestLoading(this.message);

  @override
  List<Object?> get props => [message];
}

// LED Verde: Los datos están listos para mostrarse en la tabla
class HarvestLoaded extends HarvestState {
  final List<HarvestEntity> harvests;

  const HarvestLoaded(this.harvests);

  @override
  List<Object?> get props => [harvests];
}

// LED Rojo: Fallo en el motor, el CSV o la conexión
class HarvestError extends HarvestState {
  final String message;

  const HarvestError(this.message);

  @override
  List<Object?> get props => [message];
}
