import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/extensions/extension.dart';
import 'package:muslim/src/core/shared/dialogs/yes_no_dialog.dart';
import 'package:muslim/src/features/duas/data/models/dua_category.dart';
import 'package:muslim/src/features/duas/data/models/dua_item.dart';
import 'package:muslim/src/features/duas/presentation/components/dua_editor.dart';
import 'package:muslim/src/features/duas/presentation/controller/cubit/duas_cubit.dart';
import 'package:muslim/src/features/duas/presentation/screens/dua_viewer_screen.dart';
import 'package:muslim/src/features/home/presentation/components/tab_icon.dart';

/// List tile for one dua. User duas get swipe actions (edit/delete);
/// default (remote) duas are read-only.
class DuaCard extends StatelessWidget {
  final DbDua dua;

  const DuaCard({super.key, required this.dua});

  @override
  Widget build(BuildContext context) {
    final body = _DuaCardBody(dua: dua);

    if (!dua.isUser) return body;

    return Slidable(
      startActionPane: ActionPane(
        extentRatio: 0.3,
        motion: const BehindMotion(),
        children: [
          SlidableAction(
            backgroundColor: Colors.green.withValues(alpha: 0.5),
            icon: Icons.edit,
            label: S.of(context).edit,
            onPressed: (_) async {
              final result = await showDuaEditorBottomSheet(
                context: context,
                dua: dua,
              );
              if (!context.mounted) return;
              await applyDuaEditorResult(context, result);
            },
          ),
        ],
      ),
      endActionPane: ActionPane(
        extentRatio: 0.3,
        motion: const BehindMotion(),
        children: [
          SlidableAction(
            backgroundColor: Colors.red.withValues(alpha: 0.5),
            icon: Icons.delete,
            label: S.of(context).delete,
            onPressed: (_) async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (_) =>
                    YesOrNoDialog(msg: S.of(context).deleteDuaConfirm),
              );
              if (confirmed != true || !context.mounted || dua.id == null) {
                return;
              }
              await context.read<DuasCubit>().deleteUserDua(dua.id!);
            },
          ),
        ],
      ),
      child: body,
    );
  }
}

class _DuaCardBody extends StatelessWidget {
  final DbDua dua;

  const _DuaCardBody({required this.dua});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final s = S.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Material(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push(DuaViewerScreen(dua: dua)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: dua.isUser
                      ? Icon(
                          Icons.person_outline,
                          color: colorScheme.onPrimaryContainer,
                          size: 24,
                        )
                      : SvgPicture.asset(
                          kDuaHandsOutlineAsset,
                          width: 24,
                          height: 24,
                          colorFilter: ColorFilter.mode(
                            colorScheme.onPrimaryContainer,
                            BlendMode.srcIn,
                          ),
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dua.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dua.text,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.6,
                          color: colorScheme.onSurface.withValues(alpha: 0.65),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _DuaTag(
                            label: duaCategoryLabel(context, dua.category),
                            color: colorScheme.secondaryContainer,
                            textColor: colorScheme.onSecondaryContainer,
                          ),
                          _DuaTag(
                            label: dua.isUser ? s.myDuas : s.authenticDuas,
                            color: dua.isUser
                                ? colorScheme.tertiaryContainer
                                : colorScheme.surfaceContainerHighest,
                            textColor: dua.isUser
                                ? colorScheme.onTertiaryContainer
                                : colorScheme.onSurfaceVariant,
                          ),
                          if (dua.hadithGrade.isNotEmpty)
                            _DuaTag(
                              label: dua.hadithGrade,
                              color: colorScheme.surfaceContainerHighest,
                              textColor: colorScheme.onSurfaceVariant,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right,
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DuaTag extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;

  const _DuaTag({
    required this.label,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, color: textColor),
      ),
    );
  }
}
