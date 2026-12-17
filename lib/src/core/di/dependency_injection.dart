import 'package:get_it/get_it.dart';
import 'package:get_storage/get_storage.dart';
import 'package:muslim/src/core/utils/app_audio_coordinator.dart';
import 'package:muslim/src/core/utils/volume_button_manager.dart';
import 'package:muslim/src/core/values/constant.dart';
import 'package:muslim/src/features/alarms_manager/data/models/alarm_manager.dart';
import 'package:muslim/src/features/alarms_manager/data/models/local_notification_manager.dart';
import 'package:muslim/src/features/alarms_manager/data/repository/alarm_database_helper.dart';
import 'package:muslim/src/features/alarms_manager/data/repository/alarms_repo.dart';
import 'package:muslim/src/features/alarms_manager/presentation/controller/bloc/alarms_bloc.dart';
import 'package:muslim/src/features/azkar_filters/data/repository/azakr_filters_repo.dart';
import 'package:muslim/src/features/azkar_filters/presentation/controller/cubit/azkar_filters_cubit.dart';
import 'package:muslim/src/features/backup_restore/data/repository/backup_restore_repo.dart';
import 'package:muslim/src/features/backup_restore/presentation/controller/cubit/backup_restore_cubit.dart';
import 'package:muslim/src/features/bookmark/presentation/controller/bloc/bookmark_bloc.dart';
import 'package:muslim/src/features/duas/data/repository/duas_repo.dart';
import 'package:muslim/src/features/duas/presentation/controller/cubit/duas_cubit.dart';
import 'package:muslim/src/features/effects_manager/data/repository/effects_manager_repo.dart';
import 'package:muslim/src/features/effects_manager/presentation/controller/effects_manager.dart';
import 'package:muslim/src/features/fake_hadith/data/repository/fake_hadith_database_helper.dart';
import 'package:muslim/src/features/fake_hadith/presentation/controller/bloc/fake_hadith_bloc.dart';
import 'package:muslim/src/features/home/data/repository/commentary_db_helper.dart';
import 'package:muslim/src/features/home/data/repository/data_database_helper.dart';
import 'package:muslim/src/features/home/data/repository/hisn_db_helper.dart';
import 'package:muslim/src/features/home/data/repository/translation_db_helper.dart';
import 'package:muslim/src/features/home/presentation/controller/bloc/home_bloc.dart';
import 'package:muslim/src/features/home_search/domain/repository/search_repo.dart';
import 'package:muslim/src/features/home_search/presentation/controller/cubit/search_cubit.dart';
import 'package:muslim/src/features/onboarding/presentation/controller/cubit/onboard_cubit.dart';
import 'package:muslim/src/features/prayer_times/data/repository/adhan_audio_service.dart';
import 'package:muslim/src/features/prayer_times/data/repository/countdown_notification_service.dart';
import 'package:muslim/src/features/prayer_times/data/repository/ip_location_service.dart';
import 'package:muslim/src/features/prayer_times/data/repository/prayer_times_repo.dart';
import 'package:muslim/src/features/prayer_times/presentation/controller/prayer_times_bloc.dart';
import 'package:muslim/src/features/quran/data/repository/mushaf_fonts_download_service.dart';
import 'package:muslim/src/features/quran/data/repository/quran_library_service.dart';
import 'package:muslim/src/features/quran/data/repository/uthmani_repository.dart';
import 'package:muslim/src/features/settings/data/repository/app_settings_repo.dart';
import 'package:muslim/src/features/settings/data/repository/zikr_text_repo.dart';
import 'package:muslim/src/features/settings/presentation/controller/cubit/settings_cubit.dart';
import 'package:muslim/src/features/share_as_image/data/repository/share_as_image_repo.dart';
import 'package:muslim/src/features/share_as_image/presentation/controller/cubit/share_image_cubit.dart';
import 'package:muslim/src/features/showcase_tour/data/repository/showcase_tour_repo.dart';
import 'package:muslim/src/features/tally/data/repository/tally_database_helper.dart';
import 'package:muslim/src/features/tally/data/repository/tally_repo.dart';
import 'package:muslim/src/features/tally/presentation/controller/bloc/tally_bloc.dart';
import 'package:muslim/src/features/themes/data/repository/theme_repo.dart';
import 'package:muslim/src/features/themes/presentation/controller/cubit/theme_cubit.dart';
import 'package:muslim/src/features/ui/data/repository/local_repo.dart';
import 'package:muslim/src/features/update/data/repository/update_repo.dart';
import 'package:muslim/src/features/update/presentation/controller/update_cubit.dart';
import 'package:muslim/src/features/zikr_audio_player/data/repository/azkar_sounds_download_service.dart';
import 'package:muslim/src/features/zikr_audio_player/data/repository/zikr_audio_player_repo.dart';
import 'package:muslim/src/features/zikr_audio_player/presentation/controller/cubit/zikr_audio_player_cubit.dart';
import 'package:muslim/src/features/zikr_viewer/data/repository/zikr_viewer_repo.dart';
import 'package:muslim/src/features/zikr_viewer/presentation/controller/bloc/zikr_viewer_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';

final sl = GetIt.instance;

Future<void> initSL() async {
  ///MARK: Init storages
  sl.registerLazySingleton(() => GetStorage(kAppStorageKey));
  sl.registerLazySingleton(() => UIRepo(sl()));
  sl.registerLazySingleton(() => ThemeRepo(sl()));
  sl.registerLazySingleton(() => EffectsManagerRepo(sl()));
  sl.registerLazySingleton(() => ShareAsImageRepo(sl()));
  sl.registerLazySingleton(() => AppSettingsRepo(sl()));
  sl.registerLazySingleton(() => ShowcaseTourRepo(sl()));
  sl.registerLazySingleton(() => AlarmsRepo(sl()));
  sl.registerLazySingleton(() => ZikrTextRepo(sl()));
  sl.registerLazySingleton(() => ZikrViewerRepo(sl()));
  sl.registerLazySingleton(() => AzkarFiltersRepo(sl()));
  sl.registerLazySingleton(() => TallyRepo(sl()));
  sl.registerLazySingleton(() => SearchRepo(sl()));
  sl.registerLazySingleton(() => ZikrAudioPlayerRepo(sl()));
  sl.registerLazySingleton(() => UpdateRepo());
  sl.registerLazySingleton(() => DuasRepo(sl(), sl()));
  sl.registerLazySingleton(() => PrayerTimesRepo());
  sl.registerLazySingleton(() => AdhanAudioService());
  sl.registerLazySingleton(() => CountdownNotificationService());
  sl.registerLazySingleton<IPLocationService>(() => IPLocationService());

  ///MARK: Init Repo
  sl.registerLazySingleton(() => TallyDatabaseHelper());
  sl.registerLazySingleton(() => AlarmDatabaseHelper());
  sl.registerLazySingleton(() => UthmaniRepository());
  sl.registerLazySingleton(
    () => QuranLibraryService(settingsRepo: sl<AppSettingsRepo>()),
  );
  // Background pack downloads announce completion/failure with a
  // system notification (the services also toast when foregrounded).
  Future<void> packFinished({
    required String title,
    required String body,
    required bool success,
    required String payload,
  }) async {
    try {
      await sl<LocalNotificationManager>().showCustomNotification(
        title: title,
        body: body,
        payload: payload,
      );
    } catch (_) {}
  }

  sl.registerLazySingleton(
    () => MushafFontsDownloadService(
      settingsRepo: sl<AppSettingsRepo>(),
      finishedNotifier: ({required title, required body, required success}) => packFinished(
        title: title,
        body: body,
        success: success,
        payload: success ? 'fonts_done' : 'fonts_failed',
      ),
    ),
  );
  sl.registerLazySingleton(
    () => AzkarSoundsDownloadService(
      settingsRepo: sl<AppSettingsRepo>(),
      finishedNotifier: ({required title, required body, required success}) => packFinished(
        title: title,
        body: body,
        success: success,
        payload: success ? 'azkar_done' : 'azkar_failed',
      ),
    ),
  );
  sl.registerLazySingleton(() => UserDataDBHelper());
  sl.registerLazySingleton(() => HisnDBHelper());
  sl.registerLazySingleton(() => FakeHadithDBHelper(sl()));
  sl.registerLazySingleton(() => CommentaryDBHelper());
  sl.registerLazySingleton(() => TranslationDBHelper());
  sl.registerLazySingleton(
    () => BackupRestoreRepo(
      userDataDBHelper: sl(),
      tallyDatabaseHelper: sl(),
      alarmDatabaseHelper: sl(),
      fakeHadithDBHelper: sl(),
      box: sl(),
    ),
  );

  ///MARK: Init Manager
  sl.registerLazySingleton(() => EffectsManager(sl(), sl()));
  sl.registerLazySingleton(() => LocalNotificationManager());
  sl.registerFactory(() => AlarmManager(sl()));
  sl.registerLazySingleton(() => VolumeButtonManager());
  sl.registerLazySingleton(() => AppAudioCoordinator());
  final PackageInfo packageInfo = await PackageInfo.fromPlatform();
  sl.registerFactory<PackageInfo>(() => packageInfo);

  ///MARK: Init BLOC

  /// Singleton BLoC
  sl.registerLazySingleton(() => ThemeCubit(sl()));
  sl.registerLazySingleton(() => AlarmsBloc(sl(), sl(), sl(), sl()));
  sl.registerLazySingleton(() => BookmarkBloc(sl(), sl()));
  sl.registerLazySingleton(() => SettingsCubit(sl(), sl(), sl(), sl(), sl()));
  sl.registerLazySingleton(() => HomeBloc(sl(), sl(), sl(), sl(), sl(), sl(), sl()));
  sl.registerLazySingleton(() => SearchCubit(sl(), sl(), sl(), sl()));
  sl.registerLazySingleton(() => AzkarFiltersCubit(sl()));
  sl.registerLazySingleton(() => ZikrAudioPlayerCubit(sl(), sl()));
  sl.registerLazySingleton(() => PrayerTimesBloc(sl()));
  sl.registerLazySingleton(() => BackupRestoreCubit(repo: sl()));
  sl.registerLazySingleton(() => UpdateCubit(sl(), sl()));
  sl.registerLazySingleton(() => DuasCubit(sl()));

  /// Factory BLoC
  sl.registerFactory(() => OnboardCubit(sl(), sl()));
  sl.registerFactory(() => TallyBloc(sl(), sl(), sl(), sl()));
  sl.registerFactory(() => ShareImageCubit(sl()));
  sl.registerFactory(() => FakeHadithBloc(sl()));
  sl.registerFactory(
    () => ZikrViewerBloc(sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl()),
  );
}
