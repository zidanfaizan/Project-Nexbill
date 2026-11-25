import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../features/subscriptions/data/models/subscription_model.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  static const String channelId = 'nexbill_reminders';
  static const String channelName = 'Pengingat Tagihan Langganan';
  static const String channelDescription = 'Pemberitahuan jatuh tempo pembayaran langganan digital NexBill';

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      tz.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
      } catch (_) {
        // Fallback to UTC if Asia/Jakarta not found
      }

      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );

      await _plugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          debugPrint('Notification clicked: ${response.payload}');
        },
      );

      // Setup Notification Channel for Android
      if (Platform.isAndroid) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        if (androidPlugin != null) {
          await androidPlugin.createNotificationChannel(
            const AndroidNotificationChannel(
              channelId,
              channelName,
              description: channelDescription,
              importance: Importance.max,
              enableVibration: true,
              playSound: true,
            ),
          );
        }
      }

      _isInitialized = true;
    } catch (e) {
      debugPrint('NotificationService init error: $e');
    }
  }

  /// Meminta izin notifikasi runtime di Android 13+ (API 33+) & iOS
  Future<bool> requestPermissions() async {
    try {
      if (Platform.isAndroid) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        if (androidPlugin != null) {
          final granted = await androidPlugin.requestNotificationsPermission();
          await androidPlugin.requestExactAlarmsPermission();
          return granted ?? false;
        }
      } else if (Platform.isIOS) {
        final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        if (iosPlugin != null) {
          final granted = await iosPlugin.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
          return granted ?? false;
        }
      }
    } catch (e) {
      debugPrint('Error requesting permissions: $e');
    }
    return false;
  }

  NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        showWhen: true,
        category: AndroidNotificationCategory.reminder,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  /// Menampilkan notifikasi instan langsung
  Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    await initialize();
    try {
      await _plugin.show(
        id,
        title,
        body,
        _notificationDetails(),
        payload: payload,
      );
    } catch (e) {
      debugPrint('Error showing instant notification: $e');
    }
  }

  /// Menjadwalkan pengingat tanggal jatuh tempo
  Future<void> scheduleSubscriptionReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    await initialize();

    final now = DateTime.now();
    if (scheduledDate.isBefore(now)) return;

    try {
      final tzDate = tz.TZDateTime.from(scheduledDate, tz.local);

      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tzDate,
        _notificationDetails(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload,
      );
    } catch (e) {
      debugPrint('Error scheduling notification: $e');
    }
  }

  /// Sinkronisasi otomatis seluruh pengingat langganan aktif
  Future<void> syncSubscriptionsReminders(List<SubscriptionModel> subscriptions) async {
    await initialize();

    for (final sub in subscriptions) {
      if (sub.status != 'active' || sub.nextBillingDate == null) continue;

      try {
        final dueDate = DateTime.parse(sub.nextBillingDate!);
        final reminderDate = dueDate.subtract(Duration(days: sub.reminderDaysBefore));
        // Jadwalkan jam 09:00 pagi pada hari pengingat
        final scheduledDateTime = DateTime(
          reminderDate.year,
          reminderDate.month,
          reminderDate.day,
          9,
          0,
        );

        if (scheduledDateTime.isAfter(DateTime.now())) {
          final costStr = CurrencyFormatter.format(sub.cost);
          final dueDateStr = DateFormatter.formatString(sub.nextBillingDate);

          await scheduleSubscriptionReminder(
            id: sub.id,
            title: 'Tagihan ${sub.name} Mendekati Tempo',
            body: 'Tagihan $costStr akan jatuh tempo pada $dueDateStr. Pastikan saldo Anda mencukupi.',
            scheduledDate: scheduledDateTime,
            payload: '/subscriptions',
          );
        }
      } catch (e) {
        debugPrint('Failed to sync reminder for sub ${sub.id}: $e');
      }
    }
  }

  Future<void> cancel(int id) async {
    try {
      await _plugin.cancel(id);
    } catch (_) {}
  }

  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
