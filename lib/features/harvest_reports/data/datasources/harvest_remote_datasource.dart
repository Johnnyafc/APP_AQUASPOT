import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/harvest_model.dart';

abstract class HarvestRemoteDataSource {
  Future<void> saveHarvestBatch(List<HarvestModel> harvests);
  Future<List<HarvestModel>> getAllHarvests();
}

class HarvestRemoteDataSourceImpl implements HarvestRemoteDataSource {
  final FirebaseFirestore firestore;

  // Inyectamos Firebase por el constructor
  HarvestRemoteDataSourceImpl({required this.firestore});

  @override
  Future<void> saveHarvestBatch(List<HarvestModel> harvests) async {
    if (harvests.isEmpty) return;

    // Mecanismo de seguridad industrial: Firestore solo aguanta 500 operaciones por batch.
    // Partimos el arreglo en pedazos de 490 para no forzar la máquina.
    const int batchSize = 490;

    try {
      for (int i = 0; i < harvests.length; i += batchSize) {
        final batch = firestore.batch();

        // Calculamos hasta dónde cortar el arreglo
        final end = (i + batchSize < harvests.length)
            ? i + batchSize
            : harvests.length;
        final currentChunk = harvests.sublist(i, end);

        for (var harvest in currentChunk) {
          // ===============================================================
          // LA CURA CONTRA DUPLICADOS: Clave Primaria Compuesta (Idempotencia)
          // Limpiamos los espacios de la máquina (AQ - 08 -> AQ-08) y le pegamos el ID
          // Ejemplo: "AQ-08_4"
          // ===============================================================
          final cleanMachineName = harvest.serieMaquina.replaceAll(' ', '');
          final String deterministicId =
              '${cleanMachineName}_${harvest.idCosecha}';

          // Apuntamos a ese ID específico en la colección 'cosechas_aquaspot'
          final docRef = firestore
              .collection('cosechas_aquaspot')
              .doc(deterministicId);

          // Usamos SetOptions(merge: true) para UPSERT (Actualizar o Insertar)
          batch.set(docRef, harvest.toJson(), SetOptions(merge: true));
        }

        // Ejecutamos el disparo de datos a la nube
        await batch.commit();
      }
    } catch (e) {
      throw Exception('Error al inyectar datos a Firebase: $e');
    }
  }

  @override
  Future<List<HarvestModel>> getAllHarvests() async {
    try {
      // Pedimos todas las cosechas, ordenadas de la más reciente a la más vieja
      final querySnapshot = await firestore
          .collection('cosechas_aquaspot')
          .orderBy('fechaProcesamiento', descending: true)
          .get();

      // Convertimos los JSON crudos de Firebase a nuestros Modelos limpios
      return querySnapshot.docs
          .map((doc) => HarvestModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Error al descargar el historial de Firebase: $e');
    }
  }
}
