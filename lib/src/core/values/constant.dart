import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/extensions/extension_platform.dart';
import 'package:package_info_plus/package_info_plus.dart';

String appVersion() {
  return sl<PackageInfo>().version;
}

String appVersionWithBuild() {
  return "${sl<PackageInfo>().version} (${sl<PackageInfo>().buildNumber})";
}

String kAppStorageKey = PlatformExtension.isDesktop ? "hisn_elmoslem_storage" : "GetStorage";

const double kFontChangeBy = .2;
const double kFontDefault = 2.6;
const double kFontMin = 1.5;
const double kFontMax = 4;

//Invert Image Color
const ColorFilter invert = ColorFilter.matrix(<double>[
  -1, 0, 0, 0, //
  255, 0, -1, 0, 0, //
  255, 0, 0, -1, 0, //
  255, 0, 0, 0, 1, 0, //
]);

//Do nothing to Image Color
const ColorFilter normal = ColorFilter.matrix(<double>[
  1, 0, 0, 0, 0, //
  0, 1, 0, 0, 0, //
  0, 0, 1, 0, 0, //
  0, 0, 0, 1, 0, //
]);

//GreyScale Image Color
const ColorFilter greyScale = ColorFilter.matrix(<double>[
  0.33, 0.59, 0.11, 0, 0, //
  0.33, 0.59, 0.11, 0, 0, //
  0.33, 0.59, 0.11, 0, 0, //
  0, 0, 0, 1, 0, //
]);

const Iterable<int> kArabicDiacriticsChar = [
  1617,
  124,
  1614,
  124,
  1611,
  124,
  1615,
  124,
  1612,
  124,
  1616,
  124,
  1613,
  124,
  1618,
];

final List<Color> kShareImageColorsList = [
  const Color.fromARGB(255, 66, 66, 66),
  const Color.fromARGB(255, 48, 48, 48),
  const Color.fromARGB(255, 163, 124, 92),
  const Color.fromARGB(255, 25, 26, 33),
  const Color.fromARGB(255, 1, 151, 159),
  Colors.amber,
  const Color.fromARGB(255, 255, 248, 238),
  const Color.fromARGB(255, 244, 246, 248),
];

final List<double> kShareImageQualityList = [1.0, 1.5, 2.0, 2.5, 3];

const String kEstaaza = "أَعُوذُ بِاَللَّهِ مِنْ الشَّيْطَانِ الرَّجِيمِ";
const String kArBasmallah = "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ";
const String kOrgEmail = "mpro@smart.sd";

/// Official Telegram bot for contacting the team / reporting issues.
const String kTelegramBotUsername = "@smart249_bot";
const String kTelegramBotUrl = "https://t.me/smart249_bot";
const String kOrgGithub = "https://github.com/thesmarter/muslim-pro";
const String kOrgWebsite = "https://muslimpro.smart.sd/";

/// Privacy policy document, published in the public repository.
const String kPrivacyPolicyUrl = "https://github.com/thesmarter/muslim-pro/blob/main/PRIVACY.md";

/// Remote catalog of the default (authentic) duas, hosted on the project's
/// public GitHub repository. The bundled copy in [kDuasBundledAsset] is the
/// offline fallback; the remote file wins whenever its `version` is newer.
const String kDuasRemoteUrl =
    "https://raw.githubusercontent.com/thesmarter/muslim-pro/main/duas/default_duas.json";

/// Bundled seed of the default duas shipped with the app (works offline on
/// first launch, before any remote sync happens).
const String kDuasBundledAsset = "assets/duas/default_duas.json";

const String kDateTimeHumanFormat = "EEEE,  d MMMM y  h:mm a";
