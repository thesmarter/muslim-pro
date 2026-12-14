import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/features/home/presentation/controller/bloc/home_bloc.dart';
import 'package:muslim/src/features/showcase_tour/presentation/showcase_tour_coordinator.dart';
import 'package:showcaseview/showcaseview.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is! HomeLoadedState) {
          return const SliverToBoxAdapter(child: SizedBox());
        }

        return SliverAppBar(
          pinned: true,
          floating: true,
          snap: true,
          expandedHeight: 110,
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: const EdgeInsetsDirectional.only(start: 102, bottom: 68),
            title: Text(
              DateTime.now().hour < 12 ? S.of(context).goodMorning : S.of(context).goodEvening,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.2),
                    Theme.of(context).colorScheme.surface,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Align(
                alignment: AlignmentDirectional.centerEnd.add(const AlignmentDirectional(-.1, -.1)),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 24),
                  child: Opacity(
                    opacity: 0.08,
                    child: Text(
                      '﷽',
                      style: TextStyle(
                        fontSize: 44,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          leading: !state.isSearching
              ? Showcase(
                  key: ShowcaseTourKeys.welcome,
                  title: S.of(context).showcaseTourWelcomeTitle,
                  description: S.of(context).showcaseTourWelcomeDesc,
                  targetShapeBorder: const CircleBorder(),
                  child: Center(
                    child: SizedBox(
                      width: 42,
                      height: 42,
                      child: Image.asset(
                        'assets/images/app_icon.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                )
              : IconButton(
                  tooltip: S.of(context).close,
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    context.read<HomeBloc>().add(
                      const HomeToggleSearchEvent(isSearching: false),
                    );
                  },
                ),
          actions: [
            if (!state.isSearching) ...[
              Showcase(
                key: ShowcaseTourKeys.searchBtn,
                title: S.of(context).showcaseTourSearchTitle,
                description: S.of(context).showcaseTourSearchDesc,
                child: IconButton(
                  tooltip: S.of(context).search,
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    context.read<HomeBloc>().add(
                      const HomeToggleSearchEvent(isSearching: true),
                    );
                  },
                ),
              ),
              Showcase(
                key: ShowcaseTourKeys.settingsBtn,
                title: S.of(context).showcaseTourSettings,
                description: S.of(context).showcaseTourSettingsDesc,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.vertical_split_rounded),
                  onPressed: () {
                    ZoomDrawer.of(context)?.toggle();
                  },
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
