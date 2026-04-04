import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import '../entities/harvest_entity.dart';
import '../repositories/harvest_repository.dart';

class ImportCsvUseCase {
  final HarvestRepository repository;

  ImportCsvUseCase(this.repository);

  // 1. ABRIMOS EL PUERTO: Aceptamos la señal analógica onProgress
  Future<List<HarvestEntity>> call(
    Uint8List bytes, {
    void Function(double)? onProgress,
  }) async {
    // Procesamiento pesado en un hilo secundario (Isolate)
    final List<HarvestEntity> parsedHarvests = await compute(
      _parseFrankensteinInIsolate,
      bytes,
    );

    if (parsedHarvests.isEmpty) {
      throw Exception(
        "El motor de parsing no detectó datos válidos. Verifique el formato del CSV.",
      );
    }

    // 2. CABLEADO CRÍTICO: Pasamos la señal al Repositorio
    await repository.saveMultipleHarvestsToCloud(
      parsedHarvests,
      onProgress: onProgress,
    );

    return parsedHarvests;
  }
}

// =============================================================================
// EL PROCESADOR (ISOLATE)
// =============================================================================
List<HarvestEntity> _parseFrankensteinInIsolate(Uint8List bytes) {
  // Decodificación con tolerancia a malformaciones (caracteres especiales de PLC)
  final String content = utf8.decode(bytes, allowMalformed: true);
  final List<String> lines = content.split(RegExp(r'\r?\n'));

  List<HarvestEntity> results = [];

  // masterInfo: Actúa como el registro de estado del PLC (persiste entre líneas)
  Map<String, dynamic> masterInfo = {};
  String state = '';

  for (var line in lines) {
    final trimmedLine = line.trim();
    if (trimmedLine.isEmpty) continue;

    // El separador estándar de tus máquinas es ';'
    final parts = trimmedLine.split(';');

    // --- DETECTOR DE CAMBIO DE ESTADO (Sensores Lógicos) ---
    if (line.contains('ID Maquina')) {
      state = 'MAESTRO';
      continue;
    } else if (line.contains('Tina') && line.contains('Peso volcada')) {
      state = 'DETALLE_VOLCADA';
      continue;
    } else if (line.contains('Total Volcadas')) {
      state = 'TOTALES';
      continue;
    }

    try {
      // ESTADO MAESTRO: Capturamos la configuración de la cosecha
      if (state == 'MAESTRO' && parts.length >= 14) {
        masterInfo['idCosecha'] = int.tryParse(parts[0]) ?? 0;
        masterInfo['serieMaquina'] = parts[2];
        masterInfo['camaronera'] = parts[3];
        masterInfo['operador'] = parts[4];
        masterInfo['humedad'] =
            double.tryParse(parts[8].replaceAll(',', '.')) ?? 0.0;
        masterInfo['idPiscina'] = int.tryParse(parts[9]) ?? 0;
        masterInfo['areaPiscina'] =
            double.tryParse(parts[10].replaceAll(',', '.')) ?? 0.0;
        masterInfo['gramajeCamaron'] =
            double.tryParse(parts[11].replaceAll(',', '.')) ?? 0.0;
        masterInfo['trabajadores'] = int.tryParse(parts[12]) ?? 0;
        masterInfo['basculaCalibrada'] = parts[13].toUpperCase().contains('SI');
      }
      // ESTADO DETALLE: Registro de telemetría REAL de cada volcada.
      // Modificado a parts.length >= 6 para poder leer la columna 5 con seguridad.
      else if (state == 'DETALLE_VOLCADA' && parts.length >= 6) {
        final int numTina = int.tryParse(parts[2]) ?? 0;
        final int numVolcada = int.tryParse(parts[3]) ?? 0;

        // CORRECCIÓN CRÍTICA: parts[5] es el peso real de la báscula. parts[4] es el SetPoint.
        final double pesoVolcada =
            double.tryParse(parts[5].replaceAll(',', '.')) ?? 0.0;

        // CORRECCIÓN DE TIEMPO: La fecha y hora exacta viene en parts[1]
        final String horaReal = parts[1];

        // Evitamos basura: solo agregamos si hay un número de volcada válido
        if (numVolcada > 0) {
          results.add(
            _createEntityFromMaster(
              masterInfo,
              tinas: numTina,
              volcadas: numVolcada,
              peso: pesoVolcada,
              tiempo: horaReal, // <-- Inyección del tiempo real aquí
            ),
          );
        }
      }
      // ESTADO TOTALES: El resumen final de la cosecha
      else if (state == 'TOTALES' && parts.length >= 6) {
        results.add(
          _createEntityFromMaster(
            masterInfo,
            tinas: int.tryParse(parts[3]) ?? 0,
            volcadas: int.tryParse(parts[2]) ?? 0,
            peso: double.tryParse(parts[4].replaceAll(',', '.')) ?? 0.0,
            tiempo: parts[5],
          ),
        );
      }
    } catch (e) {
      debugPrint('Error procesando línea: $e');
    }
  }
  return results;
}

/// Helper para no repetir código de creación de entidades
HarvestEntity _createEntityFromMaster(
  Map<String, dynamic> master, {
  required int tinas,
  required int volcadas,
  required double peso,
  required String tiempo,
}) {
  return HarvestEntity(
    serieMaquina: master['serieMaquina'] ?? 'AQ-08',
    operador: master['operador'] ?? 'Operador',
    camaronera: master['camaronera'] ?? 'N/A',
    idCosecha: master['idCosecha'] ?? 0,
    idPiscina: master['idPiscina'] ?? 0,
    areaPiscina: master['areaPiscina'] ?? 0.0,
    gramajeCamaron: master['gramajeCamaron'] ?? 0.0,
    humedad: master['humedad'] ?? 0.0,
    trabajadores: master['trabajadores'] ?? 0,
    arreglo: 0,
    basculaCalibrada: master['basculaCalibrada'] ?? false,
    tiempoCosecha: tiempo,
    totalPeso: peso,
    totalVolcadas: volcadas,
    totalTinas: tinas,
  );
}
