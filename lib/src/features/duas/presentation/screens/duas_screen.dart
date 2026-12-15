import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/functions/show_toast.dart';
import 'package:muslim/src/core/shared/widgets/empty.dart';
import 'package:muslim/src/core/shared/widgets/loading.dart';
import 'package:muslim/src/features/duas/data/models/dua_category.dart';
import 'package:muslim/src/features/duas/presentation/components/dua_card.dart';
import 'package:muslim/src/features/duas/presentation/components/dua_editor.dart';
import 'package:muslim/src/features/duas/presentation/controller/cubit/duas_cubit.dart';
import 'package:muslim/src/features/showcase_tour/presentation/showcase_tour_coordinator.dart';
import 'package:showcaseview/showcaseview.dart';

/// Duas tab: default (authentic) duas synced from GitHub + the user's own
/// duas, filterable by origin/category and searchable. Works fully offline.
class DuasScreen extends StatefulWidget {
  const DuasScreen({super.key});

  @override
  State<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends State<DuasScreen> {
  final TextEditingController _searchController = TextEditingController();

  /// Lets the showcase tour open the add-dua editor for its editor step.
  late final Future<void> Function() _openAddDuaForTour;

  @override
  void initState() {
    super.initState();
    _openAddDuaForTour = () => _addDua(context);
    ShowcaseTourCoordinator.instance.registerDuaAddOpener(_openAddDuaForTour);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<DuasCubit>();
      if (cubit.state is DuasLoadingState) {
        cubit.load();
      }
    });
  }

  @override
  void dispose() {
    ShowcaseTourCoordinator.instance.clearDuaAddOpener(_openAddDuaForTour);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return BlocBuilder<DuasCubit, DuasState>(
      builder: (context, state) {
        if (state is! DuasLoadedState) {
          return const Loading();
        }
        final cubit = context.read<DuasCubit>();
        final visible = state.visibleDuas;

        return Column(
          children: [
            if (state.isSyncing) const LinearProgressIndicator(minHeight: 2),
            _buildSearchField(context, cubit),
            _buildOriginFilter(context, state, cubit),
            _buildCategoryChips(context, state, cubit),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 16,
                end: 16,
                top: 4,
                bottom: 8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s.duasCount(visible.length),
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Showcase(
                    key: ShowcaseTourKeys.duasAddBtn,
                    title: s.showcaseTourDuasAddBtn,
                    description: s.showcaseTourDuasAddBtnDesc,
                    child: FilledButton.icon(
                      onPressed: () => _addDua(context),
                      icon: const Icon(Icons.add),
                      label: Text(s.addDua),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  final updated = await cubit.refresh();
                  if (updated && context.mounted) {
                    await showToast(msg: s.duasUpdated);
                  }
                },
                child: visible.isEmpty
                    ? _buildEmpty(context, state, cubit)
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(top: 4, bottom: 100),
                        itemCount: visible.length,
                        itemBuilder: (context, index) => DuaCard(dua: visible[index]),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchField(BuildContext context, DuasCubit cubit) {
    final s = S.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: TextField(
        controller: _searchController,
        onChanged: cubit.setQuery,
        decoration: InputDecoration(
          hintText: s.searchInDuas,
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildOriginFilter(
    BuildContext context,
    DuasLoadedState state,
    DuasCubit cubit,
  ) {
    final s = S.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: SegmentedButton<DuaOriginFilter>(
        showSelectedIcon: false,
        style: const ButtonStyle(visualDensity: VisualDensity.compact),
        segments: [
          ButtonSegment(
            value: DuaOriginFilter.all,
            label: Text(s.duasAll),
          ),
          ButtonSegment(
            value: DuaOriginFilter.remote,
            label: Text(s.authenticDuas),
          ),
          ButtonSegment(
            value: DuaOriginFilter.user,
            label: Text(s.myDuas),
          ),
        ],
        selected: {state.originFilter},
        onSelectionChanged: (selection) => cubit.setOriginFilter(selection.first),
      ),
    );
  }

  Widget _buildCategoryChips(
    BuildContext context,
    DuasLoadedState state,
    DuasCubit cubit,
  ) {
    final categories = state.availableCategories;
    if (categories.isEmpty) return const SizedBox.shrink();
    final s = S.of(context);

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: _categoryChip(
              context,
              label: s.duasAllCategories,
              selected: state.categoryKey == null,
              onSelected: (_) => cubit.setCategory(null),
            ),
          ),
          ...categories.map(
            (key) => Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: _categoryChip(
                context,
                label: duaCategoryLabel(context, key),
                selected: state.categoryKey == key,
                onSelected: (_) => cubit.setCategory(key),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Category filter chip with explicit, theme-safe colours.
  ///
  /// The app presets' `chipTheme.labelStyle` sets no colour
  /// (`inherit: false`), so a bare [FilterChip] label falls back to the
  /// default text colour, which clashes with the presets' saturated
  /// `selectedColor` backgrounds (dark label on brown/gold). Colours are
  /// therefore pinned to the [ColorScheme] (same pattern as
  /// `TitleFreqFilterCard`): `onPrimary` on `primary` when selected,
  /// `onSurface` on `surfaceContainerHighest` otherwise — guaranteed
  /// contrast in every preset, light and dark.
  Widget _categoryChip(
    BuildContext context, {
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          color: selected ? scheme.onPrimary : scheme.onSurface,
        ),
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: scheme.primary,
      backgroundColor: scheme.surfaceContainerHighest,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      onSelected: onSelected,
    );
  }

  Widget _buildEmpty(
    BuildContext context,
    DuasLoadedState state,
    DuasCubit cubit,
  ) {
    final s = S.of(context);
    final isUserFilter = state.originFilter == DuaOriginFilter.user;
    final isSearching = state.query.trim().isNotEmpty;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 48),
        Empty(
          isImage: false,
          icon: isSearching ? Icons.search_off : Icons.front_hand_outlined,
          title: isSearching ? s.noDuasFound : (isUserFilter ? s.noUserDuas : s.noDuasFound),
          description: isSearching
              ? s.noDuasFoundDesc
              : (isUserFilter ? s.noUserDuasDesc : s.noDuasFoundDesc),
          onButtonCLick: isUserFilter && !isSearching ? () => _addDua(context) : null,
          buttonText: s.addDua,
        ),
      ],
    );
  }

  Future<void> _addDua(BuildContext context) async {
    // Lets the showcase tour close the editor when its step finishes.
    VoidCallback? sheetClose;
    final result = await showDuaEditorBottomSheet(
      context: context,
      onRegisterClose: (close) {
        sheetClose = close;
        ShowcaseTourCoordinator.instance.registerDuaEditorCloser(close);
      },
    );
    if (sheetClose != null) {
      ShowcaseTourCoordinator.instance.clearDuaEditorCloser(sheetClose!);
    }
    if (!context.mounted) return;
    await applyDuaEditorResult(context, result);
  }
}
