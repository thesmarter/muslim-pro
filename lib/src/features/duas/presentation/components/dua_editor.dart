import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/models/editor_result.dart';
import 'package:muslim/src/core/shared/custom_inputs/text_field.dart';
import 'package:muslim/src/core/shared/dialogs/yes_no_dialog.dart';
import 'package:muslim/src/features/duas/data/models/dua_category.dart';
import 'package:muslim/src/features/duas/data/models/dua_item.dart';
import 'package:muslim/src/features/duas/presentation/controller/cubit/duas_cubit.dart';
import 'package:muslim/src/features/showcase_tour/presentation/showcase_tour_coordinator.dart';
import 'package:showcaseview/showcaseview.dart';

/// Opens the add/edit dua bottom sheet (mirrors the tally editor pattern).
/// Returns an [EditorResult] with add/edit/delete, or null when cancelled.
Future<EditorResult<DbDua>?> showDuaEditorBottomSheet({
  required BuildContext context,
  DbDua? dua,

  /// Called once with a callback that closes the sheet (pops it with a null
  /// result). Used by the showcase tour to dismiss the editor when its step
  /// finishes.
  ValueChanged<VoidCallback>? onRegisterClose,
}) {
  return showModalBottomSheet<EditorResult<DbDua>?>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      final editorKey = GlobalKey<_DuaEditorState>();
      onRegisterClose?.call(() => editorKey.currentState?._closeFromTour());
      return SafeArea(
        child: _DuaEditor(key: editorKey, dua: dua),
      );
    },
  );
}

/// Applies an editor result to [DuasCubit] (delete asks for confirmation
/// first). Returns true when a dua was deleted so callers showing a detail
/// screen for it can pop.
Future<bool> applyDuaEditorResult(
  BuildContext context,
  EditorResult<DbDua>? result,
) async {
  if (result == null) return false;
  final cubit = context.read<DuasCubit>();

  switch (result.action) {
    case EditorActionEnum.add:
      await cubit.addUserDua(
        title: result.value.title,
        text: result.value.text,
        category: result.value.category,
      );
      return false;
    case EditorActionEnum.edit:
      await cubit.updateUserDua(result.value);
      return false;
    case EditorActionEnum.delete:
      if (!context.mounted) return false;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => YesOrNoDialog(msg: S.of(context).deleteDuaConfirm),
      );
      if (confirmed != true) return false;
      final id = result.value.id;
      if (id != null) await cubit.deleteUserDua(id);
      return true;
    case EditorActionEnum.none:
      return false;
  }
}

class _DuaEditor extends StatefulWidget {
  final DbDua? dua;
  const _DuaEditor({super.key, this.dua});

  @override
  State<_DuaEditor> createState() => _DuaEditorState();
}

class _DuaEditorState extends State<_DuaEditor> {
  late final TextEditingController _titleController;
  late final TextEditingController _textController;
  final _formKey = GlobalKey<FormState>();

  String _categoryKey = DuaCategory.general.storageKey;

  bool get _isEditing => widget.dua != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.dua?.title ?? '');
    _textController = TextEditingController(text: widget.dua?.text ?? '');
    _categoryKey = widget.dua?.category ?? DuaCategory.general.storageKey;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final s = S.of(context);

    // In add mode the whole form is a showcase tour step; in edit mode it is
    // shown plainly (the tour only ever opens the add editor).
    final editorContent = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        Row(
          children: [
            CircleAvatar(
              backgroundColor: colorScheme.primaryContainer,
              child: Icon(
                _isEditing ? Icons.edit_outlined : Icons.add,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              _isEditing ? s.editDua : s.addDua,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        _SectionLabel(label: s.duaTitle),
        const SizedBox(height: 8),
        UserTextFormField(
          autoFocus: true,
          controller: _titleController,
          hintText: s.duaTitleHint,
          textInputAction: TextInputAction.next,
          validator: (p0) => p0 == null || p0.trim().isEmpty ? s.fieldIsRequired : null,
        ),

        const SizedBox(height: 16),
        _SectionLabel(label: s.duaCategory),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _categoryKey,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.category_outlined),
          ),
          items: DuaCategory.values
              .map(
                (category) => DropdownMenuItem<String>(
                  value: category.storageKey,
                  child: Text(category.localizedName(context)),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) _categoryKey = value;
          },
        ),

        const SizedBox(height: 16),
        _SectionLabel(label: s.duaText),
        const SizedBox(height: 8),
        UserTextFormField(
          controller: _textController,
          hintText: s.duaTextHint,
          maxLines: 5,
          textInputAction: TextInputAction.newline,
          validator: (p0) => p0 == null || p0.trim().isEmpty ? s.fieldIsRequired : null,
        ),

        const SizedBox(height: 28),
        Row(
          children: [
            if (_isEditing) ...[
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.error,
                    side: BorderSide(color: colorScheme.error),
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(s.delete),
                  onPressed: () => Navigator.pop(
                    context,
                    EditorResult(
                      action: EditorActionEnum.delete,
                      value: widget.dua!,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                onPressed: _onSubmit,
                icon: Icon(_isEditing ? Icons.check : Icons.add),
                label: Text(_isEditing ? s.edit : s.add),
              ),
            ),
          ],
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUnfocus,
          child: _isEditing
              ? editorContent
              : Showcase(
                  key: ShowcaseTourKeys.duasAddScreen,
                  title: s.showcaseTourDuasAddScreen,
                  description: s.showcaseTourDuasAddScreenDesc,
                  child: editorContent,
                ),
        ),
      ),
    );
  }

  /// Pops the sheet without a result; used by the showcase tour to close
  /// the editor when its tour step finishes.
  void _closeFromTour() {
    if (mounted) Navigator.of(context).pop();
  }

  void _onSubmit() {
    if (!_formKey.currentState!.validate()) return;

    final title = _titleController.text.trim();
    final text = _textController.text.trim();

    final dua = (widget.dua ?? const DbDua(title: '', text: '', origin: DuaOrigin.user)).copyWith(
      title: title,
      text: text,
      category: _categoryKey,
    );

    Navigator.pop(
      context,
      EditorResult(
        action: _isEditing ? EditorActionEnum.edit : EditorActionEnum.add,
        value: dua,
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
