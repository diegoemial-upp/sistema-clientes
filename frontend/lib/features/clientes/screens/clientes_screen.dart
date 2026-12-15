
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../configuracion/screens/configuracion_screen.dart';

class ClientesScreen extends StatefulWidget {
  final String nombrePrivada;

  const ClientesScreen({
    super.key,
    this.nombrePrivada = 'Privada',
  });

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  bool isRecording = false;
  int seconds = 0;
  Timer? timer;

  // Iniciar o detener el temporizador
  void toggleRecording() {
    if (isRecording) {
      timer?.cancel();

      setState(() {
        isRecording = false;
      });
    } else {
      setState(() {
        isRecording = true;
        seconds = 0;
      });

      timer = Timer.periodic(
        const Duration(seconds: 1),
        (_) {
          if (mounted) {
            setState(() {
              seconds++;
            });
          }
        },
      );
    }
  }

  // Formato HH:MM:SS
  String get formattedTime {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${secs.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // =================================
            // BARRA SUPERIOR
            // =================================
            Container(
              height: 68,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
              ),
              color: const Color(0xFF0A1928),
              child: Row(
                children: [
                  // Espacio reservado para el logo PNG
                  const SizedBox(
                    width: 90,
                    height: 45,
                  ),

                  const SizedBox(width: 12),

                  // Separador
                  Container(
                    width: 1,
                    height: 30,
                    color: const Color(0xFF526477),
                  ),

                  const SizedBox(width: 12),

                  // Nombre dinámico de la privada
                  Expanded(
                    child: Text(
                      widget.nombrePrivada,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),

                  // Configuración
                  IconButton(
                    onPressed: () {
                    Navigator.push(
                    context,
                    MaterialPageRoute(
                   builder: (context) => const ConfiguracionScreen(),
                    ),
                   );
                    },
                    icon: const Icon(
                      Icons.settings_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFF1B2D40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // =================================
            // CONTENIDO PRINCIPAL
            // =================================
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final buttonSize =
                      (constraints.maxWidth * 0.62)
                          .clamp(180.0, 250.0);

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 42),

                        // Nombre de la persona
                        const Text(
                          'Nombre de la persona',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF292929),
                          ),
                        ),

                        const Spacer(),

                        // =================================
                        // BOTÓN ROJO SIN ICONOS
                        // =================================
                        GestureDetector(
                          onTap: toggleRecording,
                          child: AnimatedContainer(
                            duration: const Duration(
                              milliseconds: 250,
                            ),
                            width: buttonSize,
                            height: buttonSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFFCE9E7),
                              border: Border.all(
                                color: const Color(0xFF292929),
                                width: 2.5,
                              ),
                            ),
                            padding: const EdgeInsets.all(9),
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFE53935),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 4,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const Spacer(),

                        // =================================
                        // TEMPORIZADOR
                        // =================================
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.black38,
                            ),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            formattedTime,
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 3,
                              color: Color(0xFF292929),
                            ),
                          ),
                        ),

                        const Spacer(),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
