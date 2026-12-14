import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';

enum TallyIterationMode { shuffle, circular, none }

extension TallyIterationModeExtension on TallyIterationMode {
  String localeName(BuildContext context) {
    switch (this) {
      case TallyIterationMode.shuffle:
        return S.of(context).shuffle;
      case TallyIterationMode.circular:
        return S.of(context).circular;
      case TallyIterationMode.none:
        return S.of(context).none;
    }
  }
}
