import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/functions/open_url.dart';
import 'package:muslim/src/core/utils/email_manager.dart';
import 'package:muslim/src/core/values/constant.dart';
import 'package:muslim/src/features/localization/presentation/components/app_language_tile.dart';

/// About the app: identity header, description, sources & credits, and
/// quick links (privacy policy, website, source code, contact email).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(l10n.aboutUs),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              // Header: emblem, app name, version and tagline on a
              // primary gradient, echoing the splash and language screens.
              Container(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primary,
                      colorScheme.primary.withValues(alpha: 0.82),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withValues(alpha: 0.28),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        color: colorScheme.onPrimary.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(10),
                      child: ExcludeSemantics(
                        child: Image.asset(
                          'assets/images/app_icon.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.elmoslemProApp,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.onPrimary.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${l10n.currentVersion} ${appVersionWithBuild()}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    LanguageHeaderDivider(
                      color: colorScheme.onPrimary.withValues(alpha: 0.75),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.splashTagline,
                      style: TextStyle(
                        fontSize: 14,
                        color: colorScheme.onPrimary.withValues(alpha: 0.9),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.freeAdFreeAndOpenSourceApp,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: colorScheme.onPrimary.withValues(alpha: 0.75),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Description.
              _InfoCard(
                child: Text(
                  l10n.aboutAppDescription,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.65,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Dua for the team and their parents.
              Material(
                color: colorScheme.primaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.waving_hand,
                        color: colorScheme.primary,
                        size: 26,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.prayForUsAndParents,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Sources & credits.
              _SectionTitle(l10n.sourcesAndCredits),
              const SizedBox(height: 10),
              _InfoCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _AboutLinkTile(
                      icon: Icons.menu_book,
                      title: 'Quranic Universal Library (QUL)',
                      subtitle: l10n.quranSourcesAttribution,
                      onTap: () => openURL('https://qul.tarteel.ai/'),
                    ),
                    const _TileDivider(),
                    _AboutLinkTile(
                      icon: Icons.auto_stories,
                      title: l10n.quranPagesFromAndroidQuran,
                      subtitle: 'android.quran.com',
                      onTap: () => openURL('https://android.quran.com/'),
                    ),
                    const _TileDivider(),
                    _AboutLinkTile(
                      icon: Icons.library_books,
                      title: l10n.digitalCopyOfElmoslemPro,
                      subtitle: l10n.drSaeedBinAliBinWahf,
                      onTap: () => openURL('https://www.alukah.net/library/0/55211/'),
                    ),
                    const _TileDivider(),
                    _AboutLinkTile(
                      icon: Icons.language,
                      title: l10n.officialWebsite,
                      subtitle: l10n.drSaeedBinAliBinWahf,
                      onTap: () => openURL('https://www.binwahaf.com/'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Quick links: privacy, website, source code, contact.
              _SectionTitle(l10n.quickLinks),
              const SizedBox(height: 10),
              _InfoCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _AboutLinkTile(
                      icon: Icons.privacy_tip_outlined,
                      title: l10n.privacyPolicy,
                      subtitle: l10n.privacyPolicyDesc,
                      onTap: () => openURL(kPrivacyPolicyUrl),
                    ),
                    const _TileDivider(),
                    _AboutLinkTile(
                      icon: Icons.public,
                      title: l10n.smartsite,
                      subtitle: 'muslimpro.smart.sd',
                      onTap: () => openURL(kOrgWebsite),
                    ),
                    const _TileDivider(),
                    _AboutLinkTile(
                      icon: Icons.code,
                      title: l10n.github,
                      subtitle: 'github.com/thesmarter/muslim-pro',
                      onTap: () => openURL(kOrgGithub),
                    ),
                    const _TileDivider(),
                    _AboutLinkTile(
                      icon: Icons.send,
                      title: l10n.telegramBot,
                      subtitle: kTelegramBotUsername,
                      onTap: () => openURL(kTelegramBotUrl),
                    ),
                    const _TileDivider(),
                    _AboutLinkTile(
                      icon: Icons.mail_outline,
                      title: l10n.sendEmail,
                      subtitle: kOrgEmail,
                      onTap: EmailManager.messageUS,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Footer ornament + version.
              Center(
                child: LanguageHeaderDivider(color: colorScheme.primary),
              ),
              const SizedBox(height: 10),
              Text(
                '${l10n.elmoslemProAppVersion} ${appVersionWithBuild()}',
                style: TextStyle(
                  fontSize: 12.5,
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.smartsite,
                style: TextStyle(
                  fontSize: 12.5,
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: child,
    );
  }
}

class _TileDivider extends StatelessWidget {
  const _TileDivider();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Divider(
      height: 1,
      indent: 74,
      endIndent: 16,
      color: colorScheme.outlineVariant.withValues(alpha: 0.45),
    );
  }
}

/// A source/link row: circular icon badge, title + subtitle, and an
/// external-link affordance. Tapping opens [onTap] (usually a URL).
class _AboutLinkTile extends StatelessWidget {
  const _AboutLinkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: colorScheme.primary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.open_in_new,
              size: 17,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.75),
            ),
          ],
        ),
      ),
    );
  }
}
