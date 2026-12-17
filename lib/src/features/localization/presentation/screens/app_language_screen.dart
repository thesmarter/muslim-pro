import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/features/localization/data/app_language.dart';
import 'package:muslim/src/features/localization/presentation/components/app_language_tile.dart';
import 'package:muslim/src/features/themes/presentation/controller/cubit/theme_cubit.dart';

/// Settings -> App Language: pick the UI language.
///
/// Languages are listed with their native and English names and applied
/// immediately on tap (the whole UI re-localizes). A search field filters
/// the list by native name, English name or language code.
class AppLanguageScreen extends StatefulWidget {
  const AppLanguageScreen({super.key});

  @override
  State<AppLanguageScreen> createState() => _AppLanguageScreenState();
}

class _AppLanguageScreenState extends State<AppLanguageScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<AppLanguage> get _filteredLanguages =>
      AppLanguage.all.where((language) => language.matchesQuery(_query)).toList();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filtered = _filteredLanguages;

    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) {
        final currentLanguage = AppLanguage.fromCodeOrFallback(
          state.locale?.languageCode,
        );

        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: Text(S.of(context).appLanguage),
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            elevation: 0,
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  // Current-language summary.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.primary,
                            colorScheme.primary.withValues(alpha: 0.82),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: colorScheme.onPrimary.withValues(alpha: 0.18),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              currentLanguage.flag,
                              style: const TextStyle(fontSize: 22),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currentLanguage.nativeName,
                                  textDirection: currentLanguage.textDirection,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.onPrimary,
                                    fontFamily: currentLanguage.fontFamily,
                                    fontFamilyFallback: currentLanguage.fontFamilyFallback,
                                    height: currentLanguage.lineHeight,
                                  ),
                                ),
                                Text(
                                  '${currentLanguage.englishName} · ${currentLanguage.code.toUpperCase()}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: colorScheme.onPrimary.withValues(alpha: 0.85),
                                    fontFamilyFallback: AppLanguage.scriptFontFallbacks,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.translate,
                            color: colorScheme.onPrimary.withValues(alpha: 0.85),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Search field.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText: S.of(context).searchLanguages,
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                              ),
                        filled: true,
                        fillColor: colorScheme.surfaceContainerLow.withValues(alpha: 0.6),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: colorScheme.primary,
                            width: 1.6,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 48,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    S.of(context).noResultsFound,
                                    style: TextStyle(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final language = filtered[index];
                              final isSelected = language.code == currentLanguage.code;
                              return AppLanguageTile(
                                language: language,
                                selected: isSelected,
                                onTap: isSelected
                                    ? () {}
                                    : () =>
                                          context.read<ThemeCubit>().changeAppLocale(language.code),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
