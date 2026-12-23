// ignore_for_file: unreachable_from_main
import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/app.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/di/dependency_injection.dart' as service_locator;
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/extensions/extension_platform.dart';
import 'package:muslim/src/core/extensions/localization_extension.dart';
import 'package:muslim/src/core/functions/print.dart';
import 'package:muslim/src/core/utils/app_audio_coordinator.dart';
import 'package:muslim/src/core/utils/app_bloc_observer.dart';
import 'package:muslim/src/core/utils/db_factory_init.dart';
import 'package:muslim/src/core/utils/fcm_device_service.dart';
import 'package:muslim/src/core/values/constant.dart';
import 'package:muslim/src/features/alarms_manager/data/models/local_notification_manager.dart';
import 'package:muslim/src/features/prayer_times/data/repository/adhan_audio_service.dart';
import 'package:muslim/src/features/prayer_times/data/repository/prayer_times_repo.dart';
import 'package:muslim/src/features/quran/data/repository/mushaf_fonts_download_service.dart';
import 'package:muslim/src/features/quran/data/repository/quran_library_service.dart';
import 'package:muslim/src/features/themes/data/repository/theme_repo.dart';
import 'package:muslim/src/features/ui/data/repository/local_repo.dart';
import 'package:muslim/src/features/zikr_audio_player/data/repository/azkar_sounds_download_service.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:window_manager/window_manager.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  hisnPrint("Handling a background message: ${message.messageId}");
  if (message.notification != null) {
    hisnPrint("Message Notification Title: ${message.notification!.title}");
    hisnPrint("Message Notification Body: ${message.notification!.body}");
  }
}

/// Headless entrypoint launched daily by MaintenanceAlarmReceiver (Android).
/// Prayer times drift day by day through the year, so this recomputes and
/// re-registers every alarm/notification from scratch to keep them accurate
/// even when the user does not open the app.
@pragma('vm:entry-point')
Future<void> prayerMaintenanceMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  bool storageOk = false;
  bool tzOk = false;
  bool scheduledOk = false;
  try {
    service_locator.initSL();

    await loadLocalizations();

    try {
      await GetStorage.init(kAppStorageKey);
      storageOk = true;
    } catch (e) {
      hisnPrint("Prayer maintenance storage init failed: $e");
    }

    try {
      await sl<LocalNotificationManager>().init();
      tzOk = true;
    } catch (e) {
      hisnPrint("Prayer maintenance notification init failed: $e, trying tz UTC fallback.");
      try {
        tz.initializeTimeZones();
        tz.setLocalLocation(tz.getLocation('UTC'));
        tzOk = true;
        hisnPrint("Prayer maintenance tz fallback to UTC initialized.");
      } catch (e2) {
        hisnPrint("Prayer maintenance tz UTC fallback failed: $e2");
      }
    }

    try {
      final repo = sl<PrayerTimesRepo>();
      final settings = repo.getSettings();
      if (settings.latitude == 0 && settings.longitude == 0) {
        hisnPrint("Prayer maintenance skipped: lat/lng not set (0,0), no empty schedule.");
      } else {
        await repo.schedulePrayerNotifications(settings);
        scheduledOk = true;
        hisnPrint("Daily prayer times reschedule completed in background.");
      }
    } catch (e) {
      hisnPrint("Prayer maintenance schedule failed: $e");
    }
  } catch (e) {
    hisnPrint("Prayer maintenance error: $e");
  }
  try {
    if (scheduledOk) {
      await const MethodChannel('prayer_maintenance').invokeMethod('done');
    } else {
      hisnPrint(
        "Prayer maintenance reporting failed "
        "(storageOk=$storageOk, tzOk=$tzOk, scheduledOk=$scheduledOk).",
      );
      await const MethodChannel('prayer_maintenance').invokeMethod('failed');
    }
  } catch (_) {}
}

// ignore: unreachable_member
Future<void> initServices() async {
  WidgetsFlutterBinding.ensureInitialized();

  Bloc.observer = AppBlocObserver();

  // GetX يحتاج مفتاح التنقل قبل أي استخدام لـ Get.context داخل quran_library.
  Get.addKey(App.navigatorKey);

  // تسجيل الاعتماديات — ننتظره لضمان sl<PackageInfo>() جاهز في app.dart.
  // التكلفة ~50ms فقط؛ الثقيل الحقيقي (قرآن/إشعارات) أصبح في الخلفية.
  await service_locator.initSL();

  // الترتيب الصحيح: التخزين أولاً، ثم الترجمات التي تقرأ منه.
  try {
    await GetStorage.init(kAppStorageKey);
  } catch (e) {
    hisnPrint(e);
  }

  await loadLocalizations();

  // كل ما هو ثقيل يعمل في الخلفية بدون حجب أول فريم.
  _initHeavyInBackground();

  unawaited(phoneDeviceBars());

  // Desktop: FFI factory; Android/iOS: plugin default; web: WASM factory.
  await initDatabaseFactory();

  await initWindowsManager();
}

/// تهيئة ثقيلة غير حاجبة: قرآن + إشعارات + أذان + Firebase + جدولة الصلوات.
Future<void> _initHeavyInBackground() async {
  // Web: skip the eager init — the library loads its data/fonts over
  // the network and every other tab is lighter without it. The Quran
  // screens' gate awaits the same idempotent future on first open.
  if (!kIsWeb) {
    try {
      // Via the service facade: cached/idempotent future shared with the
      // Quran screens' gate, word audio enabled, app digit conventions set.
      // A failure here is not fatal — the gate retries on screen open.
      await sl<QuranLibraryService>().ensureInitialized();
    } catch (e) {
      hisnPrint("Error initializing QuranLibrary: $e");
    }
  }

  // Consented background downloads (Mushaf fonts pack + azkar audio):
  // only run when the user previously picked "download in background"
  // (or downloaded manually). Fire-and-forget so startup never blocks.
  try {
    unawaited(sl<MushafFontsDownloadService>().maybeStartAutoDownload());
  } catch (e) {
    hisnPrint("MushafFonts auto-download start failed: $e");
  }
  try {
    unawaited(sl<AzkarSoundsDownloadService>().maybeStartAutoDownload());
  } catch (e) {
    hisnPrint("AzkarSounds auto-download start failed: $e");
  }

  try {
    await sl<LocalNotificationManager>().init();
    await sl<AdhanAudioService>().init();
  } catch (e) {
    hisnPrint(e);
  }

  // Audio routing last: pins Quran to the media stream and locks the
  // headset/Bluetooth media-button receiver down until Quran UI opens.
  // Skipped on web: media-button routing is Android-only, and hooking
  // the Quran player before the (deferred) library init throws.
  if (!kIsWeb) {
    try {
      await sl<AppAudioCoordinator>().init();
    } catch (e) {
      hisnPrint("Error initializing AppAudioCoordinator: $e");
    }
  }

  // Auto-sync prayer times and reschedule notifications on app start
  // Defer to next frame to avoid blocking the UI during startup
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      final prayerRepo = sl<PrayerTimesRepo>();
      final settings = prayerRepo.getSettings();
      await prayerRepo.schedulePrayerNotifications(settings);
      hisnPrint("Prayer times synced and rescheduled on app start.");
    } catch (e) {
      hisnPrint("Error scheduling prayer notifications: $e");
    }
  });

  // تشغيل إعدادات Firebase في الخلفية بدون تعطيل تشغيل التطبيق
  _setupFirebase();
}

Future<void> _setupFirebase() async {
  if (!PlatformExtension.isPhone) return;

  try {
    await Firebase.initializeApp();
    final messaging = FirebaseMessaging.instance;
    
    // طلب الإذن والاشتراك في المواضيع بدون انتظار (non-blocking)
    messaging.requestPermission();

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      hisnPrint("Got a message whilst in the foreground!");
      hisnPrint("Message data: ${message.data}");

      if (message.notification != null) {
        hisnPrint("Message also contained a notification: ${message.notification!.title}");
        
        sl<LocalNotificationManager>().showCustomNotification(
          title: message.notification!.title ?? '',
          body: message.notification!.body ?? '',
          payload: message.data['index']?.toString() ?? '',
        );
      }
    });

    // الاشتراك في المواضيع يتم في الخلفية ولا يعطل التطبيق عند فشل الاتصال
    messaging.subscribeToTopic('all');
    messaging.subscribeToTopic('info');
    messaging.subscribeToTopic('dev');

    // تسجيل توكن الجهاز في خادم لوحة التحكم (Cloudflare Worker) ليصل
    // تدوير التوكن. لا يحجب الإقلاع أبدًا (يفشل بصمت عند عدم الاتصال).
    unawaited(const FcmDeviceService().registerCurrentToken());
  } catch (e) {
    hisnPrint('Firebase init error: $e');
  }
}

// ignore: unreachable_member
Future phoneDeviceBars() async {
  if (kIsWeb) return;
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
}

// ignore: unreachable_member
Future initWindowsManager() async {
  if (!PlatformExtension.isDesktop) return;

  final window = WindowManager.instance.getCurrent();
  if (window == null) return;

  final size = sl<UIRepo>().desktopWindowSize;
  if (size != null) {
    window.setSize(size.toNative(), false);
  }
  window.center();
  window.titleBarStyle = TitleBarStyle.hidden;
  window.isWindowControlButtonsVisible = false;
  window.show();
  window.focus();
}

// ignore: unreachable_member
Future loadLocalizations() async {
  Locale? localeToSet = sl<ThemeRepo>().appLocale;
  final languageCode = PlatformExtension.languageCode;
  localeToSet ??= Locale.fromSubtags(languageCode: languageCode ?? "en");
  Intl.defaultLocale = localeToSet.languageCode;
  final s = await S.delegate.load(localeToSet);
  SX.init(s);
}
