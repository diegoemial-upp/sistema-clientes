
import 'package:material_ui/material_ui.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import 'features/configuracion/screens/configuracion_inicial_screen.dart';
import 'features/clientes/screens/clientes_screen.dart';
import 'services/configuracion_service.dart';

import 'services/grabacion_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterForegroundTask.initCommunicationPort();

  GrabacionService.inicializarServicio();

  FlutterForegroundTask.addTaskDataCallback(
    GrabacionService.procesarDatosTarea,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sistema de Clientes',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE53935),
        ),
      ),
      home: const InicioApp(),
    );
  }
}

class InicioApp extends StatefulWidget {
  const InicioApp({super.key});

  @override
  State<InicioApp> createState() => _InicioAppState();
}

class _InicioAppState extends State<InicioApp> {
  late final Future<Widget> _pantallaInicial =
      _cargarPantallaInicial();

  Future<Widget> _cargarPantallaInicial() async {
    final completa =
        await ConfiguracionService.configuracionCompleta();

    if (!completa) {
      return const ConfiguracionInicialScreen();
    }

    final privada =
        await ConfiguracionService.obtenerDato('privada');

    return ClientesScreen(
      nombrePrivada: privada?.trim().isNotEmpty == true
          ? privada!
          : 'Privada',
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _pantallaInicial,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text(
                'No se pudo cargar la configuración. '
                'Cierra y vuelve a abrir la aplicación.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return snapshot.data ??
            const ConfiguracionInicialScreen();
      },
    );
  }
}
