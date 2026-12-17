import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/extensions/extension.dart';
import 'package:muslim/src/core/functions/open_url.dart';
import 'package:muslim/src/core/functions/print.dart';
import 'package:muslim/src/core/functions/show_toast.dart';
import 'package:muslim/src/core/shared/widgets/font_settings.dart';
import 'package:muslim/src/core/utils/email_manager.dart';
import 'package:muslim/src/core/values/constant.dart';
import 'package:muslim/src/features/about/presentation/screens/about_screen.dart';
import 'package:muslim/src/features/alarms_manager/presentation/controller/bloc/alarms_bloc.dart';
import 'package:muslim/src/features/alarms_manager/presentation/screens/alarms_screen.dart';
import 'package:muslim/src/features/azkar_filters/presentation/screens/select_zikr_hokm_screen.dart';
import 'package:muslim/src/features/azkar_filters/presentation/screens/select_zikr_source_screen.dart';
import 'package:muslim/src/features/backup_restore/presentation/components/restart_widget.dart';
import 'package:muslim/src/features/backup_restore/presentation/controller/cubit/backup_restore_cubit.dart';
import 'package:muslim/src/features/effects_manager/presentation/screens/effects_manager_screen.dart';
import 'package:muslim/src/features/fonts/presentation/screens/font_family_screen.dart';
import 'package:muslim/src/features/localization/data/app_language.dart';
import 'package:muslim/src/features/localization/presentation/screens/app_language_screen.dart';
import 'package:muslim/src/features/quran/presentation/screens/quran_downloads_screen.dart';
import 'package:muslim/src/features/settings/presentation/components/rearrange_dashboard/rearrange_dashboard_page.dart';
import 'package:muslim/src/features/settings/presentation/controller/cubit/settings_cubit.dart';
import 'package:muslim/src/features/themes/presentation/screens/themes_manager_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentLanguage = AppLanguage.fromCodeOrFallback(
      Localizations.localeOf(context).languageCode,
    );
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        title: Text(S.of(context).settings),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        children: [
          Title(title: S.of(context).general),
          const SettingsGeneralSection(),
          const Divider(),
          ListTile(
            title: Text(S.of(context).themeManager),
            leading: const Icon(Icons.palette),
            onTap: () {
              context.push(const ThemeManagerScreen());
            },
          ),
          ListTile(
            title: Text(S.of(context).effectManager),
            leading: const Icon(Icons.speaker_group),
            onTap: () {
              context.push(const EffectsManagerScreen());
            },
          ),
          ListTile(
            title: Text(S.of(context).dashboardArrangement),
            leading: const Icon(Icons.view_array),
            onTap: () {
              context.push(const RearrangeDashboardPage());
            },
          ),
          ListTile(
            title: Text(S.of(context).appLanguage),
            subtitle: Text(
              currentLanguage.nativeName,
              style: TextStyle(
                fontFamily: currentLanguage.fontFamily,
                fontFamilyFallback: currentLanguage.fontFamilyFallback,
                height: currentLanguage.lineHeight,
              ),
            ),
            leading: const Icon(Icons.translate),
            trailing: const Icon(Icons.keyboard_arrow_left),
            onTap: () {
              context.push(const AppLanguageScreen());
            },
          ),
          ListTile(
            title: Text(S.of(context).fontType),
            leading: const Icon(Icons.font_download),
            onTap: () {
              context.push(const FontFamilyScreen());
            },
          ),
          const Divider(),
          Title(title: S.of(context).azkarFilters),
          ListTile(
            leading: const Icon(Icons.library_books),
            title: Text(S.of(context).selectAzkarSource),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) {
                    return const ZikrSourceFilterScreen();
                  },
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.library_books),
            title: Text(S.of(context).selectAzkarHokmFilters),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) {
                    return const ZikrHokmFilterScreen();
                  },
                ),
              );
            },
          ),
          const Divider(),
          Title(title: S.of(context).fontSettings),
          const FontSettingsToolbox(),

          const Divider(),
          const _SettingsQuranSection(),

          const Divider(),
          const _SettingsAlarmsSection(),

          const Divider(),
          const _SettingsBackupRestoreSection(),

          const Divider(),
          const _SettingsContactSection(),
        ],
      ),
    );
  }
}

class SettingsGeneralSection extends StatelessWidget {
  const SettingsGeneralSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        return Column(
          children: [
            SwitchListTile(
              secondary: Icon(
                !state.isCardReadMode ? Icons.auto_stories : Icons.credit_card,
              ),
              value: !state.isCardReadMode,
              title: Text(S.of(context).pageMode),
              onChanged: (value) {
                context.read<SettingsCubit>().toggleIsCardReadMode(
                  activate: !value,
                );
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.volume_down),
              value: state.praiseWithVolumeKeys,
              title: Text(S.of(context).prefPraiseWithVolumeKeys),
              subtitle: Text(S.of(context).prefPraiseWithVolumeKeysDesc),
              onChanged: (value) {
                context.read<SettingsCubit>().togglePraiseWithVolumeKeys(
                  use: !state.praiseWithVolumeKeys,
                );
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.screenshot),
              value: state.enableWakeLock,
              title: Text(S.of(context).enableWakeLock),
              onChanged: (value) {
                context.read<SettingsCubit>().toggleWakeLock(
                  use: !state.enableWakeLock,
                );
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.music_note),
              value: state.showAudioBar,
              title: Text(S.of(context).showAudioBar),
              subtitle: Text(S.of(context).showAudioBarDesc),
              onChanged: (value) {
                context.read<SettingsCubit>().toggleShowAudioBar(
                  show: !state.showAudioBar,
                );
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.restore),
              value: state.allowZikrSessionRestoration,
              title: Text(S.of(context).allowZikrRestoreSession),
              subtitle: Text(S.of(context).allowZikrRestoreSessionDesc),
              onChanged: (value) {
                context.read<SettingsCubit>().toggleAllowZikrSessionRestoration(
                  allow: !state.allowZikrSessionRestoration,
                );
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_off),
              value: state.ignoreNotificationPermission,
              title: Text(S.of(context).ignoreNotificationPermission),
              subtitle: Text(S.of(context).ignoreNotificationPermissionDesc),
              onChanged: (value) {
                context.read<SettingsCubit>().toggleIgnoreNotificationPermission(
                  ignore: !state.ignoreNotificationPermission,
                );
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.numbers),
              tileColor: Colors.amber.withValues(alpha: 0.1),
              value: state.useHindiDigits,
              title: Text(S.of(context).useHindiDigits),
              subtitle: Text(S.of(context).requiresAppRestart),
              onChanged: (value) {
                context.read<SettingsCubit>().toggleUseHiniDigits(
                  use: !state.useHindiDigits,
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _SettingsQuranSection extends StatelessWidget {
  const _SettingsQuranSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        return Column(
          children: [
            Title(title: S.of(context).quranSettingsTitle),
            SwitchListTile(
              secondary: const Icon(Icons.mic_none),
              title: Text(S.of(context).quranTasmee),
              subtitle: Text(S.of(context).quranTasmeeDesc),
              value: state.quranTasmeeEnabled,
              onChanged: (value) {
                context.read<SettingsCubit>().toggleQuranTasmee(
                  enabled: value,
                );
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.screen_rotation),
              title: Text(S.of(context).quranAllowLandscape),
              subtitle: Text(S.of(context).quranAllowLandscapeDesc),
              value: state.quranAllowLandscape,
              onChanged: (value) {
                context.read<SettingsCubit>().toggleQuranAllowLandscape(
                  allow: value,
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.download_done),
              title: Text(S.of(context).quranDownloadsTitle),
              subtitle: Text(S.of(context).quranDownloadsDesc),
              trailing: const Icon(Icons.keyboard_arrow_left),
              onTap: () {
                context.push(const QuranDownloadsScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.menu_book),
              title: Text(S.of(context).quranSourcesAttribution),
              titleTextStyle: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        );
      },
    );
  }
}

class _SettingsAlarmsSection extends StatelessWidget {
  const _SettingsAlarmsSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AlarmsBloc, AlarmsState>(
      builder: (context, state) {
        if (state is! AlarmsLoadedState) {
          return const SizedBox();
        }
        return Column(
          children: [
            Title(title: S.of(context).reminders),
            ListTile(
              title: Text(S.of(context).remindersManager),
              leading: const Icon(Icons.alarm_add_rounded),
              onTap: () {
                context.push(const AlarmsScreen());
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.alarm),
              title: Text(S.of(context).fastingMondaysThursdaysReminder),
              value: state.isFastAlarmEnabled,
              onChanged: (value) {
                context.read<AlarmsBloc>().add(
                  AlarmsToggleFastAlarmEvent(value),
                );
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.alarm),
              title: Text(S.of(context).suraAlKahfReminder),
              value: state.isCaveAlarmEnabled,
              onChanged: (value) {
                context.read<AlarmsBloc>().add(
                  AlarmsToggleCaveAlarmEvent(value),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _SettingsContactSection extends StatelessWidget {
  const _SettingsContactSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Title(title: S.of(context).contact),
        ListTile(
          leading: const Icon(Icons.mail),
          title: Text(S.of(context).sendEmail),
          subtitle: const Text(kOrgEmail),
          onTap: () {
            EmailManager.messageUS();
          },
        ),
        ListTile(
          leading: const Icon(Icons.send),
          trailing: const Icon(Icons.keyboard_arrow_left),
          title: Text(S.of(context).telegramBot),
          subtitle: const Text(kTelegramBotUsername),
          onTap: () async {
            await openURL(kTelegramBotUrl);
          },
        ),
        ListTile(
          leading: const Icon(Icons.code),
          trailing: const Icon(Icons.keyboard_arrow_left),
          title: Text(S.of(context).github),
          onTap: () async {
            await openURL(kOrgGithub);
          },
        ),
        ListTile(
          leading: const Icon(Icons.info),
          trailing: const Icon(Icons.keyboard_arrow_left),
          title: Text(S.of(context).aboutUs),
          onTap: () {
            context.push(const AboutScreen());
          },
        ),
      ],
    );
  }
}

class _SettingsBackupRestoreSection extends StatelessWidget {
  const _SettingsBackupRestoreSection();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BackupRestoreCubit, BackupRestoreState>(
      listener: (context, state) async {
        if (state is BackupRestoreSuccess) {
          showToast(
            msg: state.isExport ? S.of(context).backupSuccess : S.of(context).restoreSuccessRestart,
            type: ToastType.success,
          );
          if (!state.isExport) {
            try {
              await sl.reset();
              await initSL();
              if (context.mounted) {
                RestartWidget.restartApp(context);
              }
            } catch (e) {
              hisnPrint(e.toString());
            }
          }
        } else if (state is BackupRestoreFailure) {
          showToast(
            msg: state.isExport ? S.of(context).backupFailed : S.of(context).restoreFailed,
            type: ToastType.error,
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is BackupRestoreLoading;
        return Column(
          children: [
            Title(title: S.of(context).backupAndRestore),
            ListTile(
              title: Text(S.of(context).backupData),
              leading: const Icon(Icons.backup),
              trailing: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
              onTap: isLoading
                  ? null
                  : () {
                      context.read<BackupRestoreCubit>().exportData();
                    },
            ),
            ListTile(
              title: Text(S.of(context).restoreData),
              leading: const Icon(Icons.settings_backup_restore),
              trailing: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
              onTap: isLoading
                  ? null
                  : () {
                      context.read<BackupRestoreCubit>().importData();
                    },
            ),
          ],
        );
      },
    );
  }
}

class Title extends StatelessWidget {
  final String title;

  const Title({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
