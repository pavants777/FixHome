import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const _enabledKey = 'notifications_enabled';
  static bool isEnabled = true;

  static Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@drawable/ic_stat_translogo'); 

    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings();

    const InitializationSettings settings =
        InitializationSettings(android: androidSettings, iOS: iosSettings);

    await _notificationsPlugin.initialize(settings);

    // Load saved status
    final prefs = await SharedPreferences.getInstance();
    isEnabled = prefs.getBool(_enabledKey) ?? true;
  }

  static Future<void> showLocalNotification(RemoteMessage message) async {
    if (!isEnabled) return; 

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'default_channel',
      'Default',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@drawable/ic_stat_translogo', 
    );

    const NotificationDetails details =
        NotificationDetails(android: androidDetails, iOS: DarwinNotificationDetails());

    await _notificationsPlugin.show(
      message.hashCode,
      message.notification?.title ?? 'Notification',
      message.notification?.body ?? '',
      details,
      payload: message.data.toString(),
    );
  }

  /// Toggle notifications on/off
  static Future<void> toggleNotifications(bool enabled) async {
    isEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, enabled);
  }

  /// Get current notification status
  static Future<bool> getStatus() async {
    final prefs = await SharedPreferences.getInstance();
    isEnabled = prefs.getBool(_enabledKey) ?? true;
    return isEnabled;
  }

  /// Check if notifications are allowed
  static Future<bool> areNotificationsEnabled() async {
    return getStatus();
  }
}
