import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/harvest_model.dart';
import '../datasources/harvest_remote_datasource.dart';

class HarvestRemoteDataSourceImpl implements HarvestRemoteDataSource {
  final FirebaseFirestore firestore;

  HarvestRemoteDataSourceImpl({required this.firestore});

  @override
  Future<void> saveHarvestBatch(
    List<HarvestModel> harvests, {
    void Function(double)? onProgress,
  }) async {
    if (harvests.isEmpty) return;

    try {
      // 1. FILTRO DE EFICIENCIA (Ahorro de escrituras en Firebase Blaze)
      final String machineName = harvests.first.serieMaquina;
      final lastUploadQuery = await firestore
          .collection('cosechas_aquaspot')
          .where('serieMaquina', isEqualTo: machineName)
          .orderBy('idCosecha', descending: true)
          .limit(1)
          .get();

      int lastIdInCloud = -1;
      if (lastUploadQuery.docs.isNotEmpty) {
        lastIdInCloud = lastUploadQuery.docs.first.get('idCosecha') as int;
      }

      final pendingData = harvests
          .where((h) => h.idCosecha >= lastIdInCloud)
          .toList();

      if (pendingData.isEmpty) {
        debugPrint('ℹ️ Sincronización saltada: Los datos ya están en la nube.');
        if (onProgress != null) onProgress(1.0);
        return;
      }

      // 2. MOTOR DE INYECCIÓN POR LOTES (Batching de 450 operaciones)
      const int batchSize = 450;
      int totalSent = 0;

      for (int i = 0; i < pendingData.length; i += batchSize) {
        final batch = firestore.batch();

        final end = (i + batchSize < pendingData.length)
            ? i + batchSize
            : pendingData.length;

        final currentChunk = pendingData.sublist(i, end);

        for (var harvest in currentChunk) {
          final cleanMachine = harvest.serieMaquina.replaceAll(' ', '');
          final String uniqueId =
              '${cleanMachine}_C${harvest.idCosecha}_T${harvest.totalTinas}_V${harvest.totalVolcadas}';

          final docRef = firestore
              .collection('cosechas_aquaspot')
              .doc(uniqueId);

          batch.set(docRef, harvest.toJson(), SetOptions(merge: true));
        }

        await batch.commit();

        // 3. TRANSMISIÓN DE TELEMETRÍA (El porcentaje de carga)
        totalSent += currentChunk.length;
        if (onProgress != null) {
          onProgress(totalSent / pendingData.length);
        }
      }
    } catch (e) {
      throw Exception('Falla crítica en el bus de datos remoto: $e');
    }
  }

  @override
  Future<List<HarvestModel>> getAllHarvests({bool forceRefresh = false}) async {
    try {
      QuerySnapshot querySnapshot;

      if (forceRefresh) {
        // MODO NUBE: Descarga forzada para obtener los datos recién subidos
        debugPrint('🌐 Descargando telemetría desde Firebase...');
        querySnapshot = await firestore
            .collection('cosechas_aquaspot')
            .orderBy(
              'idCosecha',
              descending: true,
            ) // Consistente con el índice creado
            .get(const GetOptions(source: Source.serverAndCache));
      } else {
        // MODO OFFLINE: Busca primero en el disco sólido del dispositivo
        try {
          debugPrint('📱 Leyendo telemetría desde la Caché Local...');
          querySnapshot = await firestore
              .collection('cosechas_aquaspot')
              .orderBy('idCosecha', descending: true)
              .get(const GetOptions(source: Source.cache));

          // Si es la primera vez que abre la app, la caché estará vacía, va al servidor
          if (querySnapshot.docs.isEmpty) {
            debugPrint(
              '⚠️ Caché vacía. Obteniendo datos iniciales de la nube...',
            );
            querySnapshot = await firestore
                .collection('cosechas_aquaspot')
                .orderBy('idCosecha', descending: true)
                .get(const GetOptions(source: Source.serverAndCache));
          }
        } catch (_) {
          // Fallback de seguridad
          querySnapshot = await firestore
              .collection('cosechas_aquaspot')
              .orderBy('idCosecha', descending: true)
              .get(const GetOptions(source: Source.serverAndCache));
        }
      }

      return querySnapshot.docs
          .map(
            (doc) => HarvestModel.fromJson(doc.data() as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      throw Exception('Error al descargar telemetría: $e');
    }
  }
}
