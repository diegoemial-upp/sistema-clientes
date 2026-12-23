
import 'dart:async';
import 'dart:io';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'emergency_task_handler.dart';


class GrabacionService {
  static final AudioRecorder _recorder = AudioRecorder();

  static final StreamController<void> _eventos =
      StreamController<void>.broadcast();

  static String? _rutaActual;

  static Stream<void> get eventos => _eventos.stream;

  static Future<bool> get estaGrabando =>
      _recorder.isRecording();

  static String? get rutaActual => _rutaActual;

  static void inicializarServicio() {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'emergencia_audio',
        channelName: 'Emergencia activa',
        channelDescription: 'Notificación de grabación de emergencia.',
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(60000),
        autoRunOnBoot: false,
        autoRunOnMyPackageReplaced: false,
        allowWakeLock: true,
        allowWifiLock: false,
      ),
    );
  }

  static void procesarDatosTarea(Object data) {
    if (data is Map &&
        data['accion'] ==
            EmergencyTaskHandler.detenerCommand) {
      unawaited(detenerDesdeNotificacion());
    }
  }

  static Future<bool> solicitarPermiso() async {
    return _recorder.hasPermission();
  }

  static Future<void> iniciarServicio() async {
    if (await FlutterForegroundTask.isRunningService) {
      return;
    }

    await FlutterForegroundTask.startService(
      serviceTypes: [ForegroundServiceTypes.microphone],
      notificationTitle: 'Emergencia activa',
      notificationText: 'Grabación de audio en curso.',
      notificationButtons: [
        NotificationButton(
        id: EmergencyTaskHandler.detenerCommand,
        text: 'Detener grabación',
      ),
      ],
      callback: iniciarEmergencyTask,
    );
  }

  static Future<void> detenerServicio() async {
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.stopService();
    }
  }

  static Future<String> iniciarGrabacion() async {
    if (await _recorder.isRecording()) {
      throw Exception('Ya existe una grabación activa.');
    }

    final permiso = await solicitarPermiso();

    if (!permiso) {
      throw Exception('No se concedió el permiso del micrófono.');
    }

    final directorio = await getApplicationDocumentsDirectory();

    final carpeta = Directory(
      '${directorio.path}/grabaciones',
    );

    if (!await carpeta.exists()) {
      await carpeta.create(recursive: true);
    }

    final fecha = DateTime.now();

    final nombreArchivo =
        'emergencia_${fecha.year}'
        '${fecha.month.toString().padLeft(2, '0')}'
        '${fecha.day.toString().padLeft(2, '0')}_'
        '${fecha.hour.toString().padLeft(2, '0')}'
        '${fecha.minute.toString().padLeft(2, '0')}'
        '${fecha.second.toString().padLeft(2, '0')}.m4a';

    final ruta = '${carpeta.path}/$nombreArchivo';

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
        numChannels: 1,
      ),
      path: ruta,
    );

    _rutaActual = ruta;

    return ruta;
  }

  static Future<String?> detenerGrabacion() async {
    if (!await _recorder.isRecording()) {
      return _rutaActual;
    }

    final ruta = await _recorder.stop();
    final rutaFinal = ruta ?? _rutaActual;

    _rutaActual = null;

    return rutaFinal;
  }

  static Future<void> detenerDesdeNotificacion() async {
    await detenerGrabacion();
    await detenerServicio();
    _eventos.add(null);
  }

  static Future<void> liberar() async {
    await _recorder.dispose();
  }
}
