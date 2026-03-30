import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/config/firebase_options_prod.dart';
import 'injection_container.dart' as di;
import 'features/auth/presentation/pages/login_page.dart';
import 'core/routing/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Inicializamos Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 2. ENERGIZAMOS EL TABLERO DE INYECCIÓN
  await di.init();

  runApp(const AquaspotApp());
}

// 3. LA CLASE PRINCIPAL DE LA APP
class AquaspotApp extends StatelessWidget {
  const AquaspotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      // ¡Ojo! Ahora es .router
      title: 'Aquaspot Producción',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      routerConfig: appRouter, // Conectamos las canaletas aquí
    );
  }
}
