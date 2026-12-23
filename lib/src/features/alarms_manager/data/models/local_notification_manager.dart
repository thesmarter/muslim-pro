import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
// ignore_for_file: unreachable_from_main

import 'package:material_ui/material_ui.dart';
import 'package:muslim/app.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/extensions/extension.dart';
import 'package:muslim/src/core/extensions/extension_platform.dart';
import 'package:muslim/src/core/extensions/localization_extension.dart';
import 'package:muslim/src/core/functions/print.dart';
import 'package:muslim/src/features/alarms_manager/data/repository/alarm_database_helper.dart';
import 'package:muslim/src/features/alarms_manager/data/repository/alarms_repo.dart';
import 'package:muslim/src/features/alarms_manager/presentation/components/permission_dialog.dart';
import 'package:muslim/src/features/prayer_times/data/repository/adhan_audio_service.dart';
import 'package:muslim/src/features/prayer_times/presentation/screens/prayer_times_screen.dart';
import 'package:muslim/src/features/quran/data/models/quran_target.dart';
import 'package:muslim/src/features/quran/presentation/screens/quran_read_screen.dart';
import 'package:muslim/src/features/settings/data/repository/app_settings_repo.dart';
import 'package:muslim/src/features/zikr_viewer/presentation/screens/zikr_viewer_screen.dart';
import 'package:path/path.dart' as path;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

@pragma("vm:entry-point")
Future<void> onDidReceiveNotificationResponse(
  NotificationResponse notificationResponse,
) async {
  log("onDidReceiveNotificationResponse - actionId: ${notificationResponse.actionId}, payload: ${notificationResponse.payload}");

  try {
    if (!sl.isRegistered<AdhanAudioService>()) {
      log("Initializing Service Locator in background...");
      await initSL();
    }
  } catch (e) {
    log("Error initializing SL in notification response: $e");
  }

  final String? payload = notificationResponse.payload;
  final String? actionId = notificationResponse.actionId;
  log("onDidReceiveNotificationResponse - payload: $payload, actionId: $actionId");

  if (actionId == 'stop_adhan') {
    try {
      final adhanService = sl<AdhanAudioService>();
      await adhanService.stopAdhan();
      await adhanService.stopNativeAdhan();
    } catch (e) {
      log("Error stopping adhan audio: $e");
    }

    if (notificationResponse.id != null) {
      try {
        final notificationManager = sl<LocalNotificationManager>();
        await notificationManager.cancelNotificationById(id: notificationResponse.id!);
      } catch (e) {
        log("Error canceling notification: $e");
      }
    }
    return;
  }

  if (payload != null && payload.isNotEmpty) {
    try {
      sl<LocalNotificationManager>().handleNativePayload(payload);
    } catch (_) {
      LocalNotificationManager.onNotificationClick(payload);
    }
  }
}

class LocalNotificationManager {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  NotificationResponse? launchNotificationResponse;
  bool _isDialogShowing = false;

  Future<void> init() async {
    try {
      await _configureLocalTimeZone();

      // Web: flutter_local_notifications has no background scheduling;
      // the show/schedule entry points below no-op on kIsWeb as well.
      if (kIsWeb) return;

      const AndroidInitializationSettings androidInitializationSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings iosInitializationSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      final WindowsInitializationSettings windowsInitializationSettings =
          _windowsInitializationSettings();

      final InitializationSettings settings = InitializationSettings(
        android: androidInitializationSettings,
        iOS: iosInitializationSettings,
        windows: windowsInitializationSettings,
      );

      await flutterLocalNotificationsPlugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
        onDidReceiveBackgroundNotificationResponse: onDidReceiveNotificationResponse,
      );

      if (PlatformExtension.isAndroid) {
        final androidPlugin = flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

        if (androidPlugin != null) {
          try {
            await androidPlugin.deleteNotificationChannel(channelId: 'com.detatech.Azkar.adhan.v2');
          } catch (_) {}

          try {
            const adhanChannel = AndroidNotificationChannel(
              'com.detatech.Azkar.adhan.v3',
              'الأذان (Adhan)',
              description: 'إشعارات الأذان ومواقيت الصلاة',
              importance: Importance.max,
              enableLights: true,
            );
            await androidPlugin.createNotificationChannel(adhanChannel);
          } catch (e) {
            hisnPrint("Error creating adhan channel: $e");
          }

          try {
            await androidPlugin.createNotificationChannel(AndroidNotificationChannel(
              NotificationsChannels.inApp.key,
              NotificationsChannels.inApp.name,
              description: NotificationsChannels.inApp.description,
              importance: Importance.high,
            ));
          } catch (e) {
            hisnPrint("Error creating inApp channel: $e");
          }

          try {
            await androidPlugin.createNotificationChannel(AndroidNotificationChannel(
              NotificationsChannels.scheduled.key,
              NotificationsChannels.scheduled.name,
              description: NotificationsChannels.scheduled.description,
            ));
          } catch (e) {
            hisnPrint("Error creating scheduled channel: $e");
          }

          try {
            const countdownChannel = AndroidNotificationChannel(
              'countdown_channel',
              'عداد تنازلي',
              description: 'إشعارات العد التنازلي للصلوات',
              importance: Importance.low,
              enableLights: true,
              playSound: false,
              enableVibration: false,
            );
            await androidPlugin.createNotificationChannel(countdownChannel);
          } catch (e) {
            hisnPrint("Error creating countdown channel: $e");
          }

          hisnPrint("Notification channels created successfully");
        }
      }

      final NotificationAppLaunchDetails? notificationAppLaunchDetails =
          await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();
      if (notificationAppLaunchDetails?.didNotificationLaunchApp ?? false) {
        launchNotificationResponse = notificationAppLaunchDetails!.notificationResponse;
        handleLaunchNotification();
      }
    } catch (e) {
      hisnPrint(e);
    }
  }

  WindowsInitializationSettings _windowsInitializationSettings() {
    String? iconPath;
    if (PlatformExtension.isWindows) {
      final String exePath = Platform.resolvedExecutable;
      final String appDir = path.dirname(exePath);
      iconPath = path.join(
        appDir,
        'data',
        'flutter_assets',
        'assets/images/app_icon.png',
      );
      if (!File(iconPath).existsSync()) {
        iconPath = null;
      }
    }

    return WindowsInitializationSettings(
      appName: SX.appName,
      appUserModelId: 'com.detatech.Azkar',
      guid: '82fd58ee-c707-40ba-b2f8-799d8cb40e12',
      iconPath: iconPath,
    );
  }

  Future<void> _configureLocalTimeZone() async {
    tz.initializeTimeZones();
    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));
  }

  Future<bool> requestPermissionWithDialog({bool triggerOnStartup = false}) async {
    if (kIsWeb) return false;
    if (_isDialogShowing) return false;

    final appSettingsRepo = sl<AppSettingsRepo>();
    if (appSettingsRepo.ignoreNotificationPermission) return false;

    if (triggerOnStartup) {
      final hasAlarms = await _hasAnyActiveAlarms();
      if (!hasAlarms) return false;
    }

    final androidPlugin = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    bool notificationsAllowed = false;
    bool exactAlarmsAllowed = true;

    if (PlatformExtension.isAndroid) {
      notificationsAllowed = await androidPlugin?.areNotificationsEnabled() ?? false;
      exactAlarmsAllowed = await androidPlugin?.canScheduleExactNotifications() ?? true;
    } else if (PlatformExtension.isIOS) {
      notificationsAllowed = await isPermissionGranted();
      exactAlarmsAllowed = true;
    }

    if (notificationsAllowed && exactAlarmsAllowed) return true;

    final BuildContext? context = App.navigatorKey.currentContext;
    if (context == null || !context.mounted) return false;

    _isDialogShowing = true;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PermissionDialog(
          flutterLocalNotificationsPlugin: flutterLocalNotificationsPlugin,
        );
      },
    );
    _isDialogShowing = false;

    return result ?? false;
  }

  Future<void> cancelAllNotifications() async {
    if (kIsWeb) return;
    await flutterLocalNotificationsPlugin.cancelAll();
  }

  Future<void> cancelNotificationById({required int id}) async {
    if (kIsWeb) return;
    await flutterLocalNotificationsPlugin.cancel(id: id);
  }

  NotificationDetails _buildAdhanNotificationDetails({
    required String title,
    String? body,
    required String soundFileName,
    ByteArrayAndroidBitmap? muadhinImage,
  }) {
    final BigTextStyleInformation bigTextStyleInformation = BigTextStyleInformation(
      body ?? '',
      htmlFormatBigText: true,
      contentTitle: title,
      htmlFormatContentTitle: true,
    );

    const String channelId = 'com.detatech.Azkar.adhan.v3';

    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channelId,
      'الأذان (Adhan)',
      channelDescription: 'إشعارات الأذان المخصصة',
      importance: Importance.max,
      priority: Priority.max,
      styleInformation: bigTextStyleInformation,
      icon: '@mipmap/ic_launcher',
      largeIcon: muadhinImage ?? const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
      color: const Color(0xFF1B5E20),
      ledColor: const Color(0xFF1B5E20),
      ledOnMs: 1000,
      ledOffMs: 500,
      playSound: false,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
      actions: [
        AndroidNotificationAction(
          'stop_adhan',
          SX.current.stopAdhan,
        ),
      ],
    );

    final DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: '$soundFileName.mp3',
      interruptionLevel: InterruptionLevel.critical,
    );

    return NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
  }

  NotificationDetails _buildRegularNotificationDetails(
    NotifyChannel channel, {
    String? title,
    String? body,
    Color color = const Color(0xFF1B5E20),
  }) {
    final BigTextStyleInformation bigTextStyleInformation = BigTextStyleInformation(
      body ?? '',
      htmlFormatBigText: true,
      contentTitle: title,
      htmlFormatContentTitle: true,
    );

    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channel.key,
      channel.name,
      channelDescription: channel.description,
      importance: Importance.max,
      priority: Priority.high,
      styleInformation: bigTextStyleInformation,
      icon: '@mipmap/ic_launcher',
      largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
      color: color,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.active,
    );

    return NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
  }

  /// شعار التطبيق كصورة ثابتة لإشعار الأذان (صورة واحدة للجميع).
  /// تُرجع null عند غياب الصورة فيُستخدم الأيقونة.
  Future<ByteArrayAndroidBitmap?> loadMuadhinImage(String muadhinId) async {
    try {
      final data = await rootBundle.load('assets/images/app_icon.png');
      return ByteArrayAndroidBitmap(data.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }

  Future<void> scheduleAdhanNotification({
    required int id,
    required String title,
    String? body,
    required DateTime scheduledDate,
    required String payload,
    required String soundFileName,
  }) async {
    await requestPermissionWithDialog();

    hisnPrint("Scheduling adhan notification - id: $id, title: $title, "
        "sound: $soundFileName, date: $scheduledDate, payload: $payload");

    await _safeZonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails: _buildAdhanNotificationDetails(
        title: title,
        body: body,
        soundFileName: soundFileName,
        muadhinImage: await loadMuadhinImage(soundFileName),
      ),
      payload: payload,
    );
  }

  Future<void> showAdhanNotification({
    required int id,
    required String title,
    String? body,
    required String payload,
    required String soundFileName,
    required String muadhinId,
  }) async {
    hisnPrint("Showing immediate adhan notification - sound: $soundFileName, muadhin: $muadhinId");

    if (kIsWeb) return;

    await flutterLocalNotificationsPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _buildAdhanNotificationDetails(
        title: title,
        body: body,
        soundFileName: soundFileName,
        muadhinImage: await loadMuadhinImage(muadhinId),
      ),
      payload: payload,
    );

    Future.delayed(const Duration(minutes: 10), () async {
      await sl<AdhanAudioService>().stopAdhan();
      await cancelNotificationById(id: id);
    });
  }

  Future<void> showCustomNotification({
    required String title,
    String? body,
    required String payload,
  }) async {
    if (kIsWeb) return;
    await flutterLocalNotificationsPlugin.show(
      id: 999,
      title: title,
      body: body,
      notificationDetails: _buildRegularNotificationDetails(
        NotificationsChannels.inApp,
        title: title,
        body: body,
      ),
      payload: payload,
    );
  }

  Future<void> appOpenNotification() async {
    final scheduleNotificationDateTime = tz.TZDateTime.now(
      tz.local,
    ).add(const Duration(days: 3));

    await _safeZonedSchedule(
      id: 1000,
      title: SX.current.haveNotOpenedAppLongTime,
      body: 'فَاذْكُرُونِي أَذْكُرْكُمْ وَاشْكُرُوا لِي وَلَا تَكْفُرُونِ',
      scheduledDate: scheduleNotificationDateTime,
      notificationDetails: _buildRegularNotificationDetails(
        NotificationsChannels.scheduled,
        title: SX.current.haveNotOpenedAppLongTime,
        body: 'فَاذْكُرُونِي أَذْكُرْكُمْ وَاشْكُرُوا لِي وَلَا تَكْفُرُونِ',
      ),
      payload: "2",
    );
  }

  Future<void> _safeZonedSchedule({
    required int id,
    required String? title,
    required String? body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    if (kIsWeb) return;
    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: matchDateTimeComponents,
        payload: payload,
      );
    } catch (e) {
      hisnPrint("Error scheduling exact alarm, falling back to inexact: $e");
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: matchDateTimeComponents,
        payload: payload,
      );
    }
  }

  tz.TZDateTime _nextInstanceOfTime(Time time) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  tz.TZDateTime _nextInstanceOfWeekdayAndTime(int weekday, Time time) {
    tz.TZDateTime scheduledDate = _nextInstanceOfTime(time);
    while (scheduledDate.weekday != weekday) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  Future<void> addCustomWeeklyReminder({
    required int id,
    required String title,
    String? body,
    required String payload,
    required Time time,
    required int weekday,
    bool requestPermission = true,
  }) async {
    if (requestPermission) {
      await requestPermissionWithDialog();
    }
    await _safeZonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: _nextInstanceOfWeekdayAndTime(weekday, time),
      notificationDetails: _buildRegularNotificationDetails(
        NotificationsChannels.scheduled,
        title: title,
        body: body,
      ),
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: payload,
    );
  }

  Future<void> addCustomDailyReminder({
    required int id,
    required String title,
    String? body,
    required Time time,
    required String payload,
    bool requestPermission = true,
  }) async {
    if (requestPermission) {
      await requestPermissionWithDialog();
    }
    await _safeZonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: _nextInstanceOfTime(time),
      notificationDetails: _buildRegularNotificationDetails(
        NotificationsChannels.scheduled,
        title: title,
        body: body,
      ),
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
    );
  }

  Future<void> schedulePreAdhanNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required String payload,
  }) async {
    hisnPrint("Scheduling pre-adhan notification [$id] at $scheduledDate");
    await _safeZonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails: _buildRegularNotificationDetails(
        NotificationsChannels.scheduled,
        title: title,
        body: body,
        color: const Color(0xFFE53935),
      ),
      payload: payload,
    );
  }

  Future<void> schedulePostAdhanNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required String payload,
  }) async {
    hisnPrint("Scheduling post-adhan notification [$id] at $scheduledDate");
    await _safeZonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails: _buildRegularNotificationDetails(
        NotificationsChannels.scheduled,
        title: title,
        body: body,
        color: const Color(0xFFE53935),
      ),
      payload: payload,
    );
  }

  Future<void> cancelScheduledNotificationById({required int id}) async {
    if (kIsWeb) return;
    await flutterLocalNotificationsPlugin.cancel(id: id);
  }

  Future<void> cancelPreAdhanScheduledNotifications() async {
    if (kIsWeb) return;
    for (int i = 7000; i <= 7300; i++) {
      await flutterLocalNotificationsPlugin.cancel(id: i);
    }
  }

  Future<void> cancelPostAdhanScheduledNotifications() async {
    if (kIsWeb) return;
    for (int i = 8000; i <= 8300; i++) {
      await flutterLocalNotificationsPlugin.cancel(id: i);
    }
  }

  static String? _lastNavigatedPayload;
  static DateTime? _lastNavigationTime;

  static void onNotificationClick(String payload) {
    final context = App.navigatorKey.currentState?.context;
    if (context == null) return;

    // A cold start can deliver the same payload through both the native channel
    // and the plugin launch details; ignore the duplicate within a short window.
    final now = DateTime.now();
    if (_lastNavigatedPayload == payload &&
        _lastNavigationTime != null &&
        now.difference(_lastNavigationTime!) < const Duration(seconds: 3)) {
      return;
    }
    _lastNavigatedPayload = payload;
    _lastNavigationTime = now;

    if (payload.startsWith('adhan_') || payload.startsWith('test_adhan_')) {
      context.push(const PrayerTimesScreen());
    } else if (payload.startsWith('prayer_time_pre_adhan_') || payload.startsWith('prayer_time_post_adhan_')) {
      context.push(const PrayerTimesScreen());
    } else if (payload == "الكهف") {
      context.push(const QuranReadScreen(target: QuranTarget.surah(18)));
    } else if (payload == "555" || payload == "666") {
    } else {
      final int? pageIndex = int.tryParse(payload);
      if (pageIndex != null) {
        context.push(ZikrViewerScreen(index: pageIndex));
      }
    }
  }

  static const MethodChannel _navigationChannel = MethodChannel('notification_navigation');

  void initNavigationChannel() {
    _navigationChannel.setMethodCallHandler((call) async {
      if (call.method == 'onNotificationPayload') {
        final payload = call.arguments as String?;
        if (payload != null && payload.isNotEmpty) {
          handleNativePayload(payload);
        }
      }
    });
  }


  Future<String?> getInitialNotificationPayload() async {
    try {
      return await _navigationChannel.invokeMethod<String>('getInitialPayload');
    } catch (e) {
      hisnPrint('Error reading initial notification payload: $e');
      return null;
    }
  }

 void handleNativePayload(String payload, [int attempts = 0]) {
    if (App.navigatorKey.currentState?.context != null) {
      onNotificationClick(payload);
      return;
    }
    if (attempts >= 20) return;
    Future.delayed(
      const Duration(milliseconds: 250),
      () => handleNativePayload(payload, attempts + 1),
    );
  }

  void handleLaunchNotification() {
    if (launchNotificationResponse != null) {
      final String? payload = launchNotificationResponse!.payload;
      if (payload != null && payload.isNotEmpty) {
        handleNativePayload(payload);
      }
      launchNotificationResponse = null;
    }
  }

  Future<bool> isPermissionGranted() async {
    if (PlatformExtension.isAndroid) {
      final androidPlugin = flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await androidPlugin?.areNotificationsEnabled() ?? false;
    } else if (PlatformExtension.isIOS) {
      final iosPlugin = flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      final permissions = await iosPlugin?.checkPermissions();
      return permissions?.isEnabled ?? false;
    }
    return false;
  }

  // Future<void> _ensureAdhanChannelExists(String soundFileName) async {
  //   if (!PlatformExtension.isAndroid) return;

  //   final androidPlugin = flutterLocalNotificationsPlugin
  //       .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  //   if (androidPlugin != null) {
  //     final String channelId = 'com.detatech.Azkar.adhan.$soundFileName';

  //     await androidPlugin.createNotificationChannel(AndroidNotificationChannel(
  //       channelId,
  //       'الأذان ($soundFileName)',
  //       description: 'إشعارات الأذان المخصصة لـ $soundFileName',
  //       importance: Importance.max,
  //       enableLights: true,
  //     ));
  //   }
  // }

  Future<bool> _hasAnyActiveAlarms() async {
    final alarmsRepo = sl<AlarmsRepo>();
    final alarmDatabaseHelper = sl<AlarmDatabaseHelper>();

    if (alarmsRepo.isCaveAlarmEnabled) return true;
    if (alarmsRepo.isFastAlarmEnabled) return true;

    final alarms = await alarmDatabaseHelper.getAlarms();
    if (alarms.any((alarm) => alarm.isActive)) return true;

    return false;
  }
}

class Time {
  final int hour;
  final int minute;
  Time(this.hour, [this.minute = 0]);
}

class NotifyChannel {
  final String key;
  final String name;
  final String description;
  NotifyChannel({
    required this.key,
    required this.name,
    required this.description,
  });
}

class NotificationsChannels {
  static NotifyChannel get inApp => NotifyChannel(
    key: 'in_app_notification',
    name: SX.current.channelInAppName,
    description: SX.current.channelInAppNameDesc,
  );
  static NotifyChannel get scheduled => NotifyChannel(
    key: 'scheduled_channel',
    name: SX.current.channelScheduledName,
    description: SX.current.channelScheduledNameDesc,
  );
  static NotifyChannel get adhan => NotifyChannel(
    key: 'com.detatech.Azkar.adhan.v3',
    name: 'الأذان (Adhan)',
    description: 'إشعارات الأذان ومواقيت الصلاة',
  );
}
