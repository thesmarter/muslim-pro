import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:muslim/src/features/duas/data/models/dua_item.dart';
import 'package:muslim/src/features/duas/data/repository/duas_repo.dart';
import 'package:muslim/src/features/duas/presentation/controller/cubit/duas_cubit.dart';

class MockDuasRepo extends Mock implements DuasRepo {}

DbDua _remote(String title, String category) => DbDua(
  id: title.hashCode,
  remoteId: 'r-$title',
  title: title,
  text: 'text of $title',
  category: category,
  origin: DuaOrigin.remote,
);

DbDua _user(String title, String category) => DbDua(
  id: title.hashCode,
  title: title,
  text: 'text of $title',
  category: category,
  origin: DuaOrigin.user,
);

void main() {
  late MockDuasRepo mockRepo;
  late DuasCubit cubit;

  final sample = [
    _remote('remote anxiety', 'anxiety'),
    _remote('remote general', 'general'),
    _user('my anxiety dua', 'anxiety'),
    _user('my travel dua', 'travel'),
  ];

  setUpAll(() {
    registerFallbackValue(false);
    registerFallbackValue('');
  });

  setUp(() {
    mockRepo = MockDuasRepo();
    when(() => mockRepo.loadAll()).thenAnswer((_) async => sample);
    when(() => mockRepo.reload()).thenAnswer((_) async => sample);
    when(
      () => mockRepo.syncFromRemote(force: any(named: 'force')),
    ).thenAnswer((_) async => false);
    cubit = DuasCubit(mockRepo);
  });

  tearDown(() async {
    await cubit.close();
  });

  Future<DuasLoadedState> _loaded() async {
    await cubit.load();
    // Let the background sync settle.
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    return cubit.state as DuasLoadedState;
  }

  test('load emits all duas and starts a background sync', () async {
    final state = await _loaded();

    expect(state.duas, sample);
    expect(state.visibleDuas, hasLength(4));
    expect(state.isSyncing, isFalse);
    verify(() => mockRepo.syncFromRemote(force: any(named: 'force'))).called(1);
  });

  test('origin filter shows only remote or user duas', () async {
    await _loaded();

    cubit.setOriginFilter(DuaOriginFilter.user);
    var state = cubit.state as DuasLoadedState;
    expect(state.visibleDuas.map((d) => d.title), [
      'my anxiety dua',
      'my travel dua',
    ]);
    // Category filter resets when switching origin.
    expect(state.categoryKey, isNull);

    cubit.setOriginFilter(DuaOriginFilter.remote);
    state = cubit.state as DuasLoadedState;
    expect(state.visibleDuas.map((d) => d.title), [
      'remote anxiety',
      'remote general',
    ]);
  });

  test('category and query filters compose with origin filter', () async {
    await _loaded();

    cubit.setCategory('anxiety');
    var state = cubit.state as DuasLoadedState;
    expect(state.visibleDuas.map((d) => d.title), [
      'remote anxiety',
      'my anxiety dua',
    ]);
    expect(state.availableCategories, containsAll(['anxiety', 'general', 'travel']));

    cubit.setQuery('my travel');
    state = cubit.state as DuasLoadedState;
    // 'my travel' matches title of travel dua, but category=anxiety excludes it.
    expect(state.visibleDuas, isEmpty);

    cubit.setCategory(null);
    state = cubit.state as DuasLoadedState;
    expect(state.visibleDuas.map((d) => d.title), ['my travel dua']);
  });

  test('addUserDua delegates to repo and reloads', () async {
    await _loaded();

    when(
      () => mockRepo.addUserDua(
        title: any(named: 'title'),
        text: any(named: 'text'),
        category: any(named: 'category'),
      ),
    ).thenAnswer(
      (_) async => _user('brand new', 'general'),
    );

    final created = await cubit.addUserDua(
      title: 'brand new',
      text: 'text of brand new',
      category: 'general',
    );

    expect(created.title, 'brand new');
    verify(
      () => mockRepo.addUserDua(
        title: 'brand new',
        text: 'text of brand new',
        category: 'general',
      ),
    ).called(1);
    verify(() => mockRepo.reload()).called(greaterThan(0));
  });

  test('refresh forces sync and returns its result', () async {
    await _loaded();
    when(
      () => mockRepo.syncFromRemote(force: any(named: 'force')),
    ).thenAnswer((_) async => true);

    final updated = await cubit.refresh();

    expect(updated, isTrue);
    final state = cubit.state as DuasLoadedState;
    expect(state.isSyncing, isFalse);
    expect(state.duas, sample);
  });
}
