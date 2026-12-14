import 'dart:async';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/scroll_behavior.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/extensions/extension_platform.dart';
import 'package:muslim/src/core/functions/print.dart';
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
  bool _showSplash = true;
  Timer? _splashTimer;

  static const Duration _splashDuration = Duration(milliseconds: 1400);

  @override
  void initState() {
    super.initState();
    _initNotifications();
    _splashTimer = Timer(_splashDuration, () {
      if (mounted) {
        setState(() => _showSplash = false);
      }
    });
    Future.delayed(const Duration(seconds: 6), () {
      try {
        App.navigatorKey.currentContext?.read<UpdateCubit>().checkForUpdate();
      } catch (_) {}
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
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
        BlocProvider(create: (_) => sl<HomeBloc>()..add(const HomeStartEvent())),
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
              return locale != null && supportedLocales.contains(locale)
                  ? locale
                  : supportedLocales.first;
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
            home: AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              child: _showSplash
                  ? KeyedSubtree(
                      key: const ValueKey('splash'),
                      child: AutoSplashScreen(
                        brightnessMode: _splashBrightnessMode(state.themeBrightnessMode),
                      ),
                    )
                  : KeyedSubtree(
                      key: const ValueKey('home'),
                      child: !sl<AppSettingsRepo>().isLanguageChosen
                          ? const LanguageSelectionScreen()
                          : sl<AppSettingsRepo>().currentVersion != sl<PackageInfo>().version
                          ? const OnBoardingScreen()
                          : const HomeScreen(),
                    ),
            ),
          );
        },
      ),
    );
  }
}
