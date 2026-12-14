import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/features/home_search/presentation/components/search_type_bar.dart';
import 'package:muslim/src/features/home_search/presentation/controller/cubit/search_cubit.dart';

class SearchFiltersButton extends StatelessWidget {
  const SearchFiltersButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchCubit, SearchState>(
      builder: (context, state) {
        return IconButton(
          tooltip: S.of(context).searchFilters,
          onPressed: () async {
            await showSearchFilterDialog(context);
          },
          icon: const Icon(Icons.filter_list),
        );
      },
    );
  }
}

Future showSearchFilterDialog(BuildContext context) {
  return showDialog(
    context: context,
    builder: (context) {
      return const SearchFiltersDialog();
    },
  );
}

class SearchFiltersDialog extends StatelessWidget {
  const SearchFiltersDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(S.of(context).searchFilters),
      content: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [SearchTypeBar()],
        ),
      ),
    );
  }
}
