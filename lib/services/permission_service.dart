import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  PermissionService._();

  static Future<bool> isNotificationGranted() async =>
      (await Permission.notification.status).isGranted;

  static Future<bool> requestNotification() async =>
      (await Permission.notification.request()).isGranted;

  /// Asks for notification access (Android 13+) only if not decided yet.
  static Future<void> ensureNotification() async {
    final status = await Permission.notification.status;
    if (status.isDenied) {
      await Permission.notification.request();
    }
  }

  static Future<bool> openSettings() => openAppSettings();
}
