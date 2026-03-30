import 'package:equatable/equatable.dart';

class OperatorEntity extends Equatable {
  final String id;
  final String email;
  // A futuro aquí meteremos el rol (ej: 'supervisor', 'tecnico_iot')

  const OperatorEntity({required this.id, required this.email});

  @override
  List<Object?> get props => [id, email];
}
