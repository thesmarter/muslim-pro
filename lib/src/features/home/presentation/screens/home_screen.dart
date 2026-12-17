import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/extensions/extension.dart';
import 'package:muslim/src/core/shared/dialogs/exit_app_dialog.dart';
import 'package:muslim/src/core/shared/widgets/loading.dart';
import 'package:muslim/src/features/alarms_manager/presentation/controller/bloc/alarms_bloc.dart';
import 'package:muslim/src/features/home/data/data_source/app_dashboard_tabs.dart';
import 'package:muslim/src/features/home/presentation/components/home_appbar.dart';
import 'package:muslim/src/features/home/presentation/components/muslim_bottom_nav_bar.dart';
import 'package:muslim/src/features/home/presentation/components/pages/titles_screen.dart';
import 'package:muslim/src/features/home/presentation/components/side_menu/side_menu.dart';
import 'package:muslim/src/features/home/presentation/components/tab_icon.dart';
import 'package:muslim/src/features/home/presentation/controller/bloc/home_bloc.dart';
import 'package:muslim/src/features/home_search/presentation/screens/search_screen.dart';
import 'package:muslim/src/features/prayer_times/presentation/screens/prayer_times_screen.dart';
import 'package:muslim/src/features/quran/presentation/screens/quran_read_screen.dart';
import 'package:muslim/src/features/showcase_tour/presentation/showcase_tour_coordinator.dart';
import 'package:muslim/src/features/tally/presentation/screens/tally_dashboard_screen.dart';
import 'package:muslim/src/features/themes/presentation/controller/cubit/theme_cubit.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:showcaseview/showcaseview.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is! HomeLoadedState) {
          return const Loading();
        }
        return Scaffold(
          body: ZoomDrawer(
            isRtl: Bidi.isRtlLanguage(
              Localizations.localeOf(context).languageCode,
            ),
            menuBackgroundColor: Theme.of(context).scaffoldBackgroundColor,
            menuScreen: const SideMenu(),
            mainScreen: const DashboardScreen(),
            borderRadius: 24.0,
            showShadow: true,
            angle: 0.0,
            drawerShadowsBackgroundColor: Theme.of(context).colorScheme.primary,
            slideWidth: 270,
            androidCloseOnBackTap: true,
          ),
        );
      },
    );
  }
}

class _QuranTabUnderflowGuard extends NavigatorObserver {
  _QuranTabUnderflowGuard({required this.onTabNavigatorEmptied});

  final VoidCallback onTabNavigatorEmptied;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute != null) return;
    final currentNavigator = navigator;
    if (currentNavigator == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      onTabNavigatorEmptied();
      if (!currentNavigator.mounted) return;
      currentNavigator.push(
        PageRouteBuilder(
          settings: const RouteSettings(name: Navigator.defaultRouteName),
          pageBuilder: (_, _, _) => const QuranReadScreen(),
          transitionsBuilder: (_, _, _, child) => child,
        ),
      );
    });
  }
}

class _TabWithAppBar extends StatelessWidget {
  final Widget child;
  const _TabWithAppBar({required this.child});

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      physics: const BouncingScrollPhysics(),
      floatHeaderSlivers: true,
      headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
        return [const HomeAppBar()];
      },
      body: child,
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with WidgetsBindingObserver {
  late final PersistentTabController _navController;
  final themeCubit = sl<ThemeCubit>();
  late Brightness _brightness;
  List<PersistentTabConfig>? _tabsCache;
  String _tabsCacheKey = '';
  late final List<GlobalKey<NavigatorState>> _tabNavigatorKeys;
  List<int> _arrangement = const [];

  @override
  void initState() {
    _navController = PersistentTabController();
    _tabNavigatorKeys = List.generate(
      appDashboardTabs.length,
      (_) => GlobalKey<NavigatorState>(),
    );
    WidgetsBinding.instance.addObserver(this);
    _brightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    super.initState();

    ShowcaseView.register(
      overlayColor: Colors.black,
      overlayOpacity: 0.6,
      enableAutoScroll: true,
      scrollDuration: const Duration(milliseconds: 500),
      skipIfTargetNotPresent: true,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initShowcaseTour();
      }
    });
  }

  void _initShowcaseTour() {
    final arrangement = (context.read<HomeBloc>().state as HomeLoadedState).dashboardArrangement;

    final int azkarTabIdx = arrangement.indexOf(
      appDashboardTabs.indexWhere((t) => t.id == 'index'),
    );
    final int favoritesTitlesTabIdx = arrangement.indexOf(
      appDashboardTabs.indexWhere((t) => t.id == 'favorites_content'),
    );
    final int favoritesZikrTabIdx = arrangement.indexOf(
      appDashboardTabs.indexWhere((t) => t.id == 'favorites_zikr'),
    );
    final int duasTabIdx = arrangement.indexOf(
      appDashboardTabs.indexWhere((t) => t.id == 'duas'),
    );
    ShowcaseTourCoordinator.instance.initialize(
      persistentNavController: _navController,
      azkarTabIndex: azkarTabIdx >= 0 ? azkarTabIdx : 0,
      favoritesTitlesTabIndex: favoritesTitlesTabIdx >= 0 ? favoritesTitlesTabIdx : 0,
      favoritesZikrTabIndex: favoritesZikrTabIdx >= 0 ? favoritesZikrTabIdx : 0,
      duasTabIndex: duasTabIdx >= 0 ? duasTabIdx : 0,
    );
    ShowcaseTourCoordinator.instance.setContext(context);

    final sv = ShowcaseView.get();
    sv.addOnStartCallback((index, key) {
      ShowcaseTourCoordinator.instance.onTourStart(index, key);
    });
    sv.addOnCompleteCallback((index, key) {
      ShowcaseTourCoordinator.instance.onTourComplete(index, key);
    });
    sv.addOnDismissCallback((key) {
      ShowcaseTourCoordinator.instance.onTourDismiss(key);
    });
    sv.addOnFinishCallback(() {
      ShowcaseTourCoordinator.instance.completeTour();
    });

    if (!ShowcaseTourCoordinator.instance.isTourCompleted) {
      ShowcaseTourCoordinator.instance.startTour();
    }
  }

  @override
  void didChangePlatformBrightness() {
    super.didChangePlatformBrightness();
    final brightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    if (_brightness != brightness) {
      sl<ThemeCubit>().changeDeviceBrightness(brightness);
      _brightness = brightness;
    }
  }

  @override
  void dispose() {
    _navController.dispose();
    ShowcaseTourCoordinator.instance.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  int _homeTabIndex(List<int> arrangement) {
    final int componentIndex = appDashboardTabs.indexWhere(
      (tab) => tab.widget is TitlesScreen,
    );
    if (componentIndex == -1) return -1;
    return arrangement.indexOf(componentIndex);
  }

  /// Handles the Android system back button for the whole dashboard.
  ///
  /// Back must never exit the app while there is somewhere to go inside it:
  /// close the side drawer, pop a pushed screen inside the active tab, return
  /// to the previous tab, or fall back to the main tab. Only when there is
  /// nowhere left to go is the user asked to confirm closing the app.
  /// [PersistentTabView]'s own back handler is disabled so it cannot race
  /// with this method (both would otherwise react to the same system back
  /// event).
  void _handleSystemBack() {
    final drawer = ZoomDrawer.of(context);
    if (drawer != null && drawer.isOpen()) {
      drawer.close();
      return;
    }

    final int index = _navController.index;
    if (index >= 0 && index < _tabNavigatorKeys.length) {
      final NavigatorState? tabNavigator = _tabNavigatorKeys[index].currentState;
      if (tabNavigator != null && tabNavigator.canPop()) {
        tabNavigator.pop();
        return;
      }
    }

    if (!_navController.historyIsEmpty()) {
      _navController.jumpToPreviousTab();
      return;
    }

    final int homeIndex = _homeTabIndex(_arrangement);
    if (homeIndex != -1 && index != homeIndex) {
      _navController.jumpToTab(homeIndex);
      return;
    }

    // Nowhere left to go inside the app: confirm before closing it.
    unawaited(confirmAppExit(context));
  }

  List<int>? _previousArrangement;

  List<PersistentTabConfig> _cachedTabs(List<int> arrangement) {
    // The cache key must include everything captured by _buildTabs:
    // arrangement, locale (tab titles) and theme colors.
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final key =
        '${arrangement.join(',')}|${locale.languageCode}'
        '|${theme.brightness.name}|${theme.colorScheme.primary.toARGB32()}';
    if (_tabsCache == null || _tabsCacheKey != key) {
      _tabsCache = _buildTabs(arrangement);
      _tabsCacheKey = key;
    }
    return _tabsCache!;
  }

  List<PersistentTabConfig> _buildTabs(List<int> arrangement) {
    final colorScheme = Theme.of(context).colorScheme;

    return List.generate(appDashboardTabs.length, (index) {
      final component = appDashboardTabs[arrangement[index]];
      final isQuranTab = component.widget is QuranReadScreen;
      final isPrayerTab = component.widget is PrayerTimesScreen;

      Widget screen;
      if (isQuranTab) {
        screen = const QuranReadScreen();
      } else if (isPrayerTab) {
        screen = const PrayerTimesScreen();
      } else {
        screen = _TabWithAppBar(child: component.widget);
      }

      return PersistentTabConfig(
        screen: screen,
        item: ItemConfig(
          // Icon + label follow the tab's own identity (component), never
          // its position — reordering tabs must carry icon and title along.
          icon: buildTabIcon(context, component, active: true),
          inactiveIcon: buildTabIcon(context, component, active: false),
          title: (component.shortTitle ?? component.title)(context),
          textStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
          activeForegroundColor: colorScheme.primary,
          inactiveForegroundColor: colorScheme.onSurface.withValues(alpha: 0.5),
        ),
        navigatorConfig: NavigatorConfig(
          navigatorKey: _tabNavigatorKeys[index],
          navigatorObservers: isQuranTab
              ? [
                  _QuranTabUnderflowGuard(
                    onTabNavigatorEmptied: () {
                      if (!mounted) return;
                      if (!_navController.historyIsEmpty()) {
                        _navController.jumpToPreviousTab();
                        return;
                      }
                      final int homeIndex = _homeTabIndex(arrangement);
                      if (homeIndex != -1 && _navController.index != homeIndex) {
                        _navController.jumpToTab(homeIndex);
                      }
                    },
                  ),
                ]
              : const <NavigatorObserver>[],
        ),
      );
    });
  }

  bool _isQuranSelected(List<int> arrangement) {
    final selectedIndex = _navController.index;
    if (selectedIndex < 0 || selectedIndex >= arrangement.length) return false;
    final component = appDashboardTabs[arrangement[selectedIndex]];
    return component.widget is QuranReadScreen;
  }

  bool _isFabVisible(List<int> arrangement) {
    final selectedIndex = _navController.index;
    if (selectedIndex < 0 || selectedIndex >= arrangement.length) return false;
    final component = appDashboardTabs[arrangement[selectedIndex]];
    return component.widget is TitlesScreen && (ModalRoute.of(context)?.isCurrent ?? true);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<AlarmsBloc, AlarmsState>(
      builder: (context, state) {
        return BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            if (state is! HomeLoadedState) {
              return const Loading();
            }
            if (state.isSearching) {
              // Hardware back closes the search (same as its app-bar back
              // button) instead of falling through to the exit confirmation.
              return PopScope(
                canPop: false,
                onPopInvokedWithResult: (didPop, _) {
                  if (didPop) return;
                  context.read<HomeBloc>().add(
                    const HomeToggleSearchEvent(isSearching: false),
                  );
                },
                child: const SearchScreen(),
              );
            }

            final arrangement = state.dashboardArrangement;
            if (arrangement.length != appDashboardTabs.length) {
              return const Loading();
            }

            final int mainTabIndex = arrangement.indexWhere(
              (idx) => appDashboardTabs[idx].widget is TitlesScreen,
            );
            if (mainTabIndex < 0) {
              return const Loading();
            }
            _arrangement = arrangement;
            // Keep the selected tab selected (by identity) when the user
            // reorders tabs: the controller index refers to positions, so
            // translate the previously selected component to its new index.
            final previousArrangement = _previousArrangement;
            if (previousArrangement != null &&
                previousArrangement.join(',') != arrangement.join(',')) {
              final selectedIndex = _navController.index;
              if (selectedIndex >= 0 && selectedIndex < previousArrangement.length) {
                final selectedComponent = previousArrangement[selectedIndex];
                final newIndex = arrangement.indexOf(selectedComponent);
                if (newIndex >= 0 && newIndex != selectedIndex) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _navController.jumpToTab(newIndex);
                  });
                }
              }
            }
            _previousArrangement = List<int>.of(arrangement);
            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (didPop) return;
                _handleSystemBack();
              },
              child: AnimatedBuilder(
                animation: _navController,
                builder: (context, child) {
                  return PersistentTabView(
                    controller: _navController,
                    // Back is handled once by the PopScope above.
                    handleAndroidBackButtonPress: false,
                    tabs: _cachedTabs(arrangement),
                    navBarBuilder: (navBarConfig) => MuslimBottomNavBar(
                      navBarConfig: navBarConfig,
                      itemWrapper: (context, index, child) {
                        final component = appDashboardTabs[arrangement[index]];
                        if (component.id != 'duas') return child;
                        return Showcase(
                          key: ShowcaseTourKeys.duasTab,
                          title: S.of(context).showcaseTourDuas,
                          description: S.of(context).showcaseTourDuasDesc,
                          targetShapeBorder: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: child,
                        );
                      },
                    ),
                    hideOnScrollVelocity: _isQuranSelected(arrangement) ? 0 : 10,

                    hideNavigationBar: _isQuranSelected(arrangement),
                    backgroundColor: colorScheme.surface,
                    floatingActionButton: AnimatedBuilder(
                      animation: _navController,
                      builder: (context, child) {
                        final isFabVisible = _isFabVisible(arrangement);
                        return AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: isFabVisible
                              ? Showcase(
                                  key: ShowcaseTourKeys.fabTally,
                                  title: S.of(context).showcaseTourTallyFabTitle,
                                  description: S.of(context).showcaseTourTallyFabDesc,
                                  targetShapeBorder: const CircleBorder(),
                                  child: FloatingActionButton(
                                    tooltip: S.of(context).tally,
                                    backgroundColor: colorScheme.primary,
                                    foregroundColor: colorScheme.onPrimary,
                                    child: const Icon(Icons.onetwothree, size: 35),
                                    onPressed: () {
                                      context.push(const TallyDashboardScreen());
                                    },
                                  ),
                                )
                              : const SizedBox.shrink(),
                        );
                      },
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
