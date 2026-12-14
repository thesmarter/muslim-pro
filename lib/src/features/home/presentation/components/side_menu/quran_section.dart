import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/extensions/extension.dart';
import 'package:muslim/src/features/home/presentation/components/side_menu/shared.dart';
import 'package:muslim/src/features/quran/data/models/quran_target.dart';
import 'package:muslim/src/features/quran/presentation/screens/quran_read_screen.dart';
import 'package:muslim/src/features/quran/presentation/screens/quran_search_screen.dart';
import 'package:muslim/src/features/quran/presentation/screens/quran_surah_audio_screen.dart';

class QuranSection extends StatelessWidget {
  const QuranSection({super.key});

  void _push(BuildContext context, Widget screen) {
    ZoomDrawer.of(context)?.close();
    context.push(screen);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return DrawerCard(
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: const Icon(Icons.auto_stories),
          title: Text(s.sourceQuran),
          childrenPadding: const EdgeInsets.symmetric(horizontal: 8),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            ListTile(
              leading: const Icon(Icons.menu_book),
              title: Text(s.sourceQuran),
              onTap: () => _push(context, const QuranReadScreen()),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.search),
              title: Text(s.quranSearchTitle),
              onTap: () => _push(context, const QuranSearchScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.headset),
              title: Text(s.listenToSurahs),
              onTap: () => _push(context, const QuranSurahAudioScreen()),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.auto_stories),
              title: Text(s.endSuraAliImran),
              // End of Aal-e-Imran is a page position, not a surah start.
              onTap: () => _push(
                context,
                const QuranReadScreen(target: QuranTarget.page(75)),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.auto_stories),
              title: Text(s.suraAlKahf),
              onTap: () => _push(
                context,
                const QuranReadScreen(target: QuranTarget.surah(18)),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.auto_stories),
              title: Text(s.suraAsSajdah),
              onTap: () => _push(
                context,
                const QuranReadScreen(target: QuranTarget.surah(32)),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.auto_stories),
              title: Text(s.suraAlMulk),
              onTap: () => _push(
                context,
                const QuranReadScreen(target: QuranTarget.surah(67)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
