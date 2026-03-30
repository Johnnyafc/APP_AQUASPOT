import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/home/presentation/pages/home_shell_page.dart';
// 1. IMPORTAMOS LA NUEVA PANTALLA
import '../../features/harvest_reports/presentation/pages/harvest_page.dart';

final appRouter = GoRouter(
  initialLocation: '/login', // Arranca en el login
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/home', builder: (context, state) => const HomeShellPage()),
    // 2. CREAMOS LA NUEVA CANALETA PARA COSECHAS
    GoRoute(
      path: '/cosechas',
      builder: (context, state) => const HarvestPage(),
    ),
  ],
);
