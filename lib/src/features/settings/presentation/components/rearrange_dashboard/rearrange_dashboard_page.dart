import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/shared/widgets/loading.dart';
import 'package:muslim/src/features/home/data/data_source/app_dashboard_tabs.dart';
import 'package:muslim/src/features/home/presentation/components/tab_icon.dart';
import 'package:muslim/src/features/home/presentation/controller/bloc/home_bloc.dart';

class RearrangeDashboardPage extends StatelessWidget {
  const RearrangeDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is! HomeLoadedState) {
          return const Loading();
        }
        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: Text(
              S.of(context).dashboardArrangement,
            ),
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            elevation: 0,
          ),
          body: ReorderableListView.builder(
            itemBuilder: (context, index) {
              final component =
                  appDashboardTabs[state.dashboardArrangement[index]];
              return ListTile(
                // Key by stable tab id (not position) so Flutter tracks the
                // row correctly while dragging/reordering.
                key: ValueKey(component.id),
                leading: buildTabIcon(context, component, active: true),
                title: Text(component.title(context)),
                trailing: const Icon(Icons.drag_handle),
              );
            },
            itemCount: state.dashboardArrangement.length,
            onReorderItem: (oldIndex, newIndex) {
              context.read<HomeBloc>().add(
                HomeDashboardReorderedEvent(
                  oldIndex: oldIndex,
                  newIndex: newIndex,
                ),
              );
            },
          ),
        );
      },
    );
  }
}
