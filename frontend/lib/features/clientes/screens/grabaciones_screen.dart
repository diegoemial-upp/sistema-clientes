import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:just_audio/just_audio.dart';

class GrabacionesScreen extends StatefulWidget {
  const GrabacionesScreen({super.key});

  @override
  State<GrabacionesScreen> createState() => _GrabacionesScreenState();
}

class _GrabacionesScreenState extends State<GrabacionesScreen> {
  List<File> grabaciones = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarGrabaciones();
  }

  Future<void> cargarGrabaciones() async {
    try {
      final directorio = await getApplicationDocumentsDirectory();
      final carpeta = Directory('${directorio.path}/grabaciones');

      if (!await carpeta.exists()) {
        await carpeta.create(recursive: true);
      }

      final archivos = carpeta
          .listSync()
          .whereType<File>()
          .where((archivo) => archivo.path.toLowerCase().endsWith('.m4a'))
          .toList();

      archivos.sort(
        (a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()),
      );

      if (!mounted) return;

      setState(() {
        grabaciones = archivos;
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        cargando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar grabaciones: $e')),
      );
    }
  }

  String formatearFecha(DateTime fecha) {
    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final anio = fecha.year;

    final hora = fecha.hour.toString().padLeft(2, '0');
    final minuto = fecha.minute.toString().padLeft(2, '0');

    return '$dia/$mes/$anio · $hora:$minuto';
  }

  String formatearTamano(int bytes) {
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }

    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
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
              padding: const EdgeInsets.symmetric(horizontal: 18),
              color: const Color(0xFF0A1928),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Grabaciones',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // CONTENIDO
            Expanded(
              child: RefreshIndicator(
                onRefresh: cargarGrabaciones,
                child: cargando
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : grabaciones.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 150),
                              Icon(
                                Icons.mic_off_outlined,
                                size: 60,
                                color: Colors.black38,
                              ),
                              SizedBox(height: 16),
                              Center(
                                child: Text(
                                  'No hay grabaciones todavía',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                              SizedBox(height: 8),
                              Center(
                                child: Text(
                                  'Las grabaciones de emergencia aparecerán aquí.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.black45,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView(
                            padding: const EdgeInsets.all(20),
                            children: [
                              const Text(
                                'Grabaciones',
                                style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF292929),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${grabaciones.length} archivo(s) guardado(s)',
                                style: const TextStyle(
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 20),
                              ...grabaciones.map(
                                (archivo) => GrabacionTile(
                                  key: ValueKey(archivo.path),
                                  archivo: archivo,
                                  fecha: formatearFecha(
                                    archivo.lastModifiedSync(),
                                  ),
                                  tamano: formatearTamano(
                                    archivo.lengthSync(),
                                  ),
                                ),
                              ),
                            ],
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GrabacionTile extends StatefulWidget {
  final File archivo;
  final String fecha;
  final String tamano;

  const GrabacionTile({
    super.key,
    required this.archivo,
    required this.fecha,
    required this.tamano,
  });

  @override
  State<GrabacionTile> createState() => _GrabacionTileState();
}

class _GrabacionTileState extends State<GrabacionTile> {
  late final AudioPlayer reproductor;
  Duration? duracion;
  bool cargandoAudio = false;

  @override
  void initState() {
    super.initState();
    reproductor = AudioPlayer();
    obtenerDuracion();
  }

  Future<void> obtenerDuracion() async {
    try {
      final resultado = await reproductor.setFilePath(widget.archivo.path);

      if (!mounted) return;

      setState(() {
        duracion = resultado;
      });

      await reproductor.pause();
      await reproductor.seek(Duration.zero);
    } catch (_) {
      // La duración se mostrará como no disponible.
    }
  }

  String formatearDuracion(Duration? tiempo) {
    if (tiempo == null) return '--:--';

    final minutos = tiempo.inMinutes.toString().padLeft(2, '0');
    final segundos = (tiempo.inSeconds % 60).toString().padLeft(2, '0');

    return '$minutos:$segundos';
  }

  Future<void> reproducir() async {
    if (cargandoAudio) return;

    setState(() {
      cargandoAudio = true;
    });

    try {
      if (reproductor.playing) {
        await reproductor.pause();
      } else {
        await reproductor.play();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No se pudo reproducir el audio: $e'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          cargandoAudio = false;
        });
      }
    }
  }

  @override
  void dispose() {
    reproductor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE0E4E8),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: const Color(0xFFFCE9E7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.audio_file_outlined,
              color: Color(0xFFE53935),
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Grabación de emergencia',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.fecha,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatearDuracion(duracion)} · ${widget.tamano}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Pendiente de respaldo',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFFB7791F),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          StreamBuilder<PlayerState>(
            stream: reproductor.playerStateStream,
            builder: (context, snapshot) {
              final reproduciendo = snapshot.data?.playing ?? false;

              return IconButton(
                onPressed: cargandoAudio ? null : reproducir,
                icon: Icon(
                  reproduciendo
                      ? Icons.pause_circle_filled
                      : Icons.play_circle_fill,
                  color: const Color(0xFF0A1928),
                  size: 34,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
