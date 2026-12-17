import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/shared/dialogs/exit_app_dialog.dart';
import 'package:muslim/src/features/home/presentation/screens/home_screen.dart';
import 'package:muslim/src/features/localization/data/app_language.dart';
import 'package:muslim/src/features/localization/presentation/components/app_language_tile.dart';
import 'package:muslim/src/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:muslim/src/features/settings/data/repository/app_settings_repo.dart';
import 'package:muslim/src/features/themes/presentation/controller/cubit/theme_cubit.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// First-run language picker, shown once when no language has been chosen.
///
/// The user selects a language (preselected to the device language when
/// supported), sees a live greeting preview in that language, and confirms
/// with the Continue button. The choice can be changed later in Settings.
class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  late AppLanguage _selectedLanguage;
  bool _isConfirming = false;

  @override
  void initState() {
    super.initState();
    // Preselect the current (device) locale when it is supported, otherwise
    // fall back to the app's default language.
    _selectedLanguage = AppLanguage.fromCodeOrFallback(
      sl<ThemeCubit>().state.locale?.languageCode,
    );
  }

  AppLanguage get _selected => _selectedLanguage;

  Future<void> _onContinue() async {
    if (_isConfirming) return;
    setState(() => _isConfirming = true);

    sl<ThemeCubit>().changeAppLocale(_selected.code);
    await sl<AppSettingsRepo>().changeLanguageChosen(value: true);

    if (!mounted) return;
    final version = sl<PackageInfo>().version;
    final currentVersion = sl<AppSettingsRepo>().currentVersion;
    final nextScreen = currentVersion != version ? const OnBoardingScreen() : const HomeScreen();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => nextScreen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Root screen with nowhere to go back to: confirm before exiting.
    return ExitConfirmPopScope(
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                children: [
                  const SizedBox(height: 28),
                  // App emblem + ornament, echoing the splash header.
                  ExcludeSemantics(
                    child: Image.asset(
                      'assets/images/app_icon.png',
                      width: 76,
                      height: 76,
                    ),
                  ),
                  const SizedBox(height: 16),
                  LanguageHeaderDivider(color: colorScheme.primary),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      S.of(context).chooseLanguageTitle,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      S.of(context).chooseLanguageSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Live preview: a greeting in the selected language.
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: Container(
                        key: ValueKey(_selected.code),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: colorScheme.primary.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              _selected.greeting,
                              textDirection: _selected.textDirection,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                                fontFamily: _selected.fontFamily,
                                fontFamilyFallback: _selected.fontFamilyFallback,
                                height: _selected.lineHeight,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_selected.nativeName} · ${_selected.englishName}',
                              textDirection: _selected.textDirection,
                              style: TextStyle(
                                fontSize: 13,
                                color: colorScheme.onSurfaceVariant,
                                fontFamily: _selected.fontFamily,
                                fontFamilyFallback: _selected.fontFamilyFallback,
                                height: _selected.lineHeight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                      itemCount: AppLanguage.all.length,
                      itemBuilder: (context, index) {
                        final language = AppLanguage.all[index];
                        return AppLanguageTile(
                          language: language,
                          selected: language.code == _selected.code,
                          onTap: () {
                            if (language.code == _selected.code) return;
                            setState(() => _selectedLanguage = language);
                          },
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: FilledButton.icon(
                            onPressed: _isConfirming ? null : _onContinue,
                            style: FilledButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            icon: const Icon(Icons.translate),
                            label: Text(S.of(context).continueAction),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          S.of(context).changeLanguageLater,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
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
