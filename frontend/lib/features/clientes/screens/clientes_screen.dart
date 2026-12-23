import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../../configuracion/screens/configuracion_screen.dart';
import '../../../services/configuracion_service.dart';
import '../../../services/grabacion_service.dart';
import 'grabaciones_screen.dart';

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

  String nombreCompleto = '';

  StreamSubscription<void>? _suscripcionDetencion;
  bool _procesandoEmergencia = false;

  @override
  void initState() {
    super.initState();

    cargarNombrePersona();

    _suscripcionDetencion = GrabacionService.eventos.listen((_) {
      if (!mounted) return;

      timer?.cancel();

      setState(() {
        isRecording = false;
        seconds = 0;
      });
    });
  }

  Future<void> cargarNombrePersona() async {
    try {
      final datos = await Future.wait<String?>([
        ConfiguracionService.obtenerDato('nombre_persona'),
        ConfiguracionService.obtenerDato('apellido_paterno_persona'),
        ConfiguracionService.obtenerDato('apellido_materno_persona'),
      ]);

      final nombre = [
        datos[0],
        datos[1],
        datos[2],
      ].where((dato) => dato != null && dato.trim().isNotEmpty).join(' ');

      if (!mounted) return;

      setState(() {
        nombreCompleto = nombre;
      });
    } catch (_) {
      // Se conserva el nombre anterior si ocurre un problema de lectura.
    }
  }

  // CONFIRMAR EMERGENCIA

  Future<void> confirmarEmergencia() async {
    if (_procesandoEmergencia) return;

    if (isRecording) {
      await detenerEmergencia();
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirmar emergencia'),
          content: const Text(
            '¿Realmente necesitas ayuda? '
            'Si confirmas, se iniciará el proceso de emergencia.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53935),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Sí, necesito ayuda'),
            ),
          ],
        );
      },
    );

    if (confirmar == true && mounted) {
      await iniciarEmergencia();
    }
  }

  Future<void> iniciarEmergencia() async {
    if (_procesandoEmergencia) return;

    _procesandoEmergencia = true;

    try {
      final permiso = await GrabacionService.solicitarPermiso();

      if (!permiso) {
        throw Exception('No se concedió el permiso del micrófono.');
      }

      await FlutterForegroundTask.requestNotificationPermission();

      await GrabacionService.iniciarServicio();

      await GrabacionService.iniciarGrabacion();

      if (!mounted) return;

      setState(() {
        isRecording = true;
        seconds = 0;
      });

      timer?.cancel();

      timer = Timer.periodic(
        const Duration(seconds: 1),
        (_) {
          if (mounted && isRecording) {
            setState(() {
              seconds++;
            });
          }
        },
      );
    } catch (e) {
      await GrabacionService.detenerGrabacion();
      await GrabacionService.detenerServicio();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No se pudo iniciar la grabación: $e'),
          ),
        );
      }
    } finally {
      _procesandoEmergencia = false;
    }
  }

  Future<void> detenerEmergencia() async {
    if (_procesandoEmergencia) return;

    _procesandoEmergencia = true;

    try {
      final ruta = await GrabacionService.detenerGrabacion();

      await GrabacionService.detenerServicio();

      timer?.cancel();

      if (!mounted) return;

      setState(() {
        isRecording = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ruta != null
                ? 'Grabación guardada correctamente.'
                : 'Grabación detenida.',
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al detener la grabación: $e'),
          ),
        );
      }
    } finally {
      _procesandoEmergencia = false;
    }
  }

  // FORMATO DEL TEMPORIZADOR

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
    _suscripcionDetencion?.cancel();
    super.dispose();
  }

  // INTERFAZ PRINCIPAL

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
              padding: const EdgeInsets.symmetric(horizontal: 18),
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

                  // BOTÓN DE GRABACIONES
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const GrabacionesScreen(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.mic_none_outlined,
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

                  const SizedBox(width: 8),

                  // BOTÓN DE CONFIGURACIÓN
                  IconButton(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ConfiguracionScreen(),
                        ),
                      );

                      await cargarNombrePersona();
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
                      (constraints.maxWidth * 0.62).clamp(180.0, 250.0);

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        const SizedBox(height: 42),

                        // NOMBRE DE LA PERSONA
                        Text(
                          nombreCompleto.isNotEmpty
                              ? nombreCompleto
                              : widget.nombrePersona,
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

                        // BOTÓN DE EMERGENCIA
                        Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            GestureDetector(
                              onTap: confirmarEmergencia,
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
                                      duration:
                                          const Duration(milliseconds: 200),
                                      width: isRecording ? 25 : 0,
                                      height: isRecording ? 25 : 0,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // INDICADOR REC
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
                                    borderRadius: BorderRadius.circular(20),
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
