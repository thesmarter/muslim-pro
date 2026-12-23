import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:bloc/bloc.dart';
import 'package:capture_widget/core/widget_capture_controller.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:gal/gal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/extensions/extension_platform.dart';
import 'package:muslim/src/core/functions/print.dart';
import 'package:muslim/src/core/functions/show_toast.dart';
import 'package:muslim/src/features/duas/data/models/dua_item.dart';
import 'package:muslim/src/features/home/data/repository/hisn_db_helper.dart';
import 'package:muslim/src/features/share_as_image/data/models/share_background_style.dart';
import 'package:muslim/src/features/share_as_image/data/models/share_image_settings.dart';
import 'package:muslim/src/features/share_as_image/data/models/shareable_content.dart';
import 'package:muslim/src/features/share_as_image/data/models/shareable_image_card_settings.dart';
import 'package:muslim/src/features/share_as_image/data/repository/share_as_image_const.dart';
import 'package:muslim/src/features/share_as_image/data/repository/share_as_image_repo.dart';
import 'package:muslim/src/features/zikr_viewer/data/models/zikr_content.dart';
import 'package:muslim/src/features/zikr_viewer/data/models/zikr_content_extension.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

part 'share_image_state.dart';

class ShareImageCubit extends Cubit<ShareImageState> {
  final ShareAsImageRepo shareAsImageRepo;
  TransformationController transformationController = TransformationController();

  final CaptureWidgetController captureWidgetController = CaptureWidgetController();
  final PageController pageController = PageController();
  late final List<GlobalKey> imageKeys;

  ShareImageCubit(this.shareAsImageRepo) : super(ShareImageLoadingState());

  Future onPageChanged(int index) async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    emit(state.copyWith(activeIndex: index));
  }

  ///MARK: Split

  /// Splits [text] into balanced pages around word boundaries so each page
  /// fits comfortably inside the 1080x1080 card without shrinking the text
  /// to an unreadable size.
  List<TextRange> splitTextIntoChunks(
    String text, {
    int maxCharsPerPage = kShareImageMaxCharsPerPage,
  }) {
    if (text.trim().isEmpty) {
      return [TextRange(start: 0, end: text.length)];
    }
    final tokens = RegExp(r'\S+').allMatches(text).toList();
    if (tokens.isEmpty) {
      return [TextRange(start: 0, end: text.length)];
    }

    final totalLength = tokens.fold<int>(0, (sum, token) => sum + token.end - token.start);
    final chunkCount = (totalLength / maxCharsPerPage).ceil().clamp(
      1,
      tokens.length,
    );
    final targetLength = (totalLength / chunkCount).ceil();

    final ranges = <TextRange>[];
    var chunkStart = 0;
    var chunkLength = 0;
    var chunksClosed = 0;

    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      final tokenLength = token.end - token.start;
      final extra = chunkLength == 0 ? 0 : 1;

      final canCloseChunk =
          chunksClosed < chunkCount - 1 &&
          chunkLength > 0 &&
          chunkLength + extra + tokenLength > targetLength;

      if (canCloseChunk) {
        ranges.add(TextRange(start: chunkStart, end: tokens[i - 1].end));
        chunksClosed++;
        chunkStart = token.start;
        chunkLength = tokenLength;
      } else {
        chunkLength += extra + tokenLength;
      }
    }

    ranges.add(TextRange(start: chunkStart, end: tokens.last.end));
    return ranges;
  }

  FutureOr start(ShareImageInput input) async {
    final ShareImageSettings shareImageSettings = shareAsImageRepo.shareImageSettings;

    final ShareableContent content = switch (input) {
      ZikrShareInput(:final content) => await _buildZikrContent(content),
      DuaShareInput(:final dua) => _buildDuaContent(dua),
    };

    const settings = ShareableImageCardSettings.defaultSettings();

    final List<TextRange> splittedMatnRanges = splitTextIntoChunks(content.text);
    imageKeys = List.generate(splittedMatnRanges.length, (index) => GlobalKey());

    if (isClosed) return;
    emit(
      ShareImageLoadedState(
        content: content,
        shareImageSettings: shareImageSettings,
        showLoadingIndicator: false,
        settings: settings,
        splittedMatn: splittedMatnRanges,
        activeIndex: 0,
      ),
    );
  }

  Future<ShareableContent> _buildZikrContent(DbContent content) async {
    final containsQuran = content.content.contains('QuranText');
    final plainText = containsQuran ? await content.getPlainText() : content.content;
    final titleName = await _getTitleName(content.titleId);

    return ShareableContent(
      kind: ShareableContentKind.zikr,
      id: content.id,
      title: titleName,
      text: plainText,
      count: content.count,
      fadl: content.fadl,
      source: content.source,
      order: content.order,
      containsQuran: containsQuran,
      isFakeHadith: content.titleId < 0,
    );
  }

  ShareableContent _buildDuaContent(DbDua dua) {
    final title = dua.title.trim();
    return ShareableContent(
      kind: ShareableContentKind.dua,
      id: dua.id ?? 0,
      title: title.isEmpty ? 'دعاء' : title,
      text: dua.text,
      fadl: dua.fadl,
      source: dua.source,
      grade: dua.hadithGrade,
      reference: dua.referenceNumber,
    );
  }

  Future<String> _getTitleName(int titleId) async {
    if (titleId >= 0) {
      final title = await sl<HisnDBHelper>().getTitleById(id: titleId);
      return title.name;
    }
    return 'أحاديث منتشرة لا تصح';
  }

  /// MARK: ** EVENTS **

  FutureOr _updateSettings(ShareImageSettings shareImageSettings) async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    await shareAsImageRepo.updateShareImageSettings(shareImageSettings);
    if (isClosed) return;

    final currentState = this.state;
    if (currentState is! ShareImageLoadedState) return;
    emit(currentState.copyWith(shareImageSettings: shareImageSettings));
  }

  /// MARK: Colors EVENTS

  Future<void> updateTextColor(Color color) async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    await _updateSettings(state.shareImageSettings.copyWith(bodyTextColor: color));
  }

  Future<void> updateTitleColor(Color color) async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    await _updateSettings(state.shareImageSettings.copyWith(titleTextColor: color));
  }

  Future<void> updateBackgroundColor(Color color) async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    await _updateSettings(state.shareImageSettings.copyWith(backgroundColor: color));
  }

  Future<void> updateAdditionalTextColor(Color color) async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    await _updateSettings(
      state.shareImageSettings.copyWith(additionalTextColor: color),
    );
  }

  Future<void> applyColorsFromTheme(ColorScheme scheme) async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    final isDark = scheme.brightness == Brightness.dark;
    await _updateSettings(
      state.shareImageSettings.copyWith(
        backgroundColor: isDark ? scheme.surface : scheme.surfaceContainerLowest,
        titleTextColor: scheme.primary,
        bodyTextColor: scheme.onSurface,
        additionalTextColor: scheme.onSurfaceVariant,
      ),
    );
  }

  Future<void> resetColors() async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    await _updateSettings(
      state.shareImageSettings.copyWith(
        titleTextColor: kShareImageTitleTextColor,
        bodyTextColor: kShareImageBodyTextColor,
        additionalTextColor: kShareImageAdditionalTextColor,
        backgroundColor: kShareImageBackgroundColor,
      ),
    );
  }

  /// MARK: Appearance EVENTS

  Future<void> updateBackgroundStyle(ShareBackgroundStyle style) async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    await _updateSettings(state.shareImageSettings.copyWith(backgroundStyle: style));
  }

  Future<void> cycleBackgroundStyle() async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    const styles = ShareBackgroundStyle.values;
    final currentIndex = styles.indexOf(state.shareImageSettings.backgroundStyle);
    final nextStyle = styles[(currentIndex + 1) % styles.length];
    await updateBackgroundStyle(nextStyle);
  }

  Future<void> updateBodyFontFamily(String family) async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    await _updateSettings(state.shareImageSettings.copyWith(bodyFontFamily: family));
  }

  Future<void> updateTitleFontFamily(String family) async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    await _updateSettings(state.shareImageSettings.copyWith(titleFontFamily: family));
  }

  /// MARK: Font EVENTS

  Future<void> _changFontSize(double value) async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    final double tempValue = value.clamp(10, 60);
    await _updateSettings(state.shareImageSettings.copyWith(fontSize: tempValue));
  }

  Future<void> updateFontSize(double value) => _changFontSize(value);

  void increaseFontSize() {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;
    _changFontSize(state.shareImageSettings.fontSize + 1);
  }

  void decreaseFontSize() {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;
    _changFontSize(state.shareImageSettings.fontSize - 1);
  }

  void resetFontSize() {
    _changFontSize(25);
  }

  /// MARK: General EVENTS
  Future<void> updateImageQuality(double value) async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    await _updateSettings(state.shareImageSettings.copyWith(imageQuality: value));
  }

  Future<void> uodateShowFadl({required bool value}) async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    await _updateSettings(state.shareImageSettings.copyWith(showFadl: value));
  }

  Future<void> updateShowSource({required bool value}) async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    await _updateSettings(state.shareImageSettings.copyWith(showSource: value));
  }

  Future<void> updateShowZikrIndex({required bool value}) async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    await _updateSettings(state.shareImageSettings.copyWith(showZikrIndex: value));
  }

  Future<void> toggleRemoveDiacritics() async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    await _updateSettings(
      state.shareImageSettings.copyWith(
        removeDiacritics: !state.shareImageSettings.removeDiacritics,
      ),
    );
  }

  Future<void> updateImageWidth({required int value}) async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    await _updateSettings(state.shareImageSettings.copyWith(imageWidth: value));
  }

  void fitImageToScreen(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final Size imageSize = captureWidgetController.getWidgetSize() ?? Size.zero;

    if (imageSize == Size.zero) return;

    // Calculate the scale factors for both width and height
    final double widthScale = screenSize.width / shareAsImageRepo.shareImageImageWidth;
    final double heightScale = screenSize.height / imageSize.height;

    // Choose the smaller scale to ensure the image fits within the screen
    final double scale = widthScale < heightScale ? widthScale : heightScale;

    // Create the fitMatrix with the uniform scale
    final Matrix4 fitMatrix = Matrix4.diagonal3Values(scale, scale, scale);

    // Center the image horizontally and vertically
    fitMatrix[12] = (screenSize.width - imageSize.width * scale) / 2;
    fitMatrix[13] = (screenSize.height - imageSize.height * scale) / 2;

    // Apply the transformation
    transformationController.value = fitMatrix;
  }

  /// MARK: Save Image

  Future<void> shareImage(BuildContext context) async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    emit(state.copyWith(showLoadingIndicator: true));
    const double pixelRatio = 2;

    final List<ByteData> filesData = [];
    final List<String> filesName = [];

    try {
      final captureWidgetController = CaptureWidgetController(
        imageKey: imageKeys[state.activeIndex],
      );
      final image = await captureWidgetController.getImage(pixelRatio);

      final byteData = await image?.toByteData(format: ImageByteFormat.png);

      if (byteData == null) return;

      final fileName = _getOutputFileName(
        state.content,
        state.activeIndex,
        state.splittedMatn.length,
      );

      filesData.add(byteData);
      filesName.add(fileName);

      if (kIsWeb) {
        await _saveWeb(filesData, fileName: filesName);
      } else if (PlatformExtension.isDesktop) {
        await _saveDesktop(filesData, fileName: filesName);
      } else {
        if (!context.mounted) return;
        await _savePhone(context, filesData);
      }
    } catch (e) {
      hisnPrint(e.toString());
    } finally {
      if (!isClosed) {
        final currentState = this.state;
        if (currentState is ShareImageLoadedState) {
          emit(currentState.copyWith(showLoadingIndicator: false));
        }
      }
    }
  }

  String _getOutputFileName(ShareableContent content, int index, int length) {
    final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    return '${content.filePrefix}-${content.id}_${index + 1}_of_$length-$timestamp.png';
  }

  Future _saveDesktop(List<ByteData> filesData, {required List<String> fileName}) async {
    final Uri? dirUri = await FilePicker.pickDirectory(
      dialogTitle: 'Please select an output file:',
    );

    if (dirUri == null) return;
    final String dir = dirUri.toFilePath();

    for (var i = 0; i < filesData.length; i++) {
      final Uint8List uint8List = filesData[i].buffer.asUint8List();
      final File file = File(path.join(dir, fileName[i]));
      await file.writeAsBytes(uint8List);
    }
  }

  /// Web: no file system or gallery — download each PNG via the
  /// browser's save dialog (FilePicker with bytes).
  Future _saveWeb(List<ByteData> filesData, {required List<String> fileName}) async {
    for (var i = 0; i < filesData.length; i++) {
      await FilePicker.saveFile(
        dialogTitle: 'Save image',
        fileName: fileName[i],
        bytes: filesData[i].buffer.asUint8List(),
      );
    }
  }

  Future _savePhone(BuildContext context, List<ByteData> filesData) async {
    final tempDir = await getTemporaryDirectory();

    final List<XFile> xFiles = [];
    for (int i = 0; i < filesData.length; i++) {
      final File file = await File('${tempDir.path}/SharedImage$i.png').create();
      await file.writeAsBytes(filesData[i].buffer.asUint8List());
      xFiles.add(XFile(file.path));
    }

    try {
      if (!context.mounted) return;
      final box = context.findRenderObject()! as RenderBox;
      await SharePlus.instance.share(
        ShareParams(
          files: xFiles,
          sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (e) {
      hisnPrint(e);
    } finally {
      for (final file in xFiles) {
        final fileObj = File(file.path);
        if (fileObj.existsSync()) {
          await fileObj.delete();
        }
      }
    }
  }

  Future<void> saveToGallery() async {
    final state = this.state;
    if (state is! ShareImageLoadedState) return;

    emit(state.copyWith(showLoadingIndicator: true));
    const double pixelRatio = 2;

    try {
      final captureWidgetController = CaptureWidgetController(
        imageKey: imageKeys[state.activeIndex],
      );
      final image = await captureWidgetController.getImage(pixelRatio);

      final byteData = await image?.toByteData(format: ImageByteFormat.png);

      if (byteData == null) return;

      final uint8List = byteData.buffer.asUint8List();

      if (kIsWeb) {
        final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
        await FilePicker.saveFile(
          dialogTitle: 'Save image',
          fileName: 'DownloadedImage_$timestamp.png',
          bytes: uint8List,
        );
        final messageContext = captureWidgetController.imageKey.currentContext;
        if (messageContext != null && messageContext.mounted) {
          showToast(
            msg: S.of(messageContext).imageSavedSuccessfully,
            type: ToastType.success,
          );
        }
        return;
      }

      final hasPermission = await Gal.hasPermission();
      if (!hasPermission) {
        await Gal.requestPermission();
      }

      final tempDir = await getTemporaryDirectory();
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final File file = await File(
        '${tempDir.path}/DownloadedImage_$timestamp.png',
      ).create();
      await file.writeAsBytes(uint8List);

      await Gal.putImage(file.path);
      final messageContext = captureWidgetController.imageKey.currentContext;
      if (messageContext != null && messageContext.mounted) {
        showToast(
          msg: S.of(messageContext).imageSavedSuccessfully,
          type: ToastType.success,
        );
      }
    } catch (e) {
      hisnPrint(e.toString());
    } finally {
      if (!isClosed) {
        final currentState = this.state;
        if (currentState is ShareImageLoadedState) {
          emit(currentState.copyWith(showLoadingIndicator: false));
        }
      }
    }
  }

  /// **************************

  @override
  Future<void> close() {
    transformationController.dispose();
    pageController.dispose();
    return super.close();
  }

  Future<int> objectSize(List<XFile> xFiles) async {
    int totalSize = 0;
    for (int i = 0; i < xFiles.length; i++) {
      totalSize += await xFiles[i].length();
    }
    return totalSize;
  }
}
