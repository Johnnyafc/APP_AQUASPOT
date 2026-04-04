import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <-- AGREGADO: Para poder destruir la sesión real

// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../../auth/presentation/bloc/auth_bloc.dart';
// import '../../auth/presentation/bloc/auth_event.dart';

class HomeShellPage extends StatelessWidget {
  const HomeShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Nuestra lista maestra de módulos
    final List<Map<String, dynamic>> modulos = [
      {
        'titulo': 'Cosechas',
        'subtitulo': 'Reportes y Excel',
        'icono': Icons.scale_outlined, // Icono de balanza/peso
        'color': Colors.blueAccent,
        'ruta': '/cosechas', // Ruta futura
      },
      {
        'titulo': 'Monitoreo de Cosechadoras',
        'subtitulo': 'Telemetría IoT en vivo',
        'icono': Icons.sensors_outlined, // Icono de sensores/IoT
        'color': Colors.teal,
        'ruta': '/monitoreo',
      },
      {
        'titulo': 'Servicio Técnico',
        'subtitulo': 'Mantenimiento y fallos',
        'icono':
            Icons.engineering_outlined, // Icono de mecatrónica/mantenimiento
        'color': Colors.orangeAccent,
        'ruta': '/mantenimiento',
      },
    ];

    return Scaffold(
      backgroundColor: colorScheme.surfaceVariant.withOpacity(
        0.3,
      ), // Fondo ligeramente gris para resaltar las tarjetas
      appBar: AppBar(
        title: const Text(
          'Centro de Mando Aquaspot',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar Sesión',
            // --- CORRECCIÓN DEL LOGOUT AQUÍ ---
            onPressed: () async {
              // 1. Matamos la sesión en el backend de Firebase
              await FirebaseAuth.instance.signOut();

              // 2. Verificamos que el widget siga activo en pantalla
              if (context.mounted) {
                // 3. Expulsamos al usuario al login y destruimos el historial de navegación
                context.go('/login');
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER DE BIENVENIDA
              const Padding(
                padding: EdgeInsets.only(bottom: 24.0, top: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Resumen Operativo',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Seleccione un módulo para continuar',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              ),

              // GRID RESPONSIVO (LA MAGIA DE LA ARQUITECTURA VISUAL)
              Expanded(
                child: GridView.builder(
                  // MaxCrossAxisExtent: Define el ancho máximo de la tarjeta.
                  // Si la pantalla es ancha (Tablet), pone 3 o 4 columnas. Si es celular, pone 2.
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio:
                        0.85, // Relación de aspecto (más alto que ancho)
                  ),
                  itemCount: modulos.length,
                  itemBuilder: (context, index) {
                    final modulo = modulos[index];
                    return _ModuloCard(
                      titulo: modulo['titulo'],
                      subtitulo: modulo['subtitulo'],
                      icono: modulo['icono'],
                      color: modulo['color'],
                      onTap: () {
                        context.push(modulo['ruta']);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// WIDGET PERSONALIZADO PARA LAS TARJETAS (CLEAN CODE)
class _ModuloCard extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final IconData icono;
  final Color color;
  final VoidCallback onTap;

  const _ModuloCard({
    required this.titulo,
    required this.subtitulo,
    required this.icono,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: color.withOpacity(0.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip
          .antiAlias, // Para que el efecto ripple (onda) no se salga de las esquinas
      child: InkWell(
        onTap: onTap,
        splashColor: color.withOpacity(0.2), // Color de la onda al tocar
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icono con fondo circular suave
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icono, size: 48, color: color),
              ),
              const Spacer(),

              // Textos
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  height: 1.2, // Interlineado
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitulo,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
