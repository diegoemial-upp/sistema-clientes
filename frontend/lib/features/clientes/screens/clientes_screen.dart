
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../configuracion/screens/configuracion_screen.dart';

class ClientesScreen extends StatefulWidget {
  final String nombrePrivada;
  final String nombrePersona;

  const ClientesScreen({
    super.key,
    this.nombrePrivada = 'Privada',
    this.nombrePersona = 'Nombre de la persona',
  });

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  bool isRecording = false;
  int seconds = 0;
  Timer? timer;

  // Por ahora simula el temporizador.
  // Todavía no inicia una grabación real de audio.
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
            // ENCABEZADO
            Container(
              height: 86,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
              ),
              color: const Color(0xFF0A1928),
              child: Row(
                children: [
                  SizedBox(
                    width: 145,
                    height: 60,
                    child: Image.asset(
                      'assets/images/Logo Tecsys_Header.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.broken_image_outlined,
                          color: Colors.white,
                          size: 28,
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 14),

                  Container(
                    width: 1,
                    height: 42,
                    color: const Color(0xFF526477),
                  ),

                  const SizedBox(width: 14),

                  Expanded(
                    child: Text(
                      widget.nombrePrivada,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const ConfiguracionScreen(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.settings_outlined,
                      color: Colors.white,
                      size: 23,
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

            // CONTENIDO PRINCIPAL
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

                        // NOMBRE DE LA PERSONA
                        Text(
                          widget.nombrePersona,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF292929),
                          ),
                        ),

                        const Spacer(),

                        // BOTÓN DE GRABACIÓN
                        Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            GestureDetector(
                              onTap: toggleRecording,
                              child: Container(
                                width: buttonSize,
                                height: buttonSize,
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFFFCE9E7),
                                  border: Border.all(
                                    color: const Color(0xFF292929),
                                    width: 2.5,
                                  ),
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xFFE53935),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 4,
                                    ),
                                  ),
                                  child: Center(
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      width: isRecording ? 25 : 0,
                                      height: isRecording ? 25 : 0,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(5),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // INDICADOR REC ARRIBA Y CENTRADO
                            if (isRecording)
                              Positioned(
                                top: -42,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF292929),
                                    borderRadius:
                                        BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFE53935),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Text(
                                        'REC',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),

                        const Spacer(),

                        // TEMPORIZADOR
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
