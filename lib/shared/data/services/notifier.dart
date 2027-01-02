import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// What a notification is about. A new one replaces the last of its kind.
enum NoticeKind { uploadFailed, uploaded, newProject }

/// Notifications made on the phone. Nothing is sent from a server.
abstract class Notifier {
  /// Asks to show notifications, if the phone has not been asked before.
  /// False when they are not allowed.
  Future<bool> requestPermission();

  Future<void> show(
    NoticeKind kind, {
    required String channel,
    required String title,
    required String body,
  });
}

class DeviceNotifier implements Notifier {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> _initialize() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      // Permission is asked for separately, when it is wanted.
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
  );

  @override
  Future<bool> requestPermission() async {
    try {
      await _initialize();
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        return await android.requestNotificationsPermission() ?? false;
      }
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return await ios?.requestPermissions(alert: true, sound: true) ?? false;
    } catch (error) {
      // A notification is never worth failing what it reports on.
      debugPrint('$error');
      return false;
    }
  }

  @override
  Future<void> show(
    NoticeKind kind, {
    required String channel,
    required String title,
    required String body,
  }) async {
    try {
      await _initialize();
      await _plugin.show(
        id: kind.index,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails('sync', channel),
          iOS: const DarwinNotificationDetails(),
        ),
      );
    } catch (error) {
      debugPrint('$error');
    }
  }
}
