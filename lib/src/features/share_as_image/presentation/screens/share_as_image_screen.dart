import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/shared/widgets/loading.dart';
import 'package:muslim/src/features/duas/data/models/dua_item.dart';
import 'package:muslim/src/features/share_as_image/data/models/shareable_content.dart';
import 'package:muslim/src/features/share_as_image/presentation/components/share_image_bottom_bar.dart';
import 'package:muslim/src/features/share_as_image/presentation/components/share_image_settings_editor.dart';
import 'package:muslim/src/features/share_as_image/presentation/components/widgets/shareable_image_card.dart';
import 'package:muslim/src/features/share_as_image/presentation/controller/cubit/share_image_cubit.dart';
import 'package:muslim/src/features/zikr_viewer/data/models/zikr_content.dart';

class ShareAsImageScreen extends StatelessWidget {
  final ShareImageInput input;

  const ShareAsImageScreen({super.key, required this.input});

  /// Share an adhkar/zikr content entry as an image.
  ShareAsImageScreen.zikr(DbContent dbContent, {super.key}) : input = ZikrShareInput(dbContent);

  /// Share a dua (default catalog or user-created) as an image.
  ShareAsImageScreen.dua(DbDua dua, {super.key}) : input = DuaShareInput(dua);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<ShareImageCubit>()..start(input),
      child: BlocBuilder<ShareImageCubit, ShareImageState>(
        builder: (context, state) {
          final s = S.of(context);
          final theme = Theme.of(context);
          final scheme = theme.colorScheme;

          if (state is! ShareImageLoadedState) {
            return Scaffold(
              backgroundColor: scheme.surface,
              appBar: AppBar(
                elevation: 0,
                centerTitle: true,
                backgroundColor: scheme.surface,
                title: Text(s.shareAsImage),
              ),
              body: const Loading(),
            );
          }

          final cubit = context.read<ShareImageCubit>();

          return Scaffold(
            backgroundColor: scheme.surface,
            appBar: AppBar(
              elevation: 0,
              scrolledUnderElevation: 0,
              backgroundColor: scheme.surface,
              centerTitle: true,
              title: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    s.shareAsImage,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    state.content.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              actions: const [ShareImageBaractionButtons()],
              bottom: state.showLoadingIndicator
                  ? PreferredSize(
                      preferredSize: const Size.fromHeight(3),
                      child: LinearProgressIndicator(
                        minHeight: 3,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    )
                  : null,
            ),
            body: Stack(
              fit: StackFit.expand,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        scheme.surfaceContainerLow,
                        scheme.surface,
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: -120,
                  right: -90,
                  child: _Glow(color: scheme.primary.withValues(alpha: .12)),
                ),
                Positioned(
                  bottom: -140,
                  left: -100,
                  child: _Glow(color: scheme.secondary.withValues(alpha: .10)),
                ),
                PageView.builder(
                  controller: cubit.pageController,
                  itemCount: state.splittedMatn.length,
                  onPageChanged: cubit.onPageChanged,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                      child: Center(
                        child: FittedBox(
                          child: Container(
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: .28),
                                  blurRadius: 28,
                                  offset: const Offset(0, 14),
                                ),
                              ],
                            ),
                            child: RepaintBoundary(
                              key: cubit.imageKeys[index],
                              child: MediaQuery.withNoTextScaling(
                                child: ShareableImageCard(
                                  content: state.content,
                                  settings: state.settings,
                                  shareImageSettings: state.shareImageSettings,
                                  matnRange: state.splittedMatn[index],
                                  splittedLength: state.splittedMatn.length,
                                  splittedIndex: index,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                if (state.splittedMatn.length > 1)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 14,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest.withValues(
                            alpha: .92,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: scheme.outlineVariant.withValues(alpha: .5),
                          ),
                        ),
                        child: Text(
                          '${state.activeIndex + 1} / ${state.splittedMatn.length}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            bottomNavigationBar: const ShareImageBottomBar(),
          );
        },
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  final Color color;

  const _Glow({required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: 280,
        height: 280,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

class ShareImageBaractionButtons extends StatelessWidget {
  const ShareImageBaractionButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cubit = context.read<ShareImageCubit>();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: s.shareImageCustomize,
          onPressed: () => showShareImageSettingsSheet(context),
          icon: const Icon(Icons.tune_rounded),
        ),
        IconButton(
          tooltip: s.saveToGallery,
          onPressed: () async {
            await cubit.saveToGallery();
          },
          icon: const Icon(Icons.download_rounded),
        ),
        Builder(
          builder: (context) {
            return IconButton(
              tooltip: s.share,
              onPressed: () async {
                await cubit.shareImage(context);
              },
              icon: const Icon(Icons.ios_share_rounded),
            );
          },
        ),
      ],
    );
  }
}
