import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/extensions/extension.dart';
import 'package:muslim/src/features/quran/data/models/quran_target.dart';
import 'package:muslim/src/features/quran/data/repository/quran_library_service.dart';
import 'package:muslim/src/features/quran/presentation/screens/quran_read_screen.dart';
import 'package:muslim/src/features/quran/presentation/screens/quran_surah_display_screen.dart';
import 'package:muslim/src/features/quran/presentation/widgets/quran_library_gate.dart';
import 'package:quran_library/quran_library.dart';

/// In-app Quran search over the library's cached data APIs:
/// ayah text / page number (`search`) and surah name / number / page
/// (`surahSearch`). Tapping a surah opens the single-surah view; tapping
/// an ayah opens the Mushaf at its page with the ayah highlighted.
class QuranSearchScreen extends StatefulWidget {
  const QuranSearchScreen({super.key});

  @override
  State<QuranSearchScreen> createState() => _QuranSearchScreenState();
}

class _QuranSearchScreenState extends State<QuranSearchScreen> {
  final _controller = TextEditingController();
  List<SurahModel> _surahs = const [];
  List<AyahModel> _ayahs = const [];
  bool _searched = false;

  QuranLibraryService get _service => sl<QuranLibraryService>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String raw) {
    final query = raw.trim();
    if (query.isEmpty) {
      setState(() {
        _surahs = const [];
        _ayahs = const [];
        _searched = false;
      });
      return;
    }
    setState(() {
      _surahs = _service.searchSurahs(query);
      // A pure page-number query is a surah search concern; still run the
      // ayah search so matching texts appear too. Cap the list for UI.
      final results = _service.searchAyahs(query);
      _ayahs = results.length > 100 ? results.sublist(0, 100) : results;
      _searched = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.quranSearchTitle)),
      body: QuranLibraryGate(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: l10n.quranSearchHint,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
                onChanged: _onChanged,
              ),
            ),
            Expanded(child: _buildResults(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    final l10n = S.of(context);
    if (!_searched) return const SizedBox.shrink();
    if (_surahs.isEmpty && _ayahs.isEmpty) {
      return Center(child: Text(l10n.quranSearchEmpty));
    }
    final hafsStyle = QuranLibrary().hafsStyle;
    return ListView(
      children: [
        if (_surahs.isNotEmpty) ...[
          _SectionHeader(text: l10n.surahs),
          for (final surah in _surahs)
            ListTile(
              leading: CircleAvatar(
                child: Text('${surah.surahNumber}'),
              ),
              title: Text(
                surah.arabicName,
                style: hafsStyle,
              ),
              subtitle: Text(surah.englishName),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(
                QuranSurahDisplayScreen(surahNumber: surah.surahNumber),
              ),
            ),
        ],
        if (_ayahs.isNotEmpty) ...[
          _SectionHeader(text: '${l10n.ayahPlural} (${_ayahs.length})'),
          for (final ayah in _ayahs)
            ListTile(
              title: Text(
                ayah.text,
                style: hafsStyle,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                '${ayah.arabicName ?? ''} • ${l10n.ayahSingular} ${ayah.ayahNumber} • ${l10n.juz} ${ayah.juz}',
              ),
              trailing: const Icon(Icons.menu_book_outlined),
              onTap: () => context.push(
                QuranReadScreen(
                  target: QuranAyahTarget.fromAyah(ayah),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
