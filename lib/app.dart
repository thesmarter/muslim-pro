import 'dart:async';
import 'dart:ui' as ui;

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/scroll_behavior.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/extensions/extension_platform.dart';
import 'package:muslim/src/core/functions/print.dart';
import 'package:muslim/src/core/shared/dialogs/exit_app_dialog.dart';
import 'package:muslim/src/features/alarms_manager/data/models/local_notification_manager.dart';
import 'package:muslim/src/features/alarms_manager/presentation/controller/bloc/alarms_bloc.dart';
import 'package:muslim/src/features/azkar_filters/presentation/controller/cubit/azkar_filters_cubit.dart';
import 'package:muslim/src/features/backup_restore/presentation/controller/cubit/backup_restore_cubit.dart';
import 'package:muslim/src/features/bookmark/presentation/controller/bloc/bookmark_bloc.dart';
import 'package:muslim/src/features/duas/presentation/controller/cubit/duas_cubit.dart';
import 'package:muslim/src/features/home/presentation/controller/bloc/home_bloc.dart';
import 'package:muslim/src/features/home/presentation/screens/home_screen.dart';
import 'package:muslim/src/features/home_search/presentation/controller/cubit/search_cubit.dart';
import 'package:muslim/src/features/onboarding/presentation/components/splash_screen.dart';
import 'package:muslim/src/features/onboarding/presentation/screens/language_selection_screen.dart';
import 'package:muslim/src/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:muslim/src/features/prayer_times/presentation/controller/prayer_times_bloc.dart';
import 'package:muslim/src/features/settings/data/repository/app_settings_repo.dart';
import 'package:muslim/src/features/settings/presentation/controller/cubit/settings_cubit.dart';
import 'package:muslim/src/features/themes/data/models/theme_brightness_mode_enum.dart';
import 'package:muslim/src/features/themes/presentation/components/theme_selection_dialog.dart';
import 'package:muslim/src/features/themes/presentation/controller/cubit/theme_cubit.dart';
import 'package:muslim/src/features/ui/presentation/components/desktop_window_wrapper.dart';
import 'package:muslim/src/features/update/presentation/controller/update_cubit.dart';
import 'package:muslim/src/features/update/presentation/screens/force_update_screen.dart';
import 'package:muslim/src/features/zikr_audio_player/presentation/controller/cubit/zikr_audio_player_cubit.dart';
import 'package:package_info_plus/package_info_plus.dart';

class App extends StatefulWidget {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  const App({super.key});

  @override
  AppState createState() => AppState();
}

class AppState extends State<App> {
  bool _migrationDialogShown = false;
  Timer? _splashTimer;
  Timer? _splashSafetyTimer;

  /// True once the designed splash has been visible for its minimum time.
  bool _splashElapsed = false;

  /// True when the safety cap is hit: never trap the user behind the splash.
  bool _splashSkipped = false;

  /// How long the splash must stay on screen once it is actually painted.
  ///
  /// The timer is re-armed from the first *rasterized* frame: on a cold start
  /// the engine can take seconds before presenting its first frame (shader
  /// compilation, debug mode), so a timer started in [initState] expired
  /// before the splash was ever visible — the splash appeared to be skipped.
  // Web loads fast and has no store-update to show off, so a long
  // artificial splash just feels like slowness there.
  static const Duration _splashMinVisibleWeb = Duration(milliseconds: 600);
  static const Duration _splashMinVisibleNative = Duration(milliseconds: 1500);
  static const Duration _splashMinVisible = kIsWeb ? _splashMinVisibleWeb : _splashMinVisibleNative;

  /// Hard cap so a slow or failed data load can never block the app.
  static const Duration _splashMaxVisible = Duration(seconds: 8);

  @override
  void initState() {
    super.initState();
    _initNotifications();
    // Fallback (and widget-test) timer; re-armed on the first painted frame.
    _splashTimer = Timer(_splashMinVisible, _markSplashElapsed);
    _splashSafetyTimer = Timer(_splashMaxVisible, _skipSplash);
    WidgetsBinding.instance.addTimingsCallback(_onFrameTimings);
    Future.delayed(const Duration(seconds: 6), () {
      try {
        App.navigatorKey.currentContext?.read<UpdateCubit>().checkForUpdate();
      } catch (_) {}
    });
  }

  void _onFrameTimings(List<ui.FrameTiming> timings) {
    final painted = timings.any(
      (timing) => timing.timestampInMicroseconds(ui.FramePhase.rasterFinish) > 0,
    );
    if (!painted) return;
    WidgetsBinding.instance.removeTimingsCallback(_onFrameTimings);
    if (_splashElapsed) return;
    // Restart the minimum visible time from the moment pixels reached screen.
    _splashTimer?.cancel();
    _splashTimer = Timer(_splashMinVisible, _markSplashElapsed);
  }

  void _markSplashElapsed() {
    if (!mounted || _splashElapsed) return;
    setState(() => _splashElapsed = true);
  }

  void _skipSplash() {
    if (!mounted || _splashSkipped) return;
    setState(() {
      _splashElapsed = true;
      _splashSkipped = true;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeTimingsCallback(_onFrameTimings);
    _splashTimer?.cancel();
    _splashSafetyTimer?.cancel();
    super.dispose();
  }

  SplashBrightnessMode _splashBrightnessMode(ThemeBrightnessModeEnum mode) {
    return switch (mode) {
      ThemeBrightnessModeEnum.light => SplashBrightnessMode.light,
      ThemeBrightnessModeEnum.dark => SplashBrightnessMode.dark,
      ThemeBrightnessModeEnum.system => SplashBrightnessMode.system,
    };
  }

  Future<void> _initNotifications() async {
    try {
      final notificationManager = sl<LocalNotificationManager>();
      notificationManager.initNavigationChannel();

      // Handle a notification tap that cold-started the app as early as
      // possible, before any other work that could delay or fail.
      try {
        final initialPayload = await notificationManager.getInitialNotificationPayload();
        if (initialPayload != null && initialPayload.isNotEmpty) {
          notificationManager.handleNativePayload(initialPayload);
        }
      } catch (e) {
        hisnPrint(e);
      }

      notificationManager.handleLaunchNotification();

      try {
        final isAllowed = await notificationManager.isPermissionGranted();
        if (isAllowed) {
          await notificationManager.appOpenNotification();
        }
      } catch (e) {
        hisnPrint(e);
      }
    } catch (e) {
      hisnPrint(e);
    }
  }

  /// Whether the first screen after the splash needs the home dashboard data.
  bool get _needsHomeData {
    final settings = sl<AppSettingsRepo>();
    if (!settings.isLanguageChosen) return false;
    // Web has no store-update/what's-new flow (redeploys update it),
    // so only the language gate stands between splash and home.
    if (kIsWeb) return true;
    return settings.currentVersion == sl<PackageInfo>().version;
  }

  /// The first real screen shown once the splash is gone.
  Widget _firstScreen() {
    final settings = sl<AppSettingsRepo>();
    if (!settings.isLanguageChosen) return const LanguageSelectionScreen();
    // Web: skip the store-style "what's new" onboarding — a redeploy
    // is the update, there is nothing new to announce per version.
    if (!kIsWeb && settings.currentVersion != sl<PackageInfo>().version) {
      return const OnBoardingScreen();
    }
    return const HomeScreen();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<SettingsCubit>()),
        BlocProvider(create: (_) => sl<ThemeCubit>()),
        BlocProvider(create: (_) => sl<AzkarFiltersCubit>()),
        BlocProvider(create: (_) => sl<AlarmsBloc>()..add(AlarmsStartEvent())),
        BlocProvider(
          create: (_) => sl<BookmarkBloc>()..add(BookmarkStartEvent()),
        ),
        BlocProvider(
          // Eager: load the dashboard while the splash is on screen so the
          // splash hands over to a ready home instead of a bare spinner.
          lazy: false,
          create: (_) => sl<HomeBloc>()..add(const HomeStartEvent()),
        ),
        BlocProvider(create: (context) => sl<SearchCubit>()..start()),
        BlocProvider(create: (_) => sl<ZikrAudioPlayerCubit>()),
        BlocProvider(create: (_) => sl<BackupRestoreCubit>()),
        BlocProvider(create: (_) => sl<UpdateCubit>()),
        BlocProvider(create: (_) => sl<PrayerTimesBloc>()),
        BlocProvider(create: (_) => sl<DuasCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, state) {
          return MaterialApp(
            navigatorKey: App.navigatorKey,
            onGenerateTitle: (context) => S.of(context).elmoslemPro,
            scrollBehavior: AppScrollBehavior(),
            locale: state.locale,
            supportedLocales: S.supportedLocales,
            localizationsDelegates: S.localizationsDelegates,
            localeResolutionCallback: (locale, supportedLocales) {
              if (locale != null) {
                for (final supported in supportedLocales) {
                  if (supported.languageCode == locale.languageCode) {
                    return supported;
                  }
                }
              }
              // Fall back to the app's default language (Arabic), not
              // supportedLocales.first: generated locales are sorted
              // alphabetically (am, ar, en, ...), so `.first` would
              // silently switch unsupported devices to Amharic.
              return const Locale('ar');
            },
            debugShowCheckedModeBanner: false,
            theme: state.theme,
            navigatorObservers: [BotToastNavigatorObserver()],
            builder: (context, child) {
              if (!_migrationDialogShown) {
                final themeCubit = context.read<ThemeCubit>();
                if (themeCubit.shouldShowThemeSelection) {
                  _migrationDialogShown = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    final nav = App.navigatorKey.currentState;
                    if (nav != null) {
                      nav.push(
                        DialogRoute(
                          context: nav.context,
                          barrierDismissible: false,
                          builder: (_) => const ThemeSelectionDialog(),
                        ),
                      );
                    }
                  });
                }
              }

              // Bridge mui ThemeData/localizations to legacy
              // package:flutter/material.dart widgets in third-party packages.
              // ignore: deprecated_member_use
              return MaterialUiCompatibilityBridge(
                child: BlocBuilder<UpdateCubit, UpdateState>(
                  builder: (context, updateState) {
                    if (updateState is ForceUpdateRequired) {
                      return ForceUpdateScreen(
                        updateInfo: updateState.updateInfo,
                      );
                    }

                    if (updateState is OptionalUpdateAvailable) {
                      return ForceUpdateScreen(
                        updateInfo: updateState.updateInfo,
                        canDismiss: true,
                      );
                    }

                    if (PlatformExtension.isDesktop) {
                      final botToastBuilder = BotToastInit();
                      return DesktopWindowWrapper(
                        child: botToastBuilder(context, child),
                      );
                    }
                    return child ?? const SizedBox();
                  },
                ),
              );
            },
            home: BlocBuilder<HomeBloc, HomeState>(
              builder: (context, homeState) {
                // Keep the designed splash up until the first screen has its
                // data, otherwise a plain loading spinner flashes right after
                // it (cold start DB work).
                final homeReady = !_needsHomeData || homeState is HomeLoadedState;
                final showSplash = !_splashSkipped && (!_splashElapsed || !homeReady);

                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 450),
                  child: showSplash
                      ? KeyedSubtree(
                          key: const ValueKey('splash'),
                          // Builder: localizations only exist below MaterialApp.
                          // Splash is a root screen: confirm before exiting.
                          child: ExitConfirmPopScope(
                            child: Builder(
                              builder: (context) => AutoSplashScreen(
                                brightnessMode: _splashBrightnessMode(state.themeBrightnessMode),
                                appTitle: S.of(context).elmoslemPro,
                                tagline: S.of(context).splashTagline,
                              ),
                            ),
                          ),
                        )
                      : KeyedSubtree(
                          key: const ValueKey('home'),
                          child: _firstScreen(),
                        ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
