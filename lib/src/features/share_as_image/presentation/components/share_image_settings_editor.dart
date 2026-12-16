import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/shared/widgets/loading.dart';
import 'package:muslim/src/core/values/constant.dart';
import 'package:muslim/src/features/share_as_image/data/models/share_background_style.dart';
import 'package:muslim/src/features/share_as_image/data/repository/share_as_image_const.dart';
import 'package:muslim/src/features/share_as_image/presentation/components/widgets/color_swatch_builder.dart';
import 'package:muslim/src/features/share_as_image/presentation/controller/cubit/share_image_cubit.dart';

/// Opens the share-as-image design editor as a theme-aware modal bottom sheet.
Future<void> showShareImageSettingsSheet(BuildContext context) {
  final cubit = context.read<ShareImageCubit>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: const ShareImageSettingsEditor(),
    ),
  );
}

class ShareImageSettingsEditor extends StatelessWidget {
  const ShareImageSettingsEditor({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ShareImageCubit>();
    final s = S.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return BlocBuilder<ShareImageCubit, ShareImageState>(
      bloc: cubit,
      builder: (context, state) {
        if (state is! ShareImageLoadedState) {
          return const SizedBox(height: 320, child: Loading());
        }
        final settings = state.shareImageSettings;
        final fontSize = settings.fontSize.clamp(10, 60).toDouble();

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .86,
          ),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.onSurfaceVariant.withValues(alpha: .35),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 8, 4),
                child: Row(
                  children: [
                    Icon(Icons.tune_rounded, color: scheme.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.shareImageCustomize,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: s.done,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: .5)),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  children: [
                    /// COLORS
                    _SectionHeader(
                      icon: Icons.palette_outlined,
                      title: s.shareImageColors,
                      trailing: TextButton.icon(
                        onPressed: () => cubit.resetColors(),
                        icon: const Icon(Icons.restart_alt_rounded, size: 18),
                        label: Text(s.reset),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      runSpacing: 10,
                      spacing: 10,
                      children: [
                        ColorSwatchBuilder(
                          title: s.titleColor,
                          apply: (color) => cubit.updateTitleColor(color),
                          colorSwatchList: kShareImageColorsList,
                          colorToTrack: settings.titleTextColor,
                        ),
                        ColorSwatchBuilder(
                          title: s.textColor,
                          apply: (color) => cubit.updateTextColor(color),
                          colorSwatchList: kShareImageColorsList,
                          colorToTrack: settings.bodyTextColor,
                        ),
                        ColorSwatchBuilder(
                          title: s.subtitleColor,
                          apply: (color) => cubit.updateAdditionalTextColor(color),
                          colorSwatchList: kShareImageColorsList,
                          colorToTrack: settings.additionalTextColor,
                        ),
                        ColorSwatchBuilder(
                          title: s.backgroundColor,
                          apply: (color) => cubit.updateBackgroundColor(color),
                          colorSwatchList: kShareImageColorsList,
                          colorToTrack: settings.backgroundColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FilledButton.tonalIcon(
                        onPressed: () => cubit.applyColorsFromTheme(scheme),
                        icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                        label: Text(s.shareImageMatchTheme),
                      ),
                    ),

                    const SizedBox(height: 18),
                    Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: .5)),
                    const SizedBox(height: 16),

                    /// BACKGROUND STYLE
                    _SectionHeader(
                      icon: Icons.wallpaper_rounded,
                      title: s.shareImageBackgroundStyle,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      runSpacing: 8,
                      spacing: 8,
                      children: [
                        for (final style in ShareBackgroundStyle.values)
                          _OptionChip(
                            label: style.label(s),
                            icon: _iconForStyle(style),
                            selected: settings.backgroundStyle == style,
                            onTap: () => cubit.updateBackgroundStyle(style),
                          ),
                      ],
                    ),

                    const SizedBox(height: 18),
                    Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: .5)),
                    const SizedBox(height: 16),

                    /// TYPOGRAPHY
                    _SectionHeader(
                      icon: Icons.font_download_outlined,
                      title: s.shareImageTypography,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      s.shareImageBodyFont,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      runSpacing: 8,
                      spacing: 8,
                      children: [
                        for (final font in kShareImageFonts)
                          _OptionChip(
                            label: font.label,
                            fontFamily: font.family,
                            selected: settings.bodyFontFamily == font.family,
                            onTap: () => cubit.updateBodyFontFamily(font.family),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: settings.titleFontFamily,
                      decoration: InputDecoration(
                        labelText: s.shareImageTitleFont,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        isDense: true,
                      ),
                      items: [
                        for (final font in kShareImageFonts)
                          DropdownMenuItem(
                            value: font.family,
                            child: Text(
                              font.label,
                              style: TextStyle(fontFamily: font.family),
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) cubit.updateTitleFontFamily(value);
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text(
                          s.shareImageFontSize,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: s.fontDecreaseSize,
                          onPressed: cubit.decreaseFontSize,
                          icon: const Icon(Icons.remove_circle_outline_rounded),
                        ),
                        SizedBox(
                          width: 34,
                          child: Text(
                            '${fontSize.round()}',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: s.fontIncreaseSize,
                          onPressed: cubit.increaseFontSize,
                          icon: const Icon(Icons.add_circle_outline_rounded),
                        ),
                        IconButton(
                          tooltip: s.fontResetSize,
                          onPressed: cubit.resetFontSize,
                          icon: const Icon(Icons.restart_alt_rounded),
                        ),
                      ],
                    ),
                    Slider(
                      value: fontSize,
                      min: 10,
                      max: 60,
                      divisions: 50,
                      label: '${fontSize.round()}',
                      onChanged: (value) => cubit.updateFontSize(value),
                    ),

                    const SizedBox(height: 8),
                    Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: .5)),
                    const SizedBox(height: 16),

                    /// CONTENT OPTIONS
                    _SectionHeader(
                      icon: Icons.article_outlined,
                      title: s.shareImageContentOptions,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      runSpacing: 8,
                      spacing: 8,
                      children: [
                        if (state.content.isZikr)
                          _OptionChip(
                            label: s.showZikrIndex,
                            selected: settings.showZikrIndex,
                            onTap: () => cubit.updateShowZikrIndex(
                              value: !settings.showZikrIndex,
                            ),
                          ),
                        _OptionChip(
                          label: s.showFadl,
                          selected: settings.showFadl,
                          onTap: () => cubit.uodateShowFadl(
                            value: !settings.showFadl,
                          ),
                        ),
                        _OptionChip(
                          label: s.showSourceOfZikr,
                          selected: settings.showSource,
                          onTap: () => cubit.updateShowSource(
                            value: !settings.showSource,
                          ),
                        ),
                        _OptionChip(
                          label: s.showDiacritics,
                          selected: !settings.removeDiacritics,
                          onTap: () => cubit.toggleRemoveDiacritics(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  IconData _iconForStyle(ShareBackgroundStyle style) => switch (style) {
    ShareBackgroundStyle.pattern => Icons.texture_rounded,
    ShareBackgroundStyle.mosque => Icons.mosque_rounded,
    ShareBackgroundStyle.frame => Icons.crop_free_rounded,
    ShareBackgroundStyle.plain => Icons.circle_outlined,
  };
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;

  const _SectionHeader({required this.icon, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 20, color: scheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _OptionChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final String? fontFamily;

  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.fontFamily,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? scheme.onPrimary : scheme.onSurface,
          fontFamily: fontFamily,
        ),
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: scheme.primary,
      backgroundColor: scheme.surfaceContainerHighest,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      avatar: icon == null
          ? null
          : Icon(
              icon,
              size: 18,
              color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
      onSelected: (_) => onTap(),
    );
  }
}
