import 'dart:async';

import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/features/showcase_tour/data/repository/showcase_tour_repo.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:showcaseview/showcaseview.dart';

class ShowcaseTourKeys {
  static final welcome = GlobalKey();
  static final searchBtn = GlobalKey();
  static final azkarTab = GlobalKey();
  static final favoritesTitlesTab = GlobalKey();
  static final favoritesZikrTab = GlobalKey();
  static final quranTab = GlobalKey();
  static final prayerTab = GlobalKey();
  static final duasTab = GlobalKey();
  static final duasAddBtn = GlobalKey();
  static final duasAddScreen = GlobalKey();
  static final fabTally = GlobalKey();
  static final settingsBtn = GlobalKey();
  static final drawerTally = GlobalKey();
  static final drawerQuran = GlobalKey();
  static final drawerFakeHadith = GlobalKey();
  static final drawerSettings = GlobalKey();
  static final drawerMore = GlobalKey();
}

class ShowcaseTourCoordinator {
  ShowcaseTourCoordinator._();

  static final _instance = ShowcaseTourCoordinator._();
  static ShowcaseTourCoordinator get instance => _instance;

  PersistentTabController? _navController;
  int _azkarTabIndex = 0;
  int _favoritesTitlesTabIndex = 0;
  int _favoritesZikrTabIndex = 0;
  int _duasTabIndex = 0;
  bool _initialized = false;
  BuildContext? _appContext;

  /// Registered by the duas tab while it is alive: opens the add-dua editor
  /// bottom sheet. Lets the tour show the editor step without reaching into
  /// the tab's private state.
  Future<void> Function()? _duaAddOpener;

  /// Registered by the editor sheet itself while it is open: pops the sheet.
  VoidCallback? _duaEditorCloser;
  bool _duasEditorOpen = false;

  /// True while the tour is being dismissed/re-started around opening the
  /// editor, so the resulting dismiss callback is not mistaken for the user
  /// skipping the tour.
  bool _duasEditorTransition = false;

  bool get isTourCompleted => sl<ShowcaseTourRepo>().isTourCompleted;

  static final List<GlobalKey> _allKeys = [
    ShowcaseTourKeys.welcome,
    ShowcaseTourKeys.searchBtn,
    ShowcaseTourKeys.azkarTab,
    ShowcaseTourKeys.favoritesTitlesTab,
    ShowcaseTourKeys.favoritesZikrTab,
    ShowcaseTourKeys.quranTab,
    ShowcaseTourKeys.prayerTab,
    ShowcaseTourKeys.duasTab,
    ShowcaseTourKeys.duasAddBtn,
    ShowcaseTourKeys.duasAddScreen,
    ShowcaseTourKeys.fabTally,
    ShowcaseTourKeys.settingsBtn,
    ShowcaseTourKeys.drawerTally,
    ShowcaseTourKeys.drawerQuran,
    ShowcaseTourKeys.drawerFakeHadith,
    ShowcaseTourKeys.drawerSettings,
    ShowcaseTourKeys.drawerMore,
  ];

  void initialize({
    required PersistentTabController persistentNavController,
    required int azkarTabIndex,
    required int favoritesTitlesTabIndex,
    required int favoritesZikrTabIndex,
    required int duasTabIndex,
  }) {
    _navController = persistentNavController;
    _azkarTabIndex = azkarTabIndex;
    _favoritesTitlesTabIndex = favoritesTitlesTabIndex;
    _favoritesZikrTabIndex = favoritesZikrTabIndex;
    _duasTabIndex = duasTabIndex;
    _initialized = true;
  }

  /// Called by the duas tab (`initState`/`dispose`) while it is mounted.
  // ignore: use_setters_to_change_properties
  void registerDuaAddOpener(Future<void> Function() opener) {
    _duaAddOpener = opener;
  }

  void clearDuaAddOpener(Future<void> Function() opener) {
    if (identical(_duaAddOpener, opener)) _duaAddOpener = null;
  }

  /// Called by the add-dua editor sheet while it is open.
  // ignore: use_setters_to_change_properties
  void registerDuaEditorCloser(VoidCallback closer) {
    _duaEditorCloser = closer;
  }

  void clearDuaEditorCloser(VoidCallback closer) {
    if (identical(_duaEditorCloser, closer)) _duaEditorCloser = null;
  }

  void onTourStart(int? index, GlobalKey key) {
    if (_navController == null) return;
    if (key == ShowcaseTourKeys.azkarTab) {
      _navController!.jumpToTab(_azkarTabIndex);
    } else if (key == ShowcaseTourKeys.favoritesTitlesTab) {
      _navController!.jumpToTab(_favoritesTitlesTabIndex);
    } else if (key == ShowcaseTourKeys.favoritesZikrTab) {
      _navController!.jumpToTab(_favoritesZikrTabIndex);
    } else if (key == ShowcaseTourKeys.duasTab ||
        key == ShowcaseTourKeys.duasAddBtn ||
        key == ShowcaseTourKeys.duasAddScreen) {
      // The add button and editor only exist on the duas tab, so make sure
      // it is the active tab before the step is highlighted.
      _navController!.jumpToTab(_duasTabIndex);
    } else if (key == ShowcaseTourKeys.quranTab || key == ShowcaseTourKeys.prayerTab) {
      // Don't switch tabs — stay on current tab so SliverAppBar stays visible
    } else if (key == ShowcaseTourKeys.settingsBtn) {
      Future.delayed(const Duration(milliseconds: 600), () {
        _openDrawer();
      });
    }
  }

  /// Called when a tour step completes.
  ///
  /// The add-dua editor is a modal bottom sheet that does not exist until it
  /// is opened, so finishing the "add dua" button step cannot simply advance
  /// to it (the tour would skip the missing target). Instead the running
  /// sequence is dismissed, the real editor is opened and a fresh sequence
  /// is started from the editor step once the sheet has been built. Finishing
  /// the editor step closes the sheet again before the tour moves on.
  void onTourComplete(int? index, GlobalKey key) {
    if (key == ShowcaseTourKeys.duasAddBtn) {
      unawaited(_transitionToDuaEditorStep());
    } else if (key == ShowcaseTourKeys.duasAddScreen) {
      _closeDuaEditor();
    }
  }

  /// Called when the whole tour is dismissed (e.g. skipped). The internal
  /// dismiss used to re-queue the editor step is guarded by
  /// [_duasEditorTransition] so it does not close the sheet it just opened.
  void onTourDismiss(GlobalKey? key) {
    if (_duasEditorTransition) return;
    _closeDuaEditor();
    // Any dismissal (skip/tap-outside) also counts as done: with
    // 17 steps almost nobody finishes naturally, so without this the
    // tour nagged on every single launch.
    unawaited(sl<ShowcaseTourRepo>().markTourCompleted());
  }

  Future<void> _transitionToDuaEditorStep() async {
    if (_duasEditorTransition) return;
    _duasEditorTransition = true;
    ShowcaseView.get().dismiss();

    final opener = _duaAddOpener;
    if (opener == null) {
      // Duas tab never mounted (no registered opener): skip the editor step
      // and continue with the remaining steps.
      _startTourFrom(ShowcaseTourKeys.fabTally);
      _duasEditorTransition = false;
      return;
    }

    _duasEditorOpen = true;
    unawaited(
      opener().whenComplete(() {
        _duasEditorOpen = false;
        _duaEditorCloser = null;
      }),
    );

    // Wait until the editor's showcase target is actually rendered (the
    // sheet may need a few frames to build), then let its entrance animation
    // finish before highlighting it.
    await _waitForDuaEditorTarget();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _duasEditorTransition = false;
    if (!_initialized) return;
    final ctx = _appContext;
    if (ctx != null && !ctx.mounted) return;
    _startTourFrom(ShowcaseTourKeys.duasAddScreen);
  }

  Future<void> _waitForDuaEditorTarget() async {
    final sv = ShowcaseView.get();
    for (var attempt = 0; attempt < 40; attempt++) {
      if (!_initialized) return;
      if (sv.isTargetRendered(ShowcaseTourKeys.duasAddScreen)) return;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  void _startTourFrom(GlobalKey key) {
    final index = _allKeys.indexOf(key);
    if (index < 0) return;
    final sv = ShowcaseView.get();
    if (!sv.isShowcaseRunning) {
      sv.startShowCase(_allKeys.sublist(index));
    }
  }

  void _closeDuaEditor() {
    final closer = _duaEditorCloser;
    if (!_duasEditorOpen || closer == null) return;
    _duasEditorOpen = false;
    closer();
  }

  void _openDrawer() {
    final ctx = _appContext;
    if (ctx != null && ctx.mounted) {
      ZoomDrawer.of(ctx)?.open();
    }
  }

  void _closeDrawer() {
    final ctx = _appContext;
    if (ctx != null && ctx.mounted) {
      ZoomDrawer.of(ctx)?.close();
    }
  }

  // ignore: use_setters_to_change_properties
  void setContext(BuildContext context) {
    _appContext = context;
  }

  void startTour() {
    if (!_initialized) return;
    if (isTourCompleted) return;
    // Mark as seen the first time it shows: completion is otherwise
    // only reported on a natural finish, and almost nobody taps
    // through every step — so the tour restarted on every launch.
    // It remains replayable anytime from Settings ("Restart Tour").
    unawaited(sl<ShowcaseTourRepo>().markTourCompleted());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sv = ShowcaseView.get();
      if (!sv.isShowcaseRunning) {
        sv.startShowCase(_allKeys);
      }
    });
  }

  void completeTour() {
    sl<ShowcaseTourRepo>().markTourCompleted();
    final sv = ShowcaseView.get();
    if (sv.isShowcaseRunning) {
      sv.dismiss();
    }
  }

  void restartTour() {
    sl<ShowcaseTourRepo>().resetTour();
    _closeDuaEditor();
    final sv = ShowcaseView.get();
    if (sv.isShowcaseRunning) {
      sv.dismiss();
    }
    _closeDrawer();
    if (_navController != null) {
      _navController!.jumpToTab(0);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sv2 = ShowcaseView.get();
      if (!sv2.isShowcaseRunning) {
        sv2.startShowCase(_allKeys);
      }
    });
  }

  void dispose() {
    _navController = null;
    _appContext = null;
    _duaAddOpener = null;
    _duaEditorCloser = null;
    _duasEditorOpen = false;
    _duasEditorTransition = false;
    _initialized = false;
  }
}
