import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class FirebaseMessagingService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String infoChannelId = 'info_channel';
  static const String warningChannelId = 'warning_channel';
  static const String successChannelId = 'success_channel';

  static Future<void> initialize() async {
    final androidFlutterLocalNotificationsPlugin =
        _localNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    const AndroidNotificationChannel infoChannel = AndroidNotificationChannel(
      infoChannelId,
      'Info Notifications',
      description: 'Channel for Info notifications',
      importance: Importance.max,
      sound: RawResourceAndroidNotificationSound('info_sound'),
      playSound: true,
    );

    const AndroidNotificationChannel warningChannel = AndroidNotificationChannel(
      warningChannelId,
      'Warning Notifications',
      description: 'Channel for Warning notifications',
      importance: Importance.max,
      sound: RawResourceAndroidNotificationSound('warning_sound'),
      playSound: true,
    );

    const AndroidNotificationChannel successChannel = AndroidNotificationChannel(
      successChannelId,
      'Success Notifications',
      description: 'Channel for Success notifications',
      importance: Importance.max,
      sound: RawResourceAndroidNotificationSound('success_sound'),
      playSound: true,
    );

    await androidFlutterLocalNotificationsPlugin?.createNotificationChannel(infoChannel);
    await androidFlutterLocalNotificationsPlugin?.createNotificationChannel(warningChannel);
    await androidFlutterLocalNotificationsPlugin?.createNotificationChannel(successChannel);

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: androidSettings);

    await _localNotificationsPlugin.initialize(initializationSettings);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showLocalNotification(message);
    });
  }

  static Future<void> _showLocalNotification(RemoteMessage message) async {
    final sound = message.data['sound'] ?? _mapTypeToSound(message.data['type'] ?? 'info');

    final channelId = _getChannelIdForSound(sound);

    final androidDetails = AndroidNotificationDetails(
      channelId,
      '${channelId.replaceAll('_', ' ').capitalize()} Notifications',
      channelDescription: 'Notifications for $channelId',
      importance: Importance.max,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound(sound),
      playSound: true,
    );

    final platformDetails = NotificationDetails(android: androidDetails);

    await _localNotificationsPlugin.show(
      message.hashCode,
      message.notification?.title ?? '',
      message.notification?.body ?? '',
      platformDetails,
    );
  }

  static Future<void> showLocalNotificationWithSound({
    required String title,
    required String body,
    String sound = 'info_sound',
  }) async {
    final channelId = _getChannelIdForSound(sound);

    final androidDetails = AndroidNotificationDetails(
      channelId,
      '${channelId.replaceAll('_', ' ').capitalize()} Notifications',
      channelDescription: 'Notifications for $channelId',
      importance: Importance.max,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound(sound),
      playSound: true,
    );

    final platformDetails = NotificationDetails(android: androidDetails);

    await _localNotificationsPlugin.show(
      0,
      title,
      body,
      platformDetails,
    );
  }

  static String _mapTypeToSound(String type) {
    switch (type.toLowerCase()) {
      case 'warning':
        return 'warning_sound';
      case 'success':
        return 'success_sound';
      default:
        return 'info_sound';
    }
  }

  static String _getChannelIdForSound(String sound) {
    switch (sound) {
      case 'warning_sound':
        return warningChannelId;
      case 'success_sound':
        return successChannelId;
      case 'info_sound':
      default:
        return infoChannelId;
    }
  }

  static Future<String?> getDeviceToken() async {
    return _messaging.getToken();
  }
}
extension StringExtensionFms on String {
  String capitalize() => '${this[0].toUpperCase()}${substring(1)}';
}
