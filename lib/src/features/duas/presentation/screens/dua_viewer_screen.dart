import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/extensions/extension.dart';
import 'package:muslim/src/core/functions/show_toast.dart';
import 'package:muslim/src/core/models/editor_result.dart';
import 'package:muslim/src/features/duas/data/models/dua_category.dart';
import 'package:muslim/src/features/duas/data/models/dua_item.dart';
import 'package:muslim/src/features/duas/presentation/components/dua_editor.dart';
import 'package:muslim/src/features/share_as_image/presentation/screens/share_as_image_screen.dart';
import 'package:share_plus/share_plus.dart';

/// Full-screen reader for a single dua: text, source/fadl (for default
/// duas), copy/share, and edit/delete for user duas.
class DuaViewerScreen extends StatefulWidget {
  final DbDua dua;

  const DuaViewerScreen({super.key, required this.dua});

  @override
  State<DuaViewerScreen> createState() => _DuaViewerScreenState();
}

class _DuaViewerScreenState extends State<DuaViewerScreen> {
  late DbDua _dua;

  @override
  void initState() {
    super.initState();
    _dua = widget.dua;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final s = S.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.duas),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: s.shareAsImage,
            icon: const Icon(Icons.image_outlined),
            onPressed: _shareAsImage,
          ),
          IconButton(
            tooltip: s.copy,
            icon: const Icon(Icons.content_copy_outlined),
            onPressed: _copy,
          ),
          IconButton(
            tooltip: s.share,
            icon: const Icon(Icons.share_outlined),
            onPressed: _share,
          ),
          if (_dua.isUser) ...[
            IconButton(
              tooltip: s.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: _edit,
            ),
            IconButton(
              tooltip: s.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 6,
              children: [
                // Explicit label colours: the presets' chipTheme
                // labelStyle defines no colour (inherit: false), so a
                // bare Chip label can clash with its container colour.
                Chip(
                  label: Text(duaCategoryLabel(context, _dua.category)),
                  labelStyle: TextStyle(
                    color: colorScheme.onPrimaryContainer,
                  ),
                  backgroundColor: colorScheme.primaryContainer,
                  side: BorderSide.none,
                ),
                Chip(
                  label: Text(_dua.isUser ? s.myDuas : s.authenticDuas),
                  labelStyle: TextStyle(
                    color: _dua.isUser
                        ? colorScheme.onTertiaryContainer
                        : colorScheme.onSurfaceVariant,
                  ),
                  side: BorderSide.none,
                  backgroundColor: _dua.isUser
                      ? colorScheme.tertiaryContainer
                      : colorScheme.surfaceContainerHighest,
                ),
                Chip(
                  label: Text(duaSourceTypeLabel(context, _dua.sourceType)),
                  labelStyle: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  avatar: Icon(
                    _dua.sourceType == DuaSourceType.quran
                        ? Icons.menu_book
                        : (_dua.sourceType == DuaSourceType.hadith
                              ? Icons.fact_check_outlined
                              : Icons.person_outline),
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  side: BorderSide.none,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _dua.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SelectableText(
              _dua.text,
              style: const TextStyle(fontSize: 21, height: 2),
            ),
            if (_dua.fadl.isNotEmpty) ...[
              const SizedBox(height: 24),
              _InfoSection(
                icon: Icons.star_outline,
                title: s.duaFadl,
                body: _dua.fadl,
              ),
            ],
            if (_dua.source.isNotEmpty) ...[
              const SizedBox(height: 16),
              _InfoSection(
                icon: Icons.menu_book_outlined,
                title: s.duaSource,
                body: _dua.source,
              ),
            ],
            if (_dua.hadithGrade.isNotEmpty) ...[
              const SizedBox(height: 16),
              _InfoSection(
                icon: Icons.verified_outlined,
                title: s.duaHadithGrade,
                body: _dua.hadithGrade,
              ),
            ],
            if (_dua.referenceNumber.isNotEmpty) ...[
              const SizedBox(height: 16),
              _InfoSection(
                icon: Icons.bookmark_border,
                title: s.duaReferenceNumber,
                body: _dua.referenceNumber,
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            IconButton.outlined(
              tooltip: s.copy,
              onPressed: _copy,
              icon: const Icon(Icons.content_copy_outlined),
            ),
            const SizedBox(width: 8),
            IconButton.outlined(
              tooltip: s.shareAsImage,
              onPressed: _shareAsImage,
              icon: const Icon(Icons.image_outlined),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: _share,
                icon: const Icon(Icons.share_outlined),
                label: Text(s.share),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _dua.sharedText()));
    if (!mounted) return;
    await showToast(msg: S.of(context).copiedToClipboard);
  }

  Future<void> _share() async {
    await SharePlus.instance.share(
      ShareParams(text: _dua.sharedText(), subject: _dua.title),
    );
  }

  void _shareAsImage() {
    context.push(ShareAsImageScreen.dua(_dua));
  }

  Future<void> _edit() async {
    final result = await showDuaEditorBottomSheet(context: context, dua: _dua);
    if (!mounted) return;
    final deleted = await applyDuaEditorResult(context, result);
    if (!mounted) return;
    if (deleted) {
      Navigator.pop(context);
      return;
    }
    // Reflect the edit without leaving the screen.
    setState(() {
      _dua = _dua.copyWith(
        title: result?.value.title ?? _dua.title,
        text: result?.value.text ?? _dua.text,
        category: result?.value.category ?? _dua.category,
      );
    });
  }

  Future<void> _delete() async {
    final deleted = await applyDuaEditorResult(
      context,
      EditorResult(action: EditorActionEnum.delete, value: _dua),
    );
    if (deleted && mounted) Navigator.pop(context);
  }
}

class _InfoSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _InfoSection({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(body, style: const TextStyle(fontSize: 15, height: 1.7)),
        ],
      ),
    );
  }
}
