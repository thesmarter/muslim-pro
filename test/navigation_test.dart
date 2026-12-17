import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/features/alarms_manager/presentation/controller/bloc/alarms_bloc.dart';
import 'package:muslim/src/features/home/data/data_source/app_dashboard_tabs.dart';
import 'package:muslim/src/features/home/presentation/controller/bloc/home_bloc.dart';
import 'package:muslim/src/features/home/presentation/screens/home_screen.dart';
import 'package:muslim/src/features/prayer_times/presentation/controller/prayer_times_bloc.dart';
import 'package:muslim/src/features/prayer_times/presentation/controller/prayer_times_state.dart';
import 'package:muslim/src/features/showcase_tour/data/repository/showcase_tour_repo.dart';
import 'package:muslim/src/features/themes/data/models/theme_brightness_mode_enum.dart';
import 'package:muslim/src/features/themes/presentation/controller/cubit/theme_cubit.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';

class MockHomeBloc extends Mock implements HomeBloc {}
class MockAlarmsBloc extends Mock implements AlarmsBloc {}
class MockThemeCubit extends Mock implements ThemeCubit {}
class MockPrayerTimesBloc extends Mock implements PrayerTimesBloc {}
class MockShowcaseTourRepo extends Mock implements ShowcaseTourRepo {}

void main() {
  late MockHomeBloc mockHomeBloc;
  late MockAlarmsBloc mockAlarmsBloc;
  late MockThemeCubit mockThemeCubit;
  late MockPrayerTimesBloc mockPrayerTimesBloc;
  late MockShowcaseTourRepo mockShowcaseRepo;

  setUpAll(() {
    registerFallbackValue(const HomeStartEvent());
    registerFallbackValue(AlarmsStartEvent());
  });

  setUp(() async {
    await GetIt.instance.reset();
    mockHomeBloc = MockHomeBloc();
    mockAlarmsBloc = MockAlarmsBloc();
    mockThemeCubit = MockThemeCubit();
    mockPrayerTimesBloc = MockPrayerTimesBloc();
    mockShowcaseRepo = MockShowcaseTourRepo();

    final arrangement = List.generate(appDashboardTabs.length, (index) => index);

    when(() => mockHomeBloc.state).thenReturn(HomeLoadedState(
      titles: const [],
      bookmarkedContents: const [],
      isSearching: false,
      dashboardArrangement: arrangement,
      freqFilters: const [],
      bookmarkedTitlesIds: const [],
    ));
    when(() => mockHomeBloc.stream).thenAnswer((_) => const Stream.empty());

    when(() => mockAlarmsBloc.state).thenReturn(AlarmsLoadingState());
    when(() => mockAlarmsBloc.stream).thenAnswer((_) => const Stream.empty());

    when(() => mockThemeCubit.state).thenReturn(const ThemeState(
      color: Colors.green,
      deviceBrightness: Brightness.light,
      useMaterial3: true,
      backgroundColor: Colors.white,
      overrideBackgroundColor: false,
      useOldTheme: false,
      fontFamily: 'Roboto',
      locale: Locale('en'),
      themeBrightnessMode: ThemeBrightnessModeEnum.system,
    ));
    when(() => mockThemeCubit.stream).thenAnswer((_) => const Stream.empty());

    when(() => mockPrayerTimesBloc.state)
        .thenReturn(const PrayerTimesState());
    when(() => mockPrayerTimesBloc.stream)
        .thenAnswer((_) => const Stream.empty());

    // Mark the showcase tour completed so no overlay tour starts during pump.
    when(() => mockShowcaseRepo.isTourCompleted).thenReturn(true);

    final sl = GetIt.instance;
    sl.allowReassignment = true;
    sl.registerLazySingleton<HomeBloc>(() => mockHomeBloc);
    sl.registerLazySingleton<AlarmsBloc>(() => mockAlarmsBloc);
    sl.registerLazySingleton<ThemeCubit>(() => mockThemeCubit);
    sl.registerLazySingleton<ShowcaseTourRepo>(() => mockShowcaseRepo);
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  testWidgets('Pressing back on non-zero tab should navigate to tab 0',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        locale: const Locale('en'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<HomeBloc>.value(value: mockHomeBloc),
            BlocProvider<AlarmsBloc>.value(value: mockAlarmsBloc),
            BlocProvider<ThemeCubit>.value(value: mockThemeCubit),
            BlocProvider<PrayerTimesBloc>.value(value: mockPrayerTimesBloc),
          ],
          child: const DashboardScreen(),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // DashboardScreen (the body of HomeScreen) now uses PersistentTabView
    // (not TabBarView). ZoomDrawer/SideMenu are intentionally bypassed here:
    // they need PackageInfo/GetStorage and trigger debug ListTile assertions
    // that can't run headless without touching lib/. DashboardScreen still
    // exercises the real tab back-navigation (PersistentTabView + history).
    final persistentTabView =
        tester.widget<PersistentTabView>(find.byType(PersistentTabView));
    final navController = persistentTabView.controller!;
    expect(navController.index, 0);

    // Change tab to 1.
    navController.jumpToTab(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(navController.index, 1);

    // Simulate system back button via the real WidgetsApp back dispatch.
    // This exercises PopScope inside PersistentTabView (jumpToPreviousTab),
    // instead of being a commented-out false-positive.
    // (WidgetsAppState is private in current Flutter, so use dynamic.)
    final dynamic widgetsAppState = tester.state(find.byType(WidgetsApp));
    await widgetsAppState.didPopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Should be back at tab 0.
    expect(navController.index, 0);
  });

  testWidgets('Tally FAB shows only on the main azkar tab', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        locale: const Locale('en'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<HomeBloc>.value(value: mockHomeBloc),
            BlocProvider<AlarmsBloc>.value(value: mockAlarmsBloc),
            BlocProvider<ThemeCubit>.value(value: mockThemeCubit),
            BlocProvider<PrayerTimesBloc>.value(value: mockPrayerTimesBloc),
          ],
          child: const DashboardScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final navController =
        tester.widget<PersistentTabView>(find.byType(PersistentTabView)).controller!;
    expect(navController.index, 0);
    expect(find.byType(FloatingActionButton), findsOneWidget);

    navController.jumpToTab(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(FloatingActionButton), findsNothing);

    navController.jumpToTab(0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  WidgetDashboardHarness dashboardHarness({Locale locale = const Locale('en')}) {
    return WidgetDashboardHarness(
      mockHomeBloc: mockHomeBloc,
      mockAlarmsBloc: mockAlarmsBloc,
      mockThemeCubit: mockThemeCubit,
      mockPrayerTimesBloc: mockPrayerTimesBloc,
      locale: locale,
    );
  }

  testWidgets(
      'Reordering tabs: icon follows the tab, not its position',
      (tester) async {
    // Swap the first two tabs: favorites_content moves to position 0.
    when(() => mockHomeBloc.state).thenReturn(const HomeLoadedState(
      titles: [],
      bookmarkedContents: [],
      isSearching: false,
      dashboardArrangement: [1, 0, 2, 3, 4, 5],
      freqFilters: [],
      bookmarkedTitlesIds: [],
    ));

    await tester.pumpWidget(dashboardHarness().build());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Position 0 now hosts favorites_content: its ACTIVE icon (favorite)
    // and its label must show. With the old position-based bug, position 0
    // kept the menu_book icon while showing the favorites label/screen.
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    expect(find.byIcon(Icons.menu_book_rounded), findsNothing);
    expect(find.text('favorites'), findsOneWidget);
  });

  testWidgets('Tab labels update when the locale changes', (tester) async {
    await tester.pumpWidget(dashboardHarness().build());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Index'), findsOneWidget);

    // Same widget tree/state, new locale: cached tab titles must refresh.
    await tester.pumpWidget(
      dashboardHarness(locale: const Locale('ar')).build(),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('الفهرس'), findsOneWidget);
    expect(find.text('Index'), findsNothing);
  });

  testWidgets('System back leaves non-home tabs before exiting the app',
      (tester) async {
    final calls = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    });

    await tester.pumpWidget(dashboardHarness().build());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final persistentTabView =
        tester.widget<PersistentTabView>(find.byType(PersistentTabView));
    final navController = persistentTabView.controller!;
    navController.jumpToTab(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(navController.index, 1);

    final dynamic widgetsAppState = tester.state(find.byType(WidgetsApp));

    // Back from another tab returns to the previous tab, never exits.
    // ignore: avoid_dynamic_calls
    await widgetsAppState.didPopRoute();
    await tester.pumpAndSettle();
    expect(navController.index, 0);
    expect(
      calls.where((c) => c.method == 'SystemNavigator.pop'),
      isEmpty,
    );

    // Back on the main tab with an empty tab history asks for confirmation
    // instead of exiting the app immediately.
    // ignore: avoid_dynamic_calls
    await widgetsAppState.didPopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Exit app?'), findsOneWidget);
    expect(
      find.text('Are you sure you want to close the app?'),
      findsOneWidget,
    );
    expect(
      calls.where((c) => c.method == 'SystemNavigator.pop'),
      isEmpty,
    );

    // Cancelling keeps the app open and dismisses the dialog.
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Cancel'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(
      calls.where((c) => c.method == 'SystemNavigator.pop'),
      isEmpty,
    );

    // Back again re-asks; confirming now exits the app.
    // ignore: avoid_dynamic_calls
    await widgetsAppState.didPopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Exit app?'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Close'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      calls.where((c) => c.method == 'SystemNavigator.pop'),
      hasLength(1),
    );
  });
}

class WidgetDashboardHarness {
  final MockHomeBloc mockHomeBloc;
  final MockAlarmsBloc mockAlarmsBloc;
  final MockThemeCubit mockThemeCubit;
  final MockPrayerTimesBloc mockPrayerTimesBloc;
  final Locale locale;

  const WidgetDashboardHarness({
    required this.mockHomeBloc,
    required this.mockAlarmsBloc,
    required this.mockThemeCubit,
    required this.mockPrayerTimesBloc,
    required this.locale,
  });

  Widget build() {
    return MaterialApp(
      localizationsDelegates: S.localizationsDelegates,
      supportedLocales: S.supportedLocales,
      locale: locale,
      home: MultiBlocProvider(
        providers: [
          BlocProvider<HomeBloc>.value(value: mockHomeBloc),
          BlocProvider<AlarmsBloc>.value(value: mockAlarmsBloc),
          BlocProvider<ThemeCubit>.value(value: mockThemeCubit),
          BlocProvider<PrayerTimesBloc>.value(value: mockPrayerTimesBloc),
        ],
        child: const DashboardScreen(),
      ),
    );
  }
}
