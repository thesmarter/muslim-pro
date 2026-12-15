import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/features/duas/data/models/dua_item.dart';
import 'package:muslim/src/features/duas/data/repository/duas_repo.dart';
import 'package:muslim/src/features/duas/presentation/controller/cubit/duas_cubit.dart';
import 'package:muslim/src/features/duas/presentation/screens/duas_screen.dart';
import 'package:muslim/src/features/showcase_tour/presentation/showcase_tour_coordinator.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:showcaseview/showcaseview.dart';

class MockDuasRepo extends Mock implements DuasRepo {}

const _remoteDua = DbDua(
  id: 1,
  remoteId: 'r-sample',
  title: 'دعاء تجريبي مأثور',
  text: 'نص الدعاء المأثور التجريبي الكامل هنا',
  category: 'anxiety',
  source: 'سنن الترمذي',
  hadithGrade: 'صحيح',
  referenceNumber: 'الترمذي 3524',
  sourceType: DuaSourceType.hadith,
  origin: DuaOrigin.remote,
);

const _userDua = DbDua(
  id: 2,
  title: 'دعائي الخاص',
  text: 'نص دعائي الخاص الكامل هنا',
  origin: DuaOrigin.user,
);

void main() {
  late MockDuasRepo mockRepo;
  late DuasCubit cubit;

  setUpAll(() {
    registerFallbackValue(false);
    registerFallbackValue('');
  });

  setUp(() {
    mockRepo = MockDuasRepo();
    when(() => mockRepo.loadAll()).thenAnswer((_) async => [_remoteDua, _userDua]);
    when(() => mockRepo.reload()).thenAnswer((_) async => [_remoteDua, _userDua]);
    when(
      () => mockRepo.syncFromRemote(force: any(named: 'force')),
    ).thenAnswer((_) async => false);
    when(
      () => mockRepo.addUserDua(
        title: any(named: 'title'),
        text: any(named: 'text'),
        category: any(named: 'category'),
      ),
    ).thenAnswer(
      (_) async => _userDua,
    );
    cubit = DuasCubit(mockRepo);
  });

  tearDown(() async {
    await cubit.close();
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    // DuasScreen hosts showcase tour targets (add button / editor), which
    // require a registered ShowcaseView.
    ShowcaseView.register(
      overlayColor: Colors.black,
      overlayOpacity: 0.6,
      skipIfTargetNotPresent: true,
    );
    // Tall-enough surface so the editor bottom sheet fits entirely.
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: BlocProvider<DuasCubit>.value(
          value: cubit,
          child: const Scaffold(body: DuasScreen()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('shows duas, opens viewer on tap', (tester) async {
    await pumpScreen(tester);

    expect(find.text('دعاء تجريبي مأثور'), findsOneWidget);
    expect(find.text('دعائي الخاص'), findsOneWidget);
    expect(find.text('أدعية مأثورة'), findsWidgets);
    expect(find.text('أدعيتي'), findsWidgets);

    await tester.tap(find.text('دعائي الخاص'));
    await tester.pumpAndSettle();

    // Viewer: full text + user-only edit/delete actions.
    expect(find.text('نص دعائي الخاص الكامل هنا'), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);
  });

  testWidgets('remote duas have no edit/delete actions in viewer', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.text('دعاء تجريبي مأثور'));
    await tester.pumpAndSettle();

    expect(find.text('نص الدعاء المأثور التجريبي الكامل هنا'), findsOneWidget);
    expect(find.text('سنن الترمذي'), findsOneWidget);
    // New catalog fields are shown in the viewer.
    expect(find.text('الترمذي 3524'), findsOneWidget);
    expect(find.text('حديث'), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
  });

  testWidgets('origin filter narrows the list to user duas only', (
    tester,
  ) async {
    await pumpScreen(tester);

    // SegmentedButton segment for "my duas" — tapping its label.
    await tester.tap(find.text('أدعيتي').first);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('دعائي الخاص'), findsOneWidget);
    expect(find.text('دعاء تجريبي مأثور'), findsNothing);
  });

  testWidgets('editor validates required fields then adds via cubit', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.text('إضافة دعاء'));
    await tester.pumpAndSettle();

    expect(find.text('عنوان الدعاء'), findsWidgets);

    // Submit empty -> required-field errors.
    await tester.tap(find.widgetWithText(FilledButton, 'إضافة'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('هذا الحقل مطلوب ولا يجب أن يكون فارغا'), findsNWidgets(2));

    // Fill title + text, submit again.
    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.first, 'دعاء جديد من الاختبار');
    await tester.enterText(fields.last, 'نص الدعاء الجديد');
    await tester.pump();

    await tester.tap(find.widgetWithText(FilledButton, 'إضافة'));
    await tester.pumpAndSettle();

    verify(
      () => mockRepo.addUserDua(
        title: 'دعاء جديد من الاختبار',
        text: 'نص الدعاء الجديد',
        category: any(named: 'category'),
      ),
    ).called(1);

    // Sheet closed, back on the list.
    expect(find.text('عنوان الدعاء'), findsNothing);
    expect(find.text('دعائي الخاص'), findsOneWidget);
  });

  testWidgets(
    'tour opens the editor after the add button step and closes it after the editor step',
    (tester) async {
      await pumpScreen(tester);

      final coordinator = ShowcaseTourCoordinator.instance;
      final navController = PersistentTabController();
      addTearDown(navController.dispose);
      addTearDown(coordinator.dispose);
      coordinator.initialize(
        persistentNavController: navController,
        azkarTabIndex: 0,
        favoritesTitlesTabIndex: 0,
        favoritesZikrTabIndex: 0,
        duasTabIndex: 0,
      );
      coordinator.setContext(tester.element(find.byType(DuasScreen)));

      final sv = ShowcaseView.get();
      sv.addOnStartCallback(
        (index, key) => coordinator.onTourStart(index, key),
      );
      sv.addOnCompleteCallback(
        (index, key) => coordinator.onTourComplete(index, key),
      );
      sv.addOnDismissCallback((key) => coordinator.onTourDismiss(key));

      sv.startShowCase([
        ShowcaseTourKeys.duasAddBtn,
        ShowcaseTourKeys.duasAddScreen,
      ]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Step 1: the add-dua button on the duas tab.
      expect(find.text('زر إضافة دعاء'), findsOneWidget);

      // Completing the button step opens the real add-dua editor and moves
      // the tour to the editor step.
      sv.next();
      await tester.pump(const Duration(milliseconds: 500));
      // Pump in small steps so frames (sheet build, tour overlay) are
      // produced between timer firings, like in the running app.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('عنوان الدعاء'), findsWidgets);
      expect(find.text('شاشة إضافة دعاء'), findsOneWidget);

      // Completing the editor step closes the sheet again.
      sv.next();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('عنوان الدعاء'), findsNothing);
    },
  );
}
