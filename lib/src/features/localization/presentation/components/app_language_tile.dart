import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/features/localization/data/app_language.dart';

/// A selectable language row shared by the first-run language selection
/// screen and Settings -> App Language.
///
/// Visually follows the theme-preset tiles: a rounded card whose border and
/// tint switch to the primary color when [selected], with a check indicator.
class AppLanguageTile extends StatelessWidget {
  const AppLanguageTile({
    super.key,
    required this.language,
    required this.selected,
    required this.onTap,
    this.showNewBadge = true,
  });

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  /// Show the localized "New" badge for recently added languages.
  final bool showNewBadge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: '${language.nativeName}, ${language.englishName}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Material(
          color: selected
              ? colorScheme.primaryContainer.withValues(alpha: 0.45)
              : colorScheme.surfaceContainerLow.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              constraints: const BoxConstraints(minHeight: 68),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected
                      ? colorScheme.primary
                      : colorScheme.outlineVariant.withValues(alpha: 0.6),
                  width: selected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  // Flag avatar.
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colorScheme.primary.withValues(alpha: 0.18),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      language.flag,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                language.nativeName,
                                textDirection: language.textDirection,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                // Always preview the language in its own
                                // script's bundled font (Hindi ->
                                // NotoSansDevanagari, Urdu ->
                                // NotoNastaliqUrdu, Amharic ->
                                // NotoSansEthiopic, Latin -> NotoSans),
                                // whatever UI font is currently selected.
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onSurface,
                                  fontFamily: language.fontFamily,
                                  fontFamilyFallback: language.fontFamilyFallback,
                                  height: language.lineHeight,
                                ),
                              ),
                            ),
                            // "New" badges announce store-release
                            // additions; meaningless on web redeploys.
                            if (showNewBadge && !kIsWeb && language.isNew) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  S.of(context).newText,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.onPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          language.englishName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: colorScheme.onSurfaceVariant,
                            fontFamilyFallback: AppLanguage.scriptFontFallbacks,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    selected ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: selected
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                    size: 26,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small diamond-and-lines ornament echoing the splash divider, used as a
/// header accent on the language screens.
class LanguageHeaderDivider extends StatelessWidget {
  const LanguageHeaderDivider({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    Widget line() => Container(width: 52, height: 1.4, color: color);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        line(),
        const SizedBox(width: 10),
        Transform.rotate(
          angle: 0.7853981633974483,
          child: Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(border: Border.all(color: color)),
          ),
        ),
        const SizedBox(width: 10),
        line(),
      ],
    );
  }
}
