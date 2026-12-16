import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/features/share_as_image/data/models/share_background_style.dart';
import 'package:muslim/src/features/share_as_image/presentation/controller/cubit/share_image_cubit.dart';

class ShareImageBottomBar extends StatelessWidget {
  const ShareImageBottomBar({super.key});

  IconData _backgroundIcon(ShareBackgroundStyle style) => switch (style) {
    ShareBackgroundStyle.pattern => Icons.texture_rounded,
    ShareBackgroundStyle.mosque => Icons.mosque_rounded,
    ShareBackgroundStyle.frame => Icons.crop_free_rounded,
    ShareBackgroundStyle.plain => Icons.circle_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final shareImageCubit = context.read<ShareImageCubit>();
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<ShareImageCubit, ShareImageState>(
      bloc: shareImageCubit,
      builder: (context, state) {
        if (state is! ShareImageLoadedState) return const SizedBox.shrink();
        final settings = state.shareImageSettings;
        final diacriticsEnabled = !settings.removeDiacritics;
        final fontSize = settings.fontSize.clamp(10, 60);

        return Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            border: Border(
              top: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: .45),
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 58,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  /// Diacritics toggle
                  IconButton(
                    tooltip: s.showDiacritics,
                    onPressed: shareImageCubit.toggleRemoveDiacritics,
                    style: IconButton.styleFrom(
                      backgroundColor: diacriticsEnabled
                          ? scheme.primaryContainer
                          : Colors.transparent,
                      foregroundColor: diacriticsEnabled
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                    icon: const Icon(Icons.text_format_rounded),
                  ),

                  /// Font size stepper
                  Container(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(alpha: .65),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: s.fontDecreaseSize,
                          visualDensity: VisualDensity.compact,
                          onPressed: shareImageCubit.decreaseFontSize,
                          icon: const Icon(Icons.remove_rounded),
                        ),
                        SizedBox(
                          width: 34,
                          child: Text(
                            '${fontSize.round()}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: s.fontIncreaseSize,
                          visualDensity: VisualDensity.compact,
                          onPressed: shareImageCubit.increaseFontSize,
                          icon: const Icon(Icons.add_rounded),
                        ),
                      ],
                    ),
                  ),

                  /// Quick background cycle
                  IconButton(
                    tooltip: '${s.shareImageBackgroundStyle}: ${settings.backgroundStyle.label(s)}',
                    onPressed: shareImageCubit.cycleBackgroundStyle,
                    icon: Icon(_backgroundIcon(settings.backgroundStyle)),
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
