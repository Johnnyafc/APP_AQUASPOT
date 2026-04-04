import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <-- 1. IMPORTAMOS FIREBASE AUTH

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/home/presentation/pages/home_shell_page.dart';
import '../../features/harvest_reports/presentation/pages/harvest_page.dart';

final appRouter = GoRouter(
  initialLocation: '/login',

  // ===========================================================================
  // 2. EL GUARDIA DE SEGURIDAD (Intercepta TODA navegación)
  // ===========================================================================
  redirect: (context, state) {
    // Verificamos si hay un token de sesión guardado en el navegador
    final isLoggedIn = FirebaseAuth.instance.currentUser != null;

    // Verificamos a qué URL intentan entrar
    final isGoingToLogin = state.matchedLocation == '/login';

    // REGLA 1: No está logueado y quiere entrar a cualquier lado que no sea el login
    if (!isLoggedIn && !isGoingToLogin) {
      return '/login'; // Patada de regreso al login
    }

    // REGLA 2: Ya está logueado pero escribió "/login" en la URL por error o curiosidad
    if (isLoggedIn && isGoingToLogin) {
      return '/home'; // Lo mandamos directo a su panel
    }

    // REGLA 3: Está logueado y va a una ruta válida (/home, /cosechas, etc.)
    return null; // Null significa: "Todo en orden, déjalo pasar"
  },

  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/home', builder: (context, state) => const HomeShellPage()),
    GoRoute(
      path: '/cosechas',
      builder: (context, state) => const HarvestPage(),
    ),
  ],
);
