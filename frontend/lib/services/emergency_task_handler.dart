
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

@pragma('vm:entry-point')
void iniciarEmergencyTask() {
  FlutterForegroundTask.setTaskHandler(
    EmergencyTaskHandler(),
  );
}

class EmergencyTaskHandler extends TaskHandler {
  static const String detenerCommand = 'detener_grabacion';

  @override
  Future<void> onStart(
    DateTime timestamp,
    TaskStarter starter,
  ) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  void onNotificationButtonPressed(String id) {
    if (id == detenerCommand) {
      FlutterForegroundTask.sendDataToMain({
        'accion': detenerCommand,
      });
    }
  }

  @override
  void onReceiveData(Object data) {}

  @override
  Future<void> onDestroy(
    DateTime timestamp,
    bool isTimeout,
  ) async {}
}
