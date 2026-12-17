import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of S
/// returned by `S.of(context)`.
///
/// Applications need to include `S.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'lang/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: S.localizationsDelegates,
///   supportedLocales: S.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the S.supportedLocales
/// property.
abstract class S {
  S(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static S of(BuildContext context) {
    return Localizations.of<S>(context, S)!;
  }

  static const LocalizationsDelegate<S> delegate = _SDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
    Locale('hi'),
    Locale('tr'),
    Locale('ur'),
  ];

  /// No description provided for @abdul_basit.
  ///
  /// In en, this message translates to:
  /// **'Abdul Basit Abdul Samad'**
  String get abdul_basit;

  /// No description provided for @aboutSurah.
  ///
  /// In en, this message translates to:
  /// **'About Surah'**
  String get aboutSurah;

  /// No description provided for @aboutUs.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get aboutUs;

  /// No description provided for @aboutAppDescription.
  ///
  /// In en, this message translates to:
  /// **'Elmoslem Pro is a free Islamic companion app: read the Holy Quran in the Madinah Mushaf with tafsir, translation and word-by-word meanings, follow daily azkar and authentic duas, track prayer times with adhan, use the tasbeeh counter, and check your recitation with AI Tasmee — all with strong offline support and no ads.'**
  String get aboutAppDescription;

  /// No description provided for @sourcesAndCredits.
  ///
  /// In en, this message translates to:
  /// **'Sources & Credits'**
  String get sourcesAndCredits;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicyDesc.
  ///
  /// In en, this message translates to:
  /// **'How the app handles your data'**
  String get privacyPolicyDesc;

  /// No description provided for @quickLinks.
  ///
  /// In en, this message translates to:
  /// **'Quick Links'**
  String get quickLinks;

  /// No description provided for @telegramBot.
  ///
  /// In en, this message translates to:
  /// **'Telegram Bot'**
  String get telegramBot;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @activateCounterInstructions.
  ///
  /// In en, this message translates to:
  /// **'To activate counter go to counters then click to counter icon beside the counter you want'**
  String get activateCounterInstructions;

  /// No description provided for @activeTally.
  ///
  /// In en, this message translates to:
  /// **'Active tally'**
  String get activeTally;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addNameToCounter.
  ///
  /// In en, this message translates to:
  /// **'Add a name to your counter'**
  String get addNameToCounter;

  /// No description provided for @addNewCounter.
  ///
  /// In en, this message translates to:
  /// **'Add new counter'**
  String get addNewCounter;

  /// No description provided for @addReminder.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get addReminder;

  /// No description provided for @adhanAudioSettings.
  ///
  /// In en, this message translates to:
  /// **'Adhan Audio Settings'**
  String get adhanAudioSettings;

  /// No description provided for @adhanCountdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Adhan {prayerName}'**
  String adhanCountdownTitle(Object prayerName);

  /// No description provided for @adjustmentMinutes.
  ///
  /// In en, this message translates to:
  /// **'Adjustment Minutes'**
  String get adjustmentMinutes;

  /// No description provided for @alarmEditor.
  ///
  /// In en, this message translates to:
  /// **'Alarm Editor'**
  String get alarmEditor;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow app to send notifications?'**
  String get allowNotifications;

  /// No description provided for @allowZikrRestoreSession.
  ///
  /// In en, this message translates to:
  /// **'Allow Zikr session restoration'**
  String get allowZikrRestoreSession;

  /// No description provided for @allowZikrRestoreSessionDesc.
  ///
  /// In en, this message translates to:
  /// **'Popup menu to resume uncompleted Zikr session '**
  String get allowZikrRestoreSessionDesc;

  /// No description provided for @allWords.
  ///
  /// In en, this message translates to:
  /// **'All words'**
  String get allWords;

  /// No description provided for @anyWords.
  ///
  /// In en, this message translates to:
  /// **'Any words'**
  String get anyWords;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguage;

  /// No description provided for @chooseLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Language'**
  String get chooseLanguageTitle;

  /// No description provided for @chooseLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select your preferred language for the app'**
  String get chooseLanguageSubtitle;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @searchLanguages.
  ///
  /// In en, this message translates to:
  /// **'Search languages'**
  String get searchLanguages;

  /// No description provided for @changeLanguageLater.
  ///
  /// In en, this message translates to:
  /// **'You can change this anytime in Settings'**
  String get changeLanguageLater;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Elmoslem Pro'**
  String get appTitle;

  /// No description provided for @areYouSure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get areYouSure;

  /// No description provided for @asr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get asr;

  /// No description provided for @audioPlayerDelay.
  ///
  /// In en, this message translates to:
  /// **'Delay Between Azkar'**
  String get audioPlayerDelay;

  /// No description provided for @audioPlayerDelayByPrevious.
  ///
  /// In en, this message translates to:
  /// **'Same as Previous Zikr'**
  String get audioPlayerDelayByPrevious;

  /// No description provided for @audioPlayerDelayFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed Time'**
  String get audioPlayerDelayFixed;

  /// No description provided for @audioPlayerDelayNone.
  ///
  /// In en, this message translates to:
  /// **'No Delay'**
  String get audioPlayerDelayNone;

  /// No description provided for @audioPlayerDelaySeconds.
  ///
  /// In en, this message translates to:
  /// **'Seconds'**
  String get audioPlayerDelaySeconds;

  /// No description provided for @audioPlayerSettings.
  ///
  /// In en, this message translates to:
  /// **'Audio Settings'**
  String get audioPlayerSettings;

  /// No description provided for @audioPlayerSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback Speed'**
  String get audioPlayerSpeed;

  /// No description provided for @audioPlayerVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get audioPlayerVolume;

  /// No description provided for @autoScrollFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get autoScrollFast;

  /// No description provided for @autoScrollManual.
  ///
  /// In en, this message translates to:
  /// **'Manual only'**
  String get autoScrollManual;

  /// No description provided for @autoScrollNextHizb.
  ///
  /// In en, this message translates to:
  /// **'Next hizb'**
  String get autoScrollNextHizb;

  /// No description provided for @autoScrollNextJuz.
  ///
  /// In en, this message translates to:
  /// **'Next juz'**
  String get autoScrollNextJuz;

  /// No description provided for @autoScrollNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get autoScrollNotes;

  /// No description provided for @autoScrollNotesText.
  ///
  /// In en, this message translates to:
  /// **'Adjust auto-scroll speed and stop condition'**
  String get autoScrollNotesText;

  /// No description provided for @autoScrollPageCount.
  ///
  /// In en, this message translates to:
  /// **'Page count:'**
  String get autoScrollPageCount;

  /// No description provided for @autoScrollPageCountCond.
  ///
  /// In en, this message translates to:
  /// **'After a set number of pages'**
  String get autoScrollPageCountCond;

  /// No description provided for @autoScrollSlow.
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get autoScrollSlow;

  /// No description provided for @autoScrollSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed:'**
  String get autoScrollSpeed;

  /// No description provided for @autoScrollStopAt.
  ///
  /// In en, this message translates to:
  /// **'Stop at:'**
  String get autoScrollStopAt;

  /// No description provided for @autoScrollTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-scroll'**
  String get autoScrollTitle;

  /// No description provided for @ayaCount.
  ///
  /// In en, this message translates to:
  /// **'Ayahs count'**
  String get ayaCount;

  /// No description provided for @ayahCopied.
  ///
  /// In en, this message translates to:
  /// **'Ayah copied'**
  String get ayahCopied;

  /// No description provided for @ayahDownloadManagerTitle.
  ///
  /// In en, this message translates to:
  /// **'Surah ayah download manager'**
  String get ayahDownloadManagerTitle;

  /// No description provided for @ayahPlural.
  ///
  /// In en, this message translates to:
  /// **'ayat'**
  String get ayahPlural;

  /// No description provided for @ayahSingular.
  ///
  /// In en, this message translates to:
  /// **'ayah'**
  String get ayahSingular;

  /// No description provided for @azkarFilters.
  ///
  /// In en, this message translates to:
  /// **'Azkar Filters'**
  String get azkarFilters;

  /// No description provided for @backgroundColor.
  ///
  /// In en, this message translates to:
  /// **'Background color'**
  String get backgroundColor;

  /// No description provided for @backupAndRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backupAndRestore;

  /// No description provided for @backupData.
  ///
  /// In en, this message translates to:
  /// **'Backup Data'**
  String get backupData;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup Failed'**
  String get backupFailed;

  /// No description provided for @backupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup Success'**
  String get backupSuccess;

  /// No description provided for @bookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get bookmark;

  /// No description provided for @brightnessDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get brightnessDark;

  /// No description provided for @brightnessLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get brightnessLight;

  /// No description provided for @brightnessSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get brightnessSystem;

  /// No description provided for @calcMethod_dubai.
  ///
  /// In en, this message translates to:
  /// **'Dubai'**
  String get calcMethod_dubai;

  /// No description provided for @calcMethod_egyptian.
  ///
  /// In en, this message translates to:
  /// **'Egyptian General Authority of Survey'**
  String get calcMethod_egyptian;

  /// No description provided for @calcMethod_karachi.
  ///
  /// In en, this message translates to:
  /// **'University of Islamic Sciences, Karachi'**
  String get calcMethod_karachi;

  /// No description provided for @calcMethod_kuwait.
  ///
  /// In en, this message translates to:
  /// **'Kuwait'**
  String get calcMethod_kuwait;

  /// No description provided for @calcMethod_moon_sighting_committee.
  ///
  /// In en, this message translates to:
  /// **'Moon Sighting Committee'**
  String get calcMethod_moon_sighting_committee;

  /// No description provided for @calcMethod_muslim_world_league.
  ///
  /// In en, this message translates to:
  /// **'Muslim World League'**
  String get calcMethod_muslim_world_league;

  /// No description provided for @calcMethod_north_america.
  ///
  /// In en, this message translates to:
  /// **'ISNA'**
  String get calcMethod_north_america;

  /// No description provided for @calcMethod_qatar.
  ///
  /// In en, this message translates to:
  /// **'Qatar'**
  String get calcMethod_qatar;

  /// No description provided for @calcMethod_singapore.
  ///
  /// In en, this message translates to:
  /// **'Singapore'**
  String get calcMethod_singapore;

  /// No description provided for @calcMethod_tehran.
  ///
  /// In en, this message translates to:
  /// **'Institute of Geophysics, University of Tehran'**
  String get calcMethod_tehran;

  /// No description provided for @calcMethod_turkey.
  ///
  /// In en, this message translates to:
  /// **'Turkey'**
  String get calcMethod_turkey;

  /// No description provided for @calcMethod_umm_al_qura.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura University, Makkah'**
  String get calcMethod_umm_al_qura;

  /// No description provided for @calculationMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation Method'**
  String get calculationMethod;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cardIndex.
  ///
  /// In en, this message translates to:
  /// **'Card index'**
  String get cardIndex;

  /// No description provided for @cardMode.
  ///
  /// In en, this message translates to:
  /// **'Card Mode'**
  String get cardMode;

  /// No description provided for @changeReciter.
  ///
  /// In en, this message translates to:
  /// **'Change reciter'**
  String get changeReciter;

  /// No description provided for @channelInAppName.
  ///
  /// In en, this message translates to:
  /// **'In App Notification'**
  String get channelInAppName;

  /// No description provided for @channelInAppNameDesc.
  ///
  /// In en, this message translates to:
  /// **'For internal notifications'**
  String get channelInAppNameDesc;

  /// No description provided for @channelScheduledName.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Notifications'**
  String get channelScheduledName;

  /// No description provided for @channelScheduledNameDesc.
  ///
  /// In en, this message translates to:
  /// **'For scheduled notifications'**
  String get channelScheduledNameDesc;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Elmoslem Pro App | Chat'**
  String get chat;

  /// No description provided for @chooseMuadhin.
  ///
  /// In en, this message translates to:
  /// **'Choose Muadhin'**
  String get chooseMuadhin;

  /// No description provided for @chooseTimeForReminder.
  ///
  /// In en, this message translates to:
  /// **'Please choose time for the reminder'**
  String get chooseTimeForReminder;

  /// No description provided for @circleEvery.
  ///
  /// In en, this message translates to:
  /// **'Complete circle every'**
  String get circleEvery;

  /// No description provided for @circular.
  ///
  /// In en, this message translates to:
  /// **'Circular'**
  String get circular;

  /// No description provided for @clickHere.
  ///
  /// In en, this message translates to:
  /// **'Click here'**
  String get clickHere;

  /// No description provided for @clickToChooseTime.
  ///
  /// In en, this message translates to:
  /// **'Click to set the time'**
  String get clickToChooseTime;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @commentary.
  ///
  /// In en, this message translates to:
  /// **'Commentary'**
  String get commentary;

  /// No description provided for @commentaryBenefit.
  ///
  /// In en, this message translates to:
  /// **'Fadl'**
  String get commentaryBenefit;

  /// No description provided for @commentaryHadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get commentaryHadith;

  /// No description provided for @commentarySharh.
  ///
  /// In en, this message translates to:
  /// **'Commentary'**
  String get commentarySharh;

  /// No description provided for @confirmExitAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit app?'**
  String get confirmExitAppTitle;

  /// No description provided for @confirmExitAppMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to close the app?'**
  String get confirmExitAppMessage;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @contactDev.
  ///
  /// In en, this message translates to:
  /// **'Contact to Dev'**
  String get contactDev;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @count.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get count;

  /// No description provided for @countdownMinutesToAdhanBody.
  ///
  /// In en, this message translates to:
  /// **'{prayerName} adhan in {hours}h {minutes}m'**
  String countdownMinutesToAdhanBody(Object hours, Object minutes, Object prayerName);

  /// No description provided for @countdownMinutesToAdhanBodyFinal.
  ///
  /// In en, this message translates to:
  /// **'{prayerName} adhan in just {minutes} minutes!'**
  String countdownMinutesToAdhanBodyFinal(Object minutes, Object prayerName);

  /// No description provided for @countdownMinutesToIqamahBody.
  ///
  /// In en, this message translates to:
  /// **'{prayerName} iqamah in {hours}h {minutes}m'**
  String countdownMinutesToIqamahBody(Object hours, Object minutes, Object prayerName);

  /// No description provided for @countdownRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get countdownRemaining;

  /// No description provided for @countdownSunriseEndBody.
  ///
  /// In en, this message translates to:
  /// **'Sunrise ends in {hours}h {minutes}m'**
  String countdownSunriseEndBody(Object hours, Object minutes);

  /// No description provided for @countdownTestCity.
  ///
  /// In en, this message translates to:
  /// **'Riyadh'**
  String get countdownTestCity;

  /// No description provided for @countdownTestCountry.
  ///
  /// In en, this message translates to:
  /// **'Saudi Arabia'**
  String get countdownTestCountry;

  /// No description provided for @countdownTestHeader.
  ///
  /// In en, this message translates to:
  /// **'Riyadh - Countdown test'**
  String get countdownTestHeader;

  /// No description provided for @countdownTestPrayerName.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get countdownTestPrayerName;

  /// No description provided for @countdownTestStarted.
  ///
  /// In en, this message translates to:
  /// **'Countdown started for two minutes'**
  String get countdownTestStarted;

  /// No description provided for @countdownTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Countdown'**
  String get countdownTestTitle;

  /// No description provided for @countdownToAdhan.
  ///
  /// In en, this message translates to:
  /// **'Countdown to {prayerName} Adhan'**
  String countdownToAdhan(Object prayerName);

  /// No description provided for @countdownToIqamah.
  ///
  /// In en, this message translates to:
  /// **'Iqamah in - {prayerName}'**
  String countdownToIqamah(Object prayerName);

  /// No description provided for @countdownToSunriseEnd.
  ///
  /// In en, this message translates to:
  /// **'Sunrise ends in'**
  String get countdownToSunriseEnd;

  /// No description provided for @counterCircleMustBeGreaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'Counter circle must be higher than zero'**
  String get counterCircleMustBeGreaterThanZero;

  /// No description provided for @counterCircleSetToZero.
  ///
  /// In en, this message translates to:
  /// **'The counter circle is set to zero when reach this number'**
  String get counterCircleSetToZero;

  /// No description provided for @counterName.
  ///
  /// In en, this message translates to:
  /// **'Counter name'**
  String get counterName;

  /// No description provided for @counters.
  ///
  /// In en, this message translates to:
  /// **'Counters'**
  String get counters;

  /// No description provided for @counterWillBeDeleted.
  ///
  /// In en, this message translates to:
  /// **'This counter will be deleted.'**
  String get counterWillBeDeleted;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current Location'**
  String get currentLocation;

  /// No description provided for @currentSource.
  ///
  /// In en, this message translates to:
  /// **'Current source'**
  String get currentSource;

  /// No description provided for @currentVersion.
  ///
  /// In en, this message translates to:
  /// **'Current version'**
  String get currentVersion;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @dashboardArrangement.
  ///
  /// In en, this message translates to:
  /// **'Dashboard Arrangement'**
  String get dashboardArrangement;

  /// No description provided for @deactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivate;

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get decrease;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @detectByGPS.
  ///
  /// In en, this message translates to:
  /// **'Detect by GPS'**
  String get detectByGPS;

  /// No description provided for @detectByIP.
  ///
  /// In en, this message translates to:
  /// **'Detect by IP'**
  String get detectByIP;

  /// No description provided for @detectLocation.
  ///
  /// In en, this message translates to:
  /// **'Detect Location Automatically'**
  String get detectLocation;

  /// No description provided for @dhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get dhuhr;

  /// No description provided for @digitalCopyOfElmoslemPro.
  ///
  /// In en, this message translates to:
  /// **'A digital copy of Elmoslem Pro was used from the Aloka Network.'**
  String get digitalCopyOfElmoslemPro;

  /// No description provided for @dislikeAboutApp.
  ///
  /// In en, this message translates to:
  /// **'I don\'t like about this app:'**
  String get dislikeAboutApp;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @displayModeReadLess.
  ///
  /// In en, this message translates to:
  /// **'Read less'**
  String get displayModeReadLess;

  /// No description provided for @displayModeReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get displayModeReadMore;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @donnotAskAgain.
  ///
  /// In en, this message translates to:
  /// **'Don\'t ask again'**
  String get donnotAskAgain;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @downloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloaded;

  /// No description provided for @downloadedSurahs.
  ///
  /// In en, this message translates to:
  /// **'Downloaded surahs'**
  String get downloadedSurahs;

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get downloading;

  /// No description provided for @drSaeedBinAliBinWahf.
  ///
  /// In en, this message translates to:
  /// **'Dr. Saeed bin Ali bin Wahf Al-Qahtani'**
  String get drSaeedBinAliBinWahf;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editCounter.
  ///
  /// In en, this message translates to:
  /// **'Edit counter'**
  String get editCounter;

  /// No description provided for @editImageSize.
  ///
  /// In en, this message translates to:
  /// **'Edit image size'**
  String get editImageSize;

  /// No description provided for @editReminder.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder'**
  String get editReminder;

  /// No description provided for @effectManager.
  ///
  /// In en, this message translates to:
  /// **'Effect Control'**
  String get effectManager;

  /// No description provided for @elmoslemPro.
  ///
  /// In en, this message translates to:
  /// **'Elmoslem Pro'**
  String get elmoslemPro;

  /// No description provided for @elmoslemProApp.
  ///
  /// In en, this message translates to:
  /// **'Elmoslem Pro App'**
  String get elmoslemProApp;

  /// No description provided for @elmoslemProAppVersion.
  ///
  /// In en, this message translates to:
  /// **'Elmoslem Pro App Version'**
  String get elmoslemProAppVersion;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Your Athkar, Quran & Prayers'**
  String get splashTagline;

  /// No description provided for @enableAzkarFilters.
  ///
  /// In en, this message translates to:
  /// **'Enable Azkar filters'**
  String get enableAzkarFilters;

  /// No description provided for @enableWakeLock.
  ///
  /// In en, this message translates to:
  /// **'Enable wake lock'**
  String get enableWakeLock;

  /// No description provided for @endSuraAliImran.
  ///
  /// In en, this message translates to:
  /// **'End of Surah Ali \'Imran'**
  String get endSuraAliImran;

  /// No description provided for @enterCityName.
  ///
  /// In en, this message translates to:
  /// **'Enter city name'**
  String get enterCityName;

  /// No description provided for @errorEmailAppOpen.
  ///
  /// In en, this message translates to:
  /// **'Unable to open mail app'**
  String get errorEmailAppOpen;

  /// No description provided for @errorOccurred.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong!'**
  String get errorOccurred;

  /// No description provided for @everyFriday.
  ///
  /// In en, this message translates to:
  /// **'Every Friday'**
  String get everyFriday;

  /// No description provided for @everyMonday.
  ///
  /// In en, this message translates to:
  /// **'Every Monday'**
  String get everyMonday;

  /// No description provided for @everySaturday.
  ///
  /// In en, this message translates to:
  /// **'Every Saturday'**
  String get everySaturday;

  /// No description provided for @everySunday.
  ///
  /// In en, this message translates to:
  /// **'Every Sunday'**
  String get everySunday;

  /// No description provided for @everyThursday.
  ///
  /// In en, this message translates to:
  /// **'Every Thursday'**
  String get everyThursday;

  /// No description provided for @everyTuesday.
  ///
  /// In en, this message translates to:
  /// **'Every Tuesday'**
  String get everyTuesday;

  /// No description provided for @everyWednesday.
  ///
  /// In en, this message translates to:
  /// **'Every Wednesday'**
  String get everyWednesday;

  /// No description provided for @fajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get fajr;

  /// No description provided for @fakeHadith.
  ///
  /// In en, this message translates to:
  /// **'Fake Hadith'**
  String get fakeHadith;

  /// No description provided for @farooq_hadrawi.
  ///
  /// In en, this message translates to:
  /// **'Farooq Hadrawi'**
  String get farooq_hadrawi;

  /// No description provided for @fastingMondayReminder.
  ///
  /// In en, this message translates to:
  /// **'Fasting tomorrow (Monday)'**
  String get fastingMondayReminder;

  /// No description provided for @fastingMondaysThursdaysReminder.
  ///
  /// In en, this message translates to:
  /// **'Fasting Mondays and Thursdays Reminder'**
  String get fastingMondaysThursdaysReminder;

  /// No description provided for @fastingThursdayReminder.
  ///
  /// In en, this message translates to:
  /// **'Fasting tomorrow (Thursday)'**
  String get fastingThursdayReminder;

  /// No description provided for @favoritesContent.
  ///
  /// In en, this message translates to:
  /// **'favorites'**
  String get favoritesContent;

  /// No description provided for @favoritesZikr.
  ///
  /// In en, this message translates to:
  /// **'Favorite Zikr'**
  String get favoritesZikr;

  /// No description provided for @featuresToBeAdded.
  ///
  /// In en, this message translates to:
  /// **'Features I hope to be added:'**
  String get featuresToBeAdded;

  /// No description provided for @fieldIsRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required and cannot be empty'**
  String get fieldIsRequired;

  /// No description provided for @fixedSizeMode.
  ///
  /// In en, this message translates to:
  /// **'Fixed size mode'**
  String get fixedSizeMode;

  /// No description provided for @fontDecreaseSize.
  ///
  /// In en, this message translates to:
  /// **'Decrease font size'**
  String get fontDecreaseSize;

  /// No description provided for @fontIncreaseSize.
  ///
  /// In en, this message translates to:
  /// **'Increase font size'**
  String get fontIncreaseSize;

  /// No description provided for @fontResetSize.
  ///
  /// In en, this message translates to:
  /// **'Reset font size'**
  String get fontResetSize;

  /// No description provided for @fontsDefaultText.
  ///
  /// In en, this message translates to:
  /// **'Default font'**
  String get fontsDefaultText;

  /// No description provided for @fontsDialogNotes.
  ///
  /// In en, this message translates to:
  /// **'To make the Mushaf look like the Madinah Mushaf you can download its fonts'**
  String get fontsDialogNotes;

  /// No description provided for @fontsDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Fonts'**
  String get fontsDialogTitle;

  /// No description provided for @fontsDownloadedText.
  ///
  /// In en, this message translates to:
  /// **'Downloaded fonts'**
  String get fontsDownloadedText;

  /// No description provided for @fontsDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get fontsDownloading;

  /// No description provided for @fontSettings.
  ///
  /// In en, this message translates to:
  /// **'Font Settings'**
  String get fontSettings;

  /// No description provided for @fontsWithoutTajweed.
  ///
  /// In en, this message translates to:
  /// **'Without tajweed'**
  String get fontsWithoutTajweed;

  /// No description provided for @fontsWithTajweed.
  ///
  /// In en, this message translates to:
  /// **'With tajweed'**
  String get fontsWithTajweed;

  /// No description provided for @fontType.
  ///
  /// In en, this message translates to:
  /// **'Font Type'**
  String get fontType;

  /// No description provided for @footnotes.
  ///
  /// In en, this message translates to:
  /// **'Footnotes'**
  String get footnotes;

  /// No description provided for @freeAdFreeAndOpenSourceApp.
  ///
  /// In en, this message translates to:
  /// **'Free, ad-free and open source app'**
  String get freeAdFreeAndOpenSourceApp;

  /// No description provided for @freqAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get freqAnnual;

  /// No description provided for @freqDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get freqDaily;

  /// No description provided for @freqMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get freqMonthly;

  /// No description provided for @freqWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get freqWeekly;

  /// No description provided for @fullAdhanTestSuccess.
  ///
  /// In en, this message translates to:
  /// **'All adhan sounds have been tested successfully and system validity confirmed.'**
  String get fullAdhanTestSuccess;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @getValue.
  ///
  /// In en, this message translates to:
  /// **'{key, select, fajr{Fajr} sunrise{Sunrise} sunrise_end{Sunrise End} dhuhr{Dhuhr} asr{Asr} maghrib{Maghrib} isha{Isha} siddiq_hamdoun{Siddiq Hamdoun} abdul_basit{Abdul Basit} farooq_hadrawi{Farooq Hadrawi} noreen_mohammed{Noreen Mohammed} wadie_alyamani{Wadie Al-Yamani} yasser_alhouri{Yasser Al-Houri}ali_mulla{Ali Ibn Ahmad Mulla (Makkah Haram)}makkah_haram{Adhan of Makkah Haram}madinah_haram{Adhan of Madinah Haram}al_aqsa{Adhan of Al-Aqsa Mosque} other{{key}}}'**
  String getValue(String key);

  /// No description provided for @github.
  ///
  /// In en, this message translates to:
  /// **'Github source code'**
  String get github;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening 🌙'**
  String get goodEvening;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning ☀️'**
  String get goodMorning;

  /// No description provided for @goTo.
  ///
  /// In en, this message translates to:
  /// **'Go to'**
  String get goTo;

  /// No description provided for @greenBookmark.
  ///
  /// In en, this message translates to:
  /// **'Green Bookmark'**
  String get greenBookmark;

  /// No description provided for @haveBeenRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get haveBeenRead;

  /// No description provided for @haveNotOpenedAppLongTime.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t opened the app for a long time.'**
  String get haveNotOpenedAppLongTime;

  /// No description provided for @haveNotReadAnythingYet.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t read anything yet'**
  String get haveNotReadAnythingYet;

  /// No description provided for @hizb.
  ///
  /// In en, this message translates to:
  /// **'Hizb'**
  String get hizb;

  /// No description provided for @hokmAthar.
  ///
  /// In en, this message translates to:
  /// **'Athar'**
  String get hokmAthar;

  /// No description provided for @hokmDaeif.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get hokmDaeif;

  /// No description provided for @hokmHasan.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get hokmHasan;

  /// No description provided for @hokmMawdue.
  ///
  /// In en, this message translates to:
  /// **'Fabricated'**
  String get hokmMawdue;

  /// No description provided for @hokmSahih.
  ///
  /// In en, this message translates to:
  /// **'Authentic'**
  String get hokmSahih;

  /// No description provided for @ignoreNotificationPermission.
  ///
  /// In en, this message translates to:
  /// **'Ignore Notification Permission'**
  String get ignoreNotificationPermission;

  /// No description provided for @ignoreNotificationPermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'Don\'t ask for notification permissions on app launch'**
  String get ignoreNotificationPermissionDesc;

  /// No description provided for @imageQuality.
  ///
  /// In en, this message translates to:
  /// **'Image quality'**
  String get imageQuality;

  /// No description provided for @imageSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Image saved successfully'**
  String get imageSavedSuccessfully;

  /// No description provided for @imageWidth.
  ///
  /// In en, this message translates to:
  /// **'Image width'**
  String get imageWidth;

  /// No description provided for @imsak.
  ///
  /// In en, this message translates to:
  /// **'Imsak'**
  String get imsak;

  /// No description provided for @index.
  ///
  /// In en, this message translates to:
  /// **'Index'**
  String get index;

  /// No description provided for @iqamahCountdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Iqamah {prayerName}'**
  String iqamahCountdownTitle(Object prayerName);

  /// No description provided for @isha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get isha;

  /// No description provided for @juz.
  ///
  /// In en, this message translates to:
  /// **'Juz'**
  String get juz;

  /// No description provided for @juzz.
  ///
  /// In en, this message translates to:
  /// **'Juzz'**
  String get juzz;

  /// No description provided for @lastListen.
  ///
  /// In en, this message translates to:
  /// **'Last listened'**
  String get lastListen;

  /// No description provided for @lastThird.
  ///
  /// In en, this message translates to:
  /// **'Last Third'**
  String get lastThird;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @likeAboutApp.
  ///
  /// In en, this message translates to:
  /// **'I like about this app:'**
  String get likeAboutApp;

  /// No description provided for @listenToSurahs.
  ///
  /// In en, this message translates to:
  /// **'Full surah recitation'**
  String get listenToSurahs;

  /// No description provided for @loadingQuran.
  ///
  /// In en, this message translates to:
  /// **'Loading the Mushaf…'**
  String get loadingQuran;

  /// No description provided for @locationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Location not found'**
  String get locationNotFound;

  /// No description provided for @locationPermissionExplanation.
  ///
  /// In en, this message translates to:
  /// **'We need access to your location to accurately determine prayer times for your current city. This is optional, you can always enter your location manually via search.'**
  String get locationPermissionExplanation;

  /// No description provided for @locationRequired.
  ///
  /// In en, this message translates to:
  /// **'Location Required'**
  String get locationRequired;

  /// No description provided for @maghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get maghrib;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @midnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get midnight;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get minutes;

  /// No description provided for @misspelled.
  ///
  /// In en, this message translates to:
  /// **'Misspelled'**
  String get misspelled;

  /// No description provided for @moreApps.
  ///
  /// In en, this message translates to:
  /// **'More apps'**
  String get moreApps;

  /// No description provided for @newText.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newText;

  /// No description provided for @newUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'New update available'**
  String get newUpdateAvailable;

  /// No description provided for @newVersion.
  ///
  /// In en, this message translates to:
  /// **'New Version: {version}'**
  String newVersion(Object version);

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @nextPrayer.
  ///
  /// In en, this message translates to:
  /// **'Next Prayer'**
  String get nextPrayer;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @noActiveCounter.
  ///
  /// In en, this message translates to:
  /// **'No active counter'**
  String get noActiveCounter;

  /// No description provided for @noAlarmSetForAnyZikr.
  ///
  /// In en, this message translates to:
  /// **'No alarm has been set for any zikr If you want to set an alarm, click on the alarm sign next to the zikr title'**
  String get noAlarmSetForAnyZikr;

  /// No description provided for @noBookmarksYet.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks yet'**
  String get noBookmarksYet;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternetConnection;

  /// No description provided for @noMoreResults.
  ///
  /// In en, this message translates to:
  /// **'No more results'**
  String get noMoreResults;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @noreen_mohammed.
  ///
  /// In en, this message translates to:
  /// **'Noreen Mohammed'**
  String get noreen_mohammed;

  /// No description provided for @noRemindersFound.
  ///
  /// In en, this message translates to:
  /// **'No reminders found'**
  String get noRemindersFound;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @nothingFoundInFavorites.
  ///
  /// In en, this message translates to:
  /// **'Nothing found in favorites'**
  String get nothingFoundInFavorites;

  /// No description provided for @notificationPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Elmoslem Pro need notification permission to send zikr reminders.'**
  String get notificationPermissionRequired;

  /// No description provided for @noTitleMarkedAsFavorite.
  ///
  /// In en, this message translates to:
  /// **'No title from the index is marked as a favorite. Click on the Favorites icon at any index title'**
  String get noTitleMarkedAsFavorite;

  /// No description provided for @noTitleWithName.
  ///
  /// In en, this message translates to:
  /// **'No title with this name'**
  String get noTitleWithName;

  /// No description provided for @noZikrSelectedAsFavorite.
  ///
  /// In en, this message translates to:
  /// **'No zikr has been selected as a favorite Click on the heart icon on any internal zikr'**
  String get noZikrSelectedAsFavorite;

  /// No description provided for @officialWebsite.
  ///
  /// In en, this message translates to:
  /// **'Official Website'**
  String get officialWebsite;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @onboardingUpdateDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete Madinah Mushaf in Uthmani script with tajweed colours, multiple display modes and hands-free auto-scroll.\nMultiple tafsir and translations beside every ayah, downloadable for offline reading.\nFull ayah-by-ayah and surah recitation by famous reciters, with offline downloads and resume.\nTap any word for the ten recitations, morphology, grammar and word meanings.\nFixed the oversized Basmala at surah starts in the middle of pages.\nNew: build your memorisation with AI Tasmee — word-by-word tracking with tajweed and pronunciation correction.\nInstant surah and ayah search, plus Mushaf downloads management in Settings.'**
  String get onboardingUpdateDesc;

  /// No description provided for @onboardingUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'App Update'**
  String get onboardingUpdateTitle;

  /// No description provided for @ourProducts.
  ///
  /// In en, this message translates to:
  /// **'Our Products'**
  String get ourProducts;

  /// No description provided for @pageMode.
  ///
  /// In en, this message translates to:
  /// **'Page Mode'**
  String get pageMode;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get permissionDenied;

  /// No description provided for @permissionGranted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get permissionGranted;

  /// No description provided for @permissionsRequired.
  ///
  /// In en, this message translates to:
  /// **'Permissions Required'**
  String get permissionsRequired;

  /// No description provided for @phoneVibrationAtEveryPraise.
  ///
  /// In en, this message translates to:
  /// **'Phone vibration at every praise'**
  String get phoneVibrationAtEveryPraise;

  /// No description provided for @phoneVibrationAtSingleZikrEnd.
  ///
  /// In en, this message translates to:
  /// **'Phone vibration at single zikr end'**
  String get phoneVibrationAtSingleZikrEnd;

  /// No description provided for @phoneVibrationWhenAllZikrEnd.
  ///
  /// In en, this message translates to:
  /// **'Phone vibration when all zikr end'**
  String get phoneVibrationWhenAllZikrEnd;

  /// No description provided for @playAdhanSound.
  ///
  /// In en, this message translates to:
  /// **'Play Adhan Sound'**
  String get playAdhanSound;

  /// No description provided for @playAdhanSoundDesc.
  ///
  /// In en, this message translates to:
  /// **'Play full adhan sound when prayer time begins'**
  String get playAdhanSoundDesc;

  /// No description provided for @playAyahWords.
  ///
  /// In en, this message translates to:
  /// **'Play ayah words'**
  String get playAyahWords;

  /// No description provided for @playingAdhanFor.
  ///
  /// In en, this message translates to:
  /// **'Playing adhan for'**
  String get playingAdhanFor;

  /// No description provided for @playWord.
  ///
  /// In en, this message translates to:
  /// **'Play word'**
  String get playWord;

  /// No description provided for @prayerAdjustments.
  ///
  /// In en, this message translates to:
  /// **'Prayer Adjustments'**
  String get prayerAdjustments;

  /// No description provided for @prayerNotifications.
  ///
  /// In en, this message translates to:
  /// **'Prayer Notifications'**
  String get prayerNotifications;

  /// No description provided for @prayerTimeReminder.
  ///
  /// In en, this message translates to:
  /// **'It\'s time for {prayerName}'**
  String prayerTimeReminder(Object prayerName);

  /// No description provided for @prayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer Times'**
  String get prayerTimes;

  /// No description provided for @prayForUsAndParents.
  ///
  /// In en, this message translates to:
  /// **'Pray for us and our parents.'**
  String get prayForUsAndParents;

  /// No description provided for @preciseTiming.
  ///
  /// In en, this message translates to:
  /// **'Precise Timing'**
  String get preciseTiming;

  /// No description provided for @preciseTimingDesc.
  ///
  /// In en, this message translates to:
  /// **'To ensure reminders arrive exactly on time (Android 13+).'**
  String get preciseTimingDesc;

  /// No description provided for @prefPraiseWithVolumeKeys.
  ///
  /// In en, this message translates to:
  /// **'Praise with volume keys'**
  String get prefPraiseWithVolumeKeys;

  /// No description provided for @prefPraiseWithVolumeKeysDesc.
  ///
  /// In en, this message translates to:
  /// **'Praise with volume keys in page mode and tally'**
  String get prefPraiseWithVolumeKeysDesc;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @progressDeletedCannotUndo.
  ///
  /// In en, this message translates to:
  /// **'Your progress will be deleted and you can\'t undo that'**
  String get progressDeletedCannotUndo;

  /// No description provided for @prophetSaidLiesIntentional.
  ///
  /// In en, this message translates to:
  /// **'The Prophet (may Allah’s peace and blessings be upon him) said: \"Whoever tells lies about me intentionally should take his seat in Hellfire.\"'**
  String get prophetSaidLiesIntentional;

  /// No description provided for @quranAllowLandscape.
  ///
  /// In en, this message translates to:
  /// **'Rotate screen in the Mushaf'**
  String get quranAllowLandscape;

  /// No description provided for @quranAllowLandscapeDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow landscape only while reading the Quran'**
  String get quranAllowLandscapeDesc;

  /// No description provided for @quranDownloadsDesc.
  ///
  /// In en, this message translates to:
  /// **'Tafsir, translations, word data, tajweed and the Tasmee model'**
  String get quranDownloadsDesc;

  /// No description provided for @quranDownloadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Mushaf Downloads'**
  String get quranDownloadsTitle;

  /// No description provided for @quranInitError.
  ///
  /// In en, this message translates to:
  /// **'Could not initialise the Mushaf data'**
  String get quranInitError;

  /// No description provided for @quranPagesFromAndroidQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran pages are from android quran'**
  String get quranPagesFromAndroidQuran;

  /// No description provided for @quranSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching results'**
  String get quranSearchEmpty;

  /// No description provided for @quranSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by page, ayah text or surah name…'**
  String get quranSearchHint;

  /// No description provided for @quranSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search in the Quran'**
  String get quranSearchTitle;

  /// No description provided for @quranSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quran Settings'**
  String get quranSettingsTitle;

  /// No description provided for @quranSourcesAttribution.
  ///
  /// In en, this message translates to:
  /// **'Mushaf text sources: KFGQPC and the Quranic Universal Library (QUL). Tasmee model: Quran-Lab (NPL-1.2 licence).'**
  String get quranSourcesAttribution;

  /// No description provided for @quranTasmee.
  ///
  /// In en, this message translates to:
  /// **'AI Recitation Checking (Tasmee)'**
  String get quranTasmee;

  /// No description provided for @quranTasmeeDesc.
  ///
  /// In en, this message translates to:
  /// **'Show the Tasmee button in the Quran top bar'**
  String get quranTasmeeDesc;

  /// No description provided for @rateTheApp.
  ///
  /// In en, this message translates to:
  /// **'Elmoslem Pro App | Rate the app'**
  String get rateTheApp;

  /// No description provided for @readAllContent.
  ///
  /// In en, this message translates to:
  /// **'You have read all content'**
  String get readAllContent;

  /// No description provided for @readers.
  ///
  /// In en, this message translates to:
  /// **'Readers'**
  String get readers;

  /// No description provided for @redBookmark.
  ///
  /// In en, this message translates to:
  /// **'Red Bookmark'**
  String get redBookmark;

  /// No description provided for @redownload.
  ///
  /// In en, this message translates to:
  /// **'Re-download'**
  String get redownload;

  /// No description provided for @reminderRemoved.
  ///
  /// In en, this message translates to:
  /// **'Reminder Removed'**
  String get reminderRemoved;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @remindersManager.
  ///
  /// In en, this message translates to:
  /// **'Reminders Control'**
  String get remindersManager;

  /// No description provided for @repeatAdhan.
  ///
  /// In en, this message translates to:
  /// **'Repeat Adhan'**
  String get repeatAdhan;

  /// No description provided for @repeatAdhanDesc.
  ///
  /// In en, this message translates to:
  /// **'Repeat the Adhan sound until manually stopped'**
  String get repeatAdhanDesc;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @reportBugsRequestFeatures.
  ///
  /// In en, this message translates to:
  /// **'Report bugs and request new features'**
  String get reportBugsRequestFeatures;

  /// No description provided for @requiresAppRestart.
  ///
  /// In en, this message translates to:
  /// **'Requires app restart'**
  String get requiresAppRestart;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @resetAllCounters.
  ///
  /// In en, this message translates to:
  /// **'Reset all counters?'**
  String get resetAllCounters;

  /// No description provided for @resetZikr.
  ///
  /// In en, this message translates to:
  /// **'Reset Zikr'**
  String get resetZikr;

  /// No description provided for @restartShowcaseTour.
  ///
  /// In en, this message translates to:
  /// **'Restart Showcase Tour'**
  String get restartShowcaseTour;

  /// No description provided for @restoreData.
  ///
  /// In en, this message translates to:
  /// **'Restore Data'**
  String get restoreData;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore Failed'**
  String get restoreFailed;

  /// No description provided for @restoreSuccessRestart.
  ///
  /// In en, this message translates to:
  /// **'Restore Success. Please restart app.'**
  String get restoreSuccessRestart;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @reviewIndexOfBook.
  ///
  /// In en, this message translates to:
  /// **'Please review the index of the book'**
  String get reviewIndexOfBook;

  /// No description provided for @sajda.
  ///
  /// In en, this message translates to:
  /// **'Sajda'**
  String get sajda;

  /// No description provided for @saveToGallery.
  ///
  /// In en, this message translates to:
  /// **'Save to Gallery'**
  String get saveToGallery;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchCityHint.
  ///
  /// In en, this message translates to:
  /// **'Search for city name...'**
  String get searchCityHint;

  /// No description provided for @searchFilters.
  ///
  /// In en, this message translates to:
  /// **'Search Filters'**
  String get searchFilters;

  /// No description provided for @searchLocation.
  ///
  /// In en, this message translates to:
  /// **'Search Location'**
  String get searchLocation;

  /// No description provided for @searchResults.
  ///
  /// In en, this message translates to:
  /// **'Search Results'**
  String get searchResults;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @selectAzkarHokmFilters.
  ///
  /// In en, this message translates to:
  /// **'Select hokm of Azakr'**
  String get selectAzkarHokmFilters;

  /// No description provided for @selectAzkarSource.
  ///
  /// In en, this message translates to:
  /// **'Select source of Azkar'**
  String get selectAzkarSource;

  /// No description provided for @selectCity.
  ///
  /// In en, this message translates to:
  /// **'Select City'**
  String get selectCity;

  /// No description provided for @selectColor.
  ///
  /// In en, this message translates to:
  /// **'Select color'**
  String get selectColor;

  /// No description provided for @selectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select Country'**
  String get selectCountry;

  /// No description provided for @selectLocation.
  ///
  /// In en, this message translates to:
  /// **'Select Location'**
  String get selectLocation;

  /// No description provided for @selectSource.
  ///
  /// In en, this message translates to:
  /// **'Select as current source'**
  String get selectSource;

  /// No description provided for @sendEmail.
  ///
  /// In en, this message translates to:
  /// **'Send Email'**
  String get sendEmail;

  /// No description provided for @setMessageForYou.
  ///
  /// In en, this message translates to:
  /// **'Set message for yourself'**
  String get setMessageForYou;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareAsImage.
  ///
  /// In en, this message translates to:
  /// **'Share as image'**
  String get shareAsImage;

  /// No description provided for @shareImageCount.
  ///
  /// In en, this message translates to:
  /// **'Dhikr count: {count}'**
  String shareImageCount(Object count);

  /// No description provided for @shareImageFadl.
  ///
  /// In en, this message translates to:
  /// **'Fadl: {value}'**
  String shareImageFadl(Object value);

  /// No description provided for @shareImageSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String shareImageSource(Object source);

  /// No description provided for @shareZikr.
  ///
  /// In en, this message translates to:
  /// **'Share Zikr'**
  String get shareZikr;

  /// No description provided for @shouldBe.
  ///
  /// In en, this message translates to:
  /// **'It should be:'**
  String get shouldBe;

  /// No description provided for @showAudioBar.
  ///
  /// In en, this message translates to:
  /// **'Show Audio Bar'**
  String get showAudioBar;

  /// No description provided for @showAudioBarDesc.
  ///
  /// In en, this message translates to:
  /// **'Show/hide audio control bar in Zikr viewer page'**
  String get showAudioBarDesc;

  /// No description provided for @showcaseTourAzkar.
  ///
  /// In en, this message translates to:
  /// **'Azkar (Remembrances)'**
  String get showcaseTourAzkar;

  /// No description provided for @showcaseTourAzkarDesc.
  ///
  /// In en, this message translates to:
  /// **'Browse all daily remembrances from Hisn Al-Muslim with reading, audio, and tasbeeh capabilities'**
  String get showcaseTourAzkarDesc;

  /// No description provided for @showcaseTourDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get showcaseTourDone;

  /// No description provided for @showcaseTourDrawerFakeHadithDesc.
  ///
  /// In en, this message translates to:
  /// **'Learn about weak and fabricated hadiths circulating among people. This section helps you distinguish authentic hadiths from weak ones to protect your faith'**
  String get showcaseTourDrawerFakeHadithDesc;

  /// No description provided for @showcaseTourDrawerFakeHadithTitle.
  ///
  /// In en, this message translates to:
  /// **'Weak & Fabricated Hadiths'**
  String get showcaseTourDrawerFakeHadithTitle;

  /// No description provided for @showcaseTourDrawerMoreDesc.
  ///
  /// In en, this message translates to:
  /// **'Contact the developer, discover other apps, and learn more about Elmoslem Pro and the development team'**
  String get showcaseTourDrawerMoreDesc;

  /// No description provided for @showcaseTourDrawerMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get showcaseTourDrawerMoreTitle;

  /// No description provided for @showcaseTourDrawerQuranDesc.
  ///
  /// In en, this message translates to:
  /// **'From here you reach every Quran section: reading the Mushaf, searching surahs and ayat, and full surah recitation. Inside the Mushaf you will find tafsir and translation, word info, and smart Tasmee checking'**
  String get showcaseTourDrawerQuranDesc;

  /// No description provided for @showcaseTourDrawerQuranTitle.
  ///
  /// In en, this message translates to:
  /// **'Holy Quran'**
  String get showcaseTourDrawerQuranTitle;

  /// No description provided for @showcaseTourDrawerSettingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Full app settings: customize azkar (sources, rulings), adjust fonts, themes and colors, manage alarms and reminders, backup and restore data, and multi-language support, plus Quran settings and tafsir/Tasmee downloads'**
  String get showcaseTourDrawerSettingsDesc;

  /// No description provided for @showcaseTourDrawerSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get showcaseTourDrawerSettingsTitle;

  /// No description provided for @showcaseTourDrawerTallyDesc.
  ///
  /// In en, this message translates to:
  /// **'Open the digital tasbeeh from the side menu to glorify Allah easily with daily and weekly dhikr tracking'**
  String get showcaseTourDrawerTallyDesc;

  /// No description provided for @showcaseTourDrawerTallyTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasbeeh Counter'**
  String get showcaseTourDrawerTallyTitle;

  /// No description provided for @showcaseTourDuas.
  ///
  /// In en, this message translates to:
  /// **'Duas (Supplications)'**
  String get showcaseTourDuas;

  /// No description provided for @showcaseTourDuasDesc.
  ///
  /// In en, this message translates to:
  /// **'Discover authentic supplications in one place: search by keyword, filter by category or source, and add your own duas. Pull down to refresh the authentic duas and keep them up to date'**
  String get showcaseTourDuasDesc;

  /// No description provided for @showcaseTourDuasAddBtn.
  ///
  /// In en, this message translates to:
  /// **'Add Dua button'**
  String get showcaseTourDuasAddBtn;

  /// No description provided for @showcaseTourDuasAddBtnDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap here to add your own dua: write its title and text, choose a category, and it will be saved under \"My Duas\"'**
  String get showcaseTourDuasAddBtnDesc;

  /// No description provided for @showcaseTourDuasAddScreen.
  ///
  /// In en, this message translates to:
  /// **'Add Dua screen'**
  String get showcaseTourDuasAddScreen;

  /// No description provided for @showcaseTourDuasAddScreenDesc.
  ///
  /// In en, this message translates to:
  /// **'This is where your dua takes shape: give it a title, pick a category, write the dua text, then tap \"Add\" to save it. You can find it anytime under the \"My Duas\" filter'**
  String get showcaseTourDuasAddScreenDesc;

  /// No description provided for @showcaseTourFavoritesTitles.
  ///
  /// In en, this message translates to:
  /// **'Favorites - Azkar Titles'**
  String get showcaseTourFavoritesTitles;

  /// No description provided for @showcaseTourFavoritesTitlesDesc.
  ///
  /// In en, this message translates to:
  /// **'Save your favorite azkar titles for quick access. You can add any zikr to favorites using the star icon next to each title in the azkar list'**
  String get showcaseTourFavoritesTitlesDesc;

  /// No description provided for @showcaseTourFavoritesZikr.
  ///
  /// In en, this message translates to:
  /// **'Favorites - Zikr Content'**
  String get showcaseTourFavoritesZikr;

  /// No description provided for @showcaseTourFavoritesZikrDesc.
  ///
  /// In en, this message translates to:
  /// **'Review individual zikr content you\'ve bookmarked. This tab contains the content you saved while reading azkar, allowing you to return to it directly'**
  String get showcaseTourFavoritesZikrDesc;

  /// No description provided for @showcaseTourNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get showcaseTourNext;

  /// No description provided for @showcaseTourPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer Times & Adhan'**
  String get showcaseTourPrayer;

  /// No description provided for @showcaseTourPrayerDesc.
  ///
  /// In en, this message translates to:
  /// **'View accurate prayer times with the ability to hear the Adhan from famous muadhins and adjust prayer times'**
  String get showcaseTourPrayerDesc;

  /// No description provided for @showcaseTourQuran.
  ///
  /// In en, this message translates to:
  /// **'Holy Quran'**
  String get showcaseTourQuran;

  /// No description provided for @showcaseTourQuranDesc.
  ///
  /// In en, this message translates to:
  /// **'Read the Holy Quran in Uthmani script with coloured tajweed, multiple display modes and auto-scroll, listen to famous reciters, search surahs and ayat, and learn the meaning of any word you tap'**
  String get showcaseTourQuranDesc;

  /// No description provided for @showcaseTourSearchDesc.
  ///
  /// In en, this message translates to:
  /// **'Search across all app content: azkar titles and content, the Holy Quran and verses, and hadiths. Find what you need quickly with keyword search'**
  String get showcaseTourSearchDesc;

  /// No description provided for @showcaseTourSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get showcaseTourSearchTitle;

  /// No description provided for @showcaseTourSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get showcaseTourSettings;

  /// No description provided for @showcaseTourSettingsDesc.
  ///
  /// In en, this message translates to:
  /// **'From here you can access settings to customize the app: themes, fonts, notifications and more'**
  String get showcaseTourSettingsDesc;

  /// No description provided for @showcaseTourSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip Tour'**
  String get showcaseTourSkip;

  /// No description provided for @showcaseTourTallyFabDesc.
  ///
  /// In en, this message translates to:
  /// **'Glorify Allah at the touch of a button! The digital tasbeeh lets you track Subhan Allah, Alhamdulillah, Allahu Akbar, and La ilaha illallah. Create multiple counters, set cycle counts, and share your daily dhikr achievements'**
  String get showcaseTourTallyFabDesc;

  /// No description provided for @showcaseTourTallyFabTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasbeeh Counter'**
  String get showcaseTourTallyFabTitle;

  /// No description provided for @showcaseTourWelcomeDesc.
  ///
  /// In en, this message translates to:
  /// **'Let us take you on a quick tour of the main features of the app'**
  String get showcaseTourWelcomeDesc;

  /// No description provided for @showcaseTourWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Elmoslem Pro'**
  String get showcaseTourWelcomeTitle;

  /// No description provided for @showDiacritics.
  ///
  /// In en, this message translates to:
  /// **'Show Diacritics'**
  String get showDiacritics;

  /// No description provided for @showFadl.
  ///
  /// In en, this message translates to:
  /// **'Show fadl'**
  String get showFadl;

  /// No description provided for @showSourceOfZikr.
  ///
  /// In en, this message translates to:
  /// **'Show source of zikr'**
  String get showSourceOfZikr;

  /// No description provided for @showZikrIndex.
  ///
  /// In en, this message translates to:
  /// **'Show zikr index'**
  String get showZikrIndex;

  /// No description provided for @shuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get shuffle;

  /// No description provided for @shuffleModeActivated.
  ///
  /// In en, this message translates to:
  /// **'Shuffle Mode Activated'**
  String get shuffleModeActivated;

  /// No description provided for @shuffleModeDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Shuffle Mode Deactivated'**
  String get shuffleModeDeactivated;

  /// No description provided for @siddiq_hamdoun.
  ///
  /// In en, this message translates to:
  /// **'Siddiq Hamdoun'**
  String get siddiq_hamdoun;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @smartsite.
  ///
  /// In en, this message translates to:
  /// **'Smart Team'**
  String get smartsite;

  /// No description provided for @soundEffectAtEveryPraise.
  ///
  /// In en, this message translates to:
  /// **'Sound effect at every praise'**
  String get soundEffectAtEveryPraise;

  /// No description provided for @soundEffectAtSingleZikrEnd.
  ///
  /// In en, this message translates to:
  /// **'Sound effect at single zikr end'**
  String get soundEffectAtSingleZikrEnd;

  /// No description provided for @soundEffectVolume.
  ///
  /// In en, this message translates to:
  /// **'Sound Effect volume'**
  String get soundEffectVolume;

  /// No description provided for @soundEffectWhenAllZikrEnd.
  ///
  /// In en, this message translates to:
  /// **'Sound effect when all zikr end'**
  String get soundEffectWhenAllZikrEnd;

  /// No description provided for @sourceAbuDawood.
  ///
  /// In en, this message translates to:
  /// **'Sunan Abi Dawud'**
  String get sourceAbuDawood;

  /// No description provided for @sourceAdDarami.
  ///
  /// In en, this message translates to:
  /// **'Sunan al-Darimi'**
  String get sourceAdDarami;

  /// No description provided for @sourceAhmad.
  ///
  /// In en, this message translates to:
  /// **'Musnad Ahmad ibn Hanbal'**
  String get sourceAhmad;

  /// No description provided for @sourceAnNasai.
  ///
  /// In en, this message translates to:
  /// **'Al-Sunan al-Sughra by al-Nasa\'i'**
  String get sourceAnNasai;

  /// No description provided for @sourceAthar.
  ///
  /// In en, this message translates to:
  /// **'Athr'**
  String get sourceAthar;

  /// No description provided for @sourceAtTabarani.
  ///
  /// In en, this message translates to:
  /// **'at-Tabarani'**
  String get sourceAtTabarani;

  /// No description provided for @sourceAtTirmidhi.
  ///
  /// In en, this message translates to:
  /// **'Sunan al-Tirmidhi'**
  String get sourceAtTirmidhi;

  /// No description provided for @sourceBayhaqi.
  ///
  /// In en, this message translates to:
  /// **'Sunan al-Bayhaqi'**
  String get sourceBayhaqi;

  /// No description provided for @sourceHakim.
  ///
  /// In en, this message translates to:
  /// **'Al-Mustadrak ala al-Sahihayn'**
  String get sourceHakim;

  /// No description provided for @sourceIbnMajah.
  ///
  /// In en, this message translates to:
  /// **'Sunan IbnMajah'**
  String get sourceIbnMajah;

  /// No description provided for @sourceIbnSunny.
  ///
  /// In en, this message translates to:
  /// **'IbnSunny'**
  String get sourceIbnSunny;

  /// No description provided for @sourceMalik.
  ///
  /// In en, this message translates to:
  /// **'Muwatta Imam Malik'**
  String get sourceMalik;

  /// No description provided for @sourceQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get sourceQuran;

  /// No description provided for @sourceSahihBukhari.
  ///
  /// In en, this message translates to:
  /// **'Sahih al-Bukhari'**
  String get sourceSahihBukhari;

  /// No description provided for @sourceSahihMuslim.
  ///
  /// In en, this message translates to:
  /// **'Sahih Muslim'**
  String get sourceSahihMuslim;

  /// No description provided for @spellingErrorIn.
  ///
  /// In en, this message translates to:
  /// **'There is a spelling error in'**
  String get spellingErrorIn;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @startingFullAdhanTest.
  ///
  /// In en, this message translates to:
  /// **'Starting adhan test for all prayers...'**
  String get startingFullAdhanTest;

  /// No description provided for @stopAdhan.
  ///
  /// In en, this message translates to:
  /// **'Stop Adhan'**
  String get stopAdhan;

  /// No description provided for @subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subject;

  /// No description provided for @subtitleColor.
  ///
  /// In en, this message translates to:
  /// **'Subtitle color'**
  String get subtitleColor;

  /// No description provided for @sunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get sunrise;

  /// No description provided for @sunriseEnd.
  ///
  /// In en, this message translates to:
  /// **'Sunrise End'**
  String get sunriseEnd;

  /// No description provided for @sunriseEndCountdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Sunrise End'**
  String get sunriseEndCountdownTitle;

  /// No description provided for @sunriseEndNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Sunrise time has ended now'**
  String get sunriseEndNotificationBody;

  /// No description provided for @sunriseNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'It\'s sunrise time now'**
  String get sunriseNotificationBody;

  /// No description provided for @suraAlKahf.
  ///
  /// In en, this message translates to:
  /// **'Surah Al-Kahf'**
  String get suraAlKahf;

  /// No description provided for @suraAlKahfReminder.
  ///
  /// In en, this message translates to:
  /// **'Surah Al-Kahf Reminder'**
  String get suraAlKahfReminder;

  /// No description provided for @suraAlMulk.
  ///
  /// In en, this message translates to:
  /// **'Surah Al-Mulk'**
  String get suraAlMulk;

  /// No description provided for @suraAsSajdah.
  ///
  /// In en, this message translates to:
  /// **'Surah As-Sajdah'**
  String get suraAsSajdah;

  /// No description provided for @surahNames.
  ///
  /// In en, this message translates to:
  /// **'Surah Names'**
  String get surahNames;

  /// No description provided for @surahs.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get surahs;

  /// No description provided for @tafsir.
  ///
  /// In en, this message translates to:
  /// **'Tafsir'**
  String get tafsir;

  /// No description provided for @tafsirChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change tafsir'**
  String get tafsirChangeTitle;

  /// No description provided for @tafsirIsEmptyNote.
  ///
  /// In en, this message translates to:
  /// **'No tafsir available for this ayah'**
  String get tafsirIsEmptyNote;

  /// No description provided for @tajweedAyahData.
  ///
  /// In en, this message translates to:
  /// **'Ayah tajweed rulings'**
  String get tajweedAyahData;

  /// No description provided for @tajweedDownloadText.
  ///
  /// In en, this message translates to:
  /// **'Download tajweed rulings'**
  String get tajweedDownloadText;

  /// No description provided for @tajweedLoadErrorText.
  ///
  /// In en, this message translates to:
  /// **'Could not load tajweed data'**
  String get tajweedLoadErrorText;

  /// No description provided for @tajweedNoDataText.
  ///
  /// In en, this message translates to:
  /// **'No tajweed data for this ayah'**
  String get tajweedNoDataText;

  /// No description provided for @tajweedRules.
  ///
  /// In en, this message translates to:
  /// **'Tajweed rules'**
  String get tajweedRules;

  /// No description provided for @tajweedUnavailableText.
  ///
  /// In en, this message translates to:
  /// **'Tajweed data is currently unavailable'**
  String get tajweedUnavailableText;

  /// No description provided for @tally.
  ///
  /// In en, this message translates to:
  /// **'Tally'**
  String get tally;

  /// No description provided for @tallyActualCounterDesc.
  ///
  /// In en, this message translates to:
  /// **'Actual value of counter'**
  String get tallyActualCounterDesc;

  /// No description provided for @tallyEditor.
  ///
  /// In en, this message translates to:
  /// **'Tally Editor'**
  String get tallyEditor;

  /// No description provided for @tasmeeActual.
  ///
  /// In en, this message translates to:
  /// **'Recited'**
  String get tasmeeActual;

  /// No description provided for @tasmeeCheckServer.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get tasmeeCheckServer;

  /// No description provided for @tasmeeDisclaimerShort.
  ///
  /// In en, this message translates to:
  /// **'Automatic checking can be wrong and does not replace a qualified teacher; accuracy is lower for children under 12.'**
  String get tasmeeDisclaimerShort;

  /// No description provided for @tasmeeEngineLocal.
  ///
  /// In en, this message translates to:
  /// **'Local model (offline)'**
  String get tasmeeEngineLocal;

  /// No description provided for @tasmeeEngineServer.
  ///
  /// In en, this message translates to:
  /// **'Muaalem server (checked after stopping)'**
  String get tasmeeEngineServer;

  /// No description provided for @tasmeeExit.
  ///
  /// In en, this message translates to:
  /// **'Exit Tasmee mode'**
  String get tasmeeExit;

  /// No description provided for @tasmeeExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get tasmeeExpected;

  /// No description provided for @tasmeeHideWords.
  ///
  /// In en, this message translates to:
  /// **'Hide words'**
  String get tasmeeHideWords;

  /// No description provided for @tasmeeModelDownload.
  ///
  /// In en, this message translates to:
  /// **'Download the Tasmee model'**
  String get tasmeeModelDownload;

  /// No description provided for @tasmeeModelDownloadNote.
  ///
  /// In en, this message translates to:
  /// **'A 73 MB model downloaded once; Tasmee then works offline.'**
  String get tasmeeModelDownloadNote;

  /// No description provided for @tasmeeModelDownloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Download Tasmee model'**
  String get tasmeeModelDownloadTitle;

  /// No description provided for @tasmeeModelReady.
  ///
  /// In en, this message translates to:
  /// **'Tasmee model is ready and works offline'**
  String get tasmeeModelReady;

  /// No description provided for @tasmeeModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasmee model (73 MB)'**
  String get tasmeeModelTitle;

  /// No description provided for @tasmeeNoErrors.
  ///
  /// In en, this message translates to:
  /// **'Well done! No errors'**
  String get tasmeeNoErrors;

  /// No description provided for @tasmeeNormalErrors.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation'**
  String get tasmeeNormalErrors;

  /// No description provided for @tasmeeProcessing.
  ///
  /// In en, this message translates to:
  /// **'Analysing your recitation…'**
  String get tasmeeProcessing;

  /// No description provided for @tasmeeRecording.
  ///
  /// In en, this message translates to:
  /// **'Reciting…'**
  String get tasmeeRecording;

  /// No description provided for @tasmeeResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasmee result'**
  String get tasmeeResultsTitle;

  /// No description provided for @tasmeeResultsToggle.
  ///
  /// In en, this message translates to:
  /// **'Show Tasmee result'**
  String get tasmeeResultsToggle;

  /// No description provided for @tasmeeRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry recitation'**
  String get tasmeeRetry;

  /// No description provided for @tasmeeServerUrl.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get tasmeeServerUrl;

  /// No description provided for @tasmeeSettings.
  ///
  /// In en, this message translates to:
  /// **'Tasmee settings'**
  String get tasmeeSettings;

  /// No description provided for @tasmeeShowWords.
  ///
  /// In en, this message translates to:
  /// **'Show words'**
  String get tasmeeShowWords;

  /// No description provided for @tasmeeStartRecording.
  ///
  /// In en, this message translates to:
  /// **'Start recitation'**
  String get tasmeeStartRecording;

  /// No description provided for @tasmeeStopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop & show result'**
  String get tasmeeStopRecording;

  /// No description provided for @tasmeeTajweedErrors.
  ///
  /// In en, this message translates to:
  /// **'Tajweed'**
  String get tasmeeTajweedErrors;

  /// No description provided for @tasmeeTashkeelErrors.
  ///
  /// In en, this message translates to:
  /// **'Tashkeel'**
  String get tasmeeTashkeelErrors;

  /// No description provided for @tasmeeTotalErrors.
  ///
  /// In en, this message translates to:
  /// **'Total errors'**
  String get tasmeeTotalErrors;

  /// No description provided for @testCompleted.
  ///
  /// In en, this message translates to:
  /// **'Test Completed'**
  String get testCompleted;

  /// No description provided for @testCountdown.
  ///
  /// In en, this message translates to:
  /// **'Test Countdown Notification'**
  String get testCountdown;

  /// No description provided for @testFullAdhan.
  ///
  /// In en, this message translates to:
  /// **'Test Adhan Notification'**
  String get testFullAdhan;

  /// No description provided for @text.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get text;

  /// No description provided for @textColor.
  ///
  /// In en, this message translates to:
  /// **'Text color'**
  String get textColor;

  /// No description provided for @themeAppColor.
  ///
  /// In en, this message translates to:
  /// **'App Color'**
  String get themeAppColor;

  /// No description provided for @themeApperance.
  ///
  /// In en, this message translates to:
  /// **'Apperance'**
  String get themeApperance;

  /// No description provided for @themeBackgroundColor.
  ///
  /// In en, this message translates to:
  /// **'Background Color'**
  String get themeBackgroundColor;

  /// No description provided for @themeManager.
  ///
  /// In en, this message translates to:
  /// **'Theme Control'**
  String get themeManager;

  /// No description provided for @themeMigrationDesc.
  ///
  /// In en, this message translates to:
  /// **'We\'ve added a new Rawh theme with a distinctive Islamic color palette. Would you like to try it?'**
  String get themeMigrationDesc;

  /// No description provided for @themeMigrationKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep Current'**
  String get themeMigrationKeep;

  /// No description provided for @themeMigrationTitle.
  ///
  /// In en, this message translates to:
  /// **'New Theme Available!'**
  String get themeMigrationTitle;

  /// No description provided for @themeMigrationTry.
  ///
  /// In en, this message translates to:
  /// **'Try New Theme'**
  String get themeMigrationTry;

  /// No description provided for @themeOverrideBackground.
  ///
  /// In en, this message translates to:
  /// **'Override Background'**
  String get themeOverrideBackground;

  /// No description provided for @themePresets.
  ///
  /// In en, this message translates to:
  /// **'Color Presets'**
  String get themePresets;

  /// No description provided for @themeSelectColor.
  ///
  /// In en, this message translates to:
  /// **'Select Color'**
  String get themeSelectColor;

  /// No description provided for @themeSelectionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm Selection'**
  String get themeSelectionConfirm;

  /// No description provided for @themeSelectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap any theme to preview it instantly'**
  String get themeSelectionSubtitle;

  /// No description provided for @themeSelectionTapToPreview.
  ///
  /// In en, this message translates to:
  /// **'Tap to switch'**
  String get themeSelectionTapToPreview;

  /// No description provided for @themeSelectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Theme'**
  String get themeSelectionTitle;

  /// No description provided for @themeUseMaterial3.
  ///
  /// In en, this message translates to:
  /// **'Use Material3'**
  String get themeUseMaterial3;

  /// No description provided for @themeUserOldTheme.
  ///
  /// In en, this message translates to:
  /// **'User Old Theme'**
  String get themeUserOldTheme;

  /// No description provided for @times.
  ///
  /// In en, this message translates to:
  /// **'Times'**
  String get times;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @titleColor.
  ///
  /// In en, this message translates to:
  /// **'Title color'**
  String get titleColor;

  /// No description provided for @translate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translate;

  /// No description provided for @translationLanguage.
  ///
  /// In en, this message translates to:
  /// **'Translation Language'**
  String get translationLanguage;

  /// No description provided for @trueBlackTheme.
  ///
  /// In en, this message translates to:
  /// **'True black Theme'**
  String get trueBlackTheme;

  /// No description provided for @tryDifferentQuery.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term'**
  String get tryDifferentQuery;

  /// No description provided for @typical.
  ///
  /// In en, this message translates to:
  /// **'Typical'**
  String get typical;

  /// No description provided for @unknownLocation.
  ///
  /// In en, this message translates to:
  /// **'Unknown Location'**
  String get unknownLocation;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update Now'**
  String get updateNow;

  /// No description provided for @updatesHistory.
  ///
  /// In en, this message translates to:
  /// **'Updates History'**
  String get updatesHistory;

  /// No description provided for @useHindiDigits.
  ///
  /// In en, this message translates to:
  /// **'Use Hindi Digits'**
  String get useHindiDigits;

  /// No description provided for @valueMustBeGreaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'Value must be greater than zero'**
  String get valueMustBeGreaterThanZero;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @vibrationDuration.
  ///
  /// In en, this message translates to:
  /// **'Vibration duration (ms)'**
  String get vibrationDuration;

  /// No description provided for @wadie_alyamani.
  ///
  /// In en, this message translates to:
  /// **'Wadie Al-Yamani'**
  String get wadie_alyamani;

  /// No description provided for @wordInfoData.
  ///
  /// In en, this message translates to:
  /// **'Word info data'**
  String get wordInfoData;

  /// No description provided for @wordInfoEerab.
  ///
  /// In en, this message translates to:
  /// **'Grammar (I\'rab)'**
  String get wordInfoEerab;

  /// No description provided for @wordInfoLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this word\'s data.'**
  String get wordInfoLoadError;

  /// No description provided for @wordInfoMeaning.
  ///
  /// In en, this message translates to:
  /// **'Word meanings'**
  String get wordInfoMeaning;

  /// No description provided for @wordInfoNoData.
  ///
  /// In en, this message translates to:
  /// **'No data for this word.'**
  String get wordInfoNoData;

  /// No description provided for @wordInfoRecitations.
  ///
  /// In en, this message translates to:
  /// **'Ten recitations'**
  String get wordInfoRecitations;

  /// No description provided for @wordInfoTasreef.
  ///
  /// In en, this message translates to:
  /// **'Morphology'**
  String get wordInfoTasreef;

  /// No description provided for @wordInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'About this word'**
  String get wordInfoTitle;

  /// Word info unavailable template
  ///
  /// In en, this message translates to:
  /// **'Data for {kind} is not downloaded on this device.'**
  String wordInfoUnavailable(String kind);

  /// No description provided for @yasser_alhouri.
  ///
  /// In en, this message translates to:
  /// **'Yasser Al-Houri'**
  String get yasser_alhouri;

  /// No description provided for @yellowBookmark.
  ///
  /// In en, this message translates to:
  /// **'Yellow Bookmark'**
  String get yellowBookmark;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @zikrContent.
  ///
  /// In en, this message translates to:
  /// **'Zikr content'**
  String get zikrContent;

  /// No description provided for @zikrIndex.
  ///
  /// In en, this message translates to:
  /// **'Zikr Index'**
  String get zikrIndex;

  /// No description provided for @zikrRestoreSession.
  ///
  /// In en, this message translates to:
  /// **'Zikr session restoration'**
  String get zikrRestoreSession;

  /// No description provided for @zikrViewerRestoreSessionMsg.
  ///
  /// In en, this message translates to:
  /// **'We found a previous session, would you like to restore it?'**
  String get zikrViewerRestoreSessionMsg;

  /// No description provided for @duas.
  ///
  /// In en, this message translates to:
  /// **'Duas'**
  String get duas;

  /// No description provided for @duasAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get duasAll;

  /// No description provided for @duasAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get duasAllCategories;

  /// No description provided for @duasCount.
  ///
  /// In en, this message translates to:
  /// **'Duas count: {count}'**
  String duasCount(int count);

  /// No description provided for @duasUpdated.
  ///
  /// In en, this message translates to:
  /// **'Default duas updated'**
  String get duasUpdated;

  /// No description provided for @searchInDuas.
  ///
  /// In en, this message translates to:
  /// **'Search duas...'**
  String get searchInDuas;

  /// No description provided for @authenticDuas.
  ///
  /// In en, this message translates to:
  /// **'Authentic Duas'**
  String get authenticDuas;

  /// No description provided for @myDuas.
  ///
  /// In en, this message translates to:
  /// **'My Duas'**
  String get myDuas;

  /// No description provided for @addDua.
  ///
  /// In en, this message translates to:
  /// **'Add Dua'**
  String get addDua;

  /// No description provided for @editDua.
  ///
  /// In en, this message translates to:
  /// **'Edit Dua'**
  String get editDua;

  /// No description provided for @duaTitle.
  ///
  /// In en, this message translates to:
  /// **'Dua title'**
  String get duaTitle;

  /// No description provided for @duaTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Dua for relief'**
  String get duaTitleHint;

  /// No description provided for @duaText.
  ///
  /// In en, this message translates to:
  /// **'Dua text'**
  String get duaText;

  /// No description provided for @duaTextHint.
  ///
  /// In en, this message translates to:
  /// **'Write the dua text here...'**
  String get duaTextHint;

  /// No description provided for @duaCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get duaCategory;

  /// No description provided for @duaCategoryGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get duaCategoryGeneral;

  /// No description provided for @duaCategoryAnxiety.
  ///
  /// In en, this message translates to:
  /// **'Anxiety & Sadness'**
  String get duaCategoryAnxiety;

  /// No description provided for @duaCategoryProvision.
  ///
  /// In en, this message translates to:
  /// **'Provision & Debt'**
  String get duaCategoryProvision;

  /// No description provided for @duaCategoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health & Healing'**
  String get duaCategoryHealth;

  /// No description provided for @duaCategoryTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get duaCategoryTravel;

  /// No description provided for @duaCategoryParents.
  ///
  /// In en, this message translates to:
  /// **'Parents'**
  String get duaCategoryParents;

  /// No description provided for @duaCategoryForgiveness.
  ///
  /// In en, this message translates to:
  /// **'Forgiveness'**
  String get duaCategoryForgiveness;

  /// No description provided for @duaFadl.
  ///
  /// In en, this message translates to:
  /// **'Virtue of the Dua'**
  String get duaFadl;

  /// No description provided for @duaSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get duaSource;

  /// No description provided for @deleteDuaConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this dua permanently?'**
  String get deleteDuaConfirm;

  /// No description provided for @noUserDuas.
  ///
  /// In en, this message translates to:
  /// **'No personal duas yet'**
  String get noUserDuas;

  /// No description provided for @noUserDuasDesc.
  ///
  /// In en, this message translates to:
  /// **'Add your own duas and they will stay here always, even after default duas updates'**
  String get noUserDuasDesc;

  /// No description provided for @noDuasFound.
  ///
  /// In en, this message translates to:
  /// **'No matching results'**
  String get noDuasFound;

  /// No description provided for @noDuasFoundDesc.
  ///
  /// In en, this message translates to:
  /// **'Try a different keyword or category'**
  String get noDuasFoundDesc;

  /// No description provided for @shortFavoritesZikr.
  ///
  /// In en, this message translates to:
  /// **'My Zikr'**
  String get shortFavoritesZikr;

  /// No description provided for @shortPrayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get shortPrayerTimes;

  /// No description provided for @duaHadithGrade.
  ///
  /// In en, this message translates to:
  /// **'Hadith grade'**
  String get duaHadithGrade;

  /// No description provided for @duaReferenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Reference number'**
  String get duaReferenceNumber;

  /// No description provided for @duaSourceType.
  ///
  /// In en, this message translates to:
  /// **'Source type'**
  String get duaSourceType;

  /// No description provided for @duaSourceTypeQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get duaSourceTypeQuran;

  /// No description provided for @duaSourceTypeHadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get duaSourceTypeHadith;

  /// No description provided for @duaSourceTypePersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal dua'**
  String get duaSourceTypePersonal;

  /// No description provided for @shareImageBackgroundStyle.
  ///
  /// In en, this message translates to:
  /// **'Background style'**
  String get shareImageBackgroundStyle;

  /// No description provided for @shareImageBackgroundPlain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get shareImageBackgroundPlain;

  /// No description provided for @shareImageBackgroundPattern.
  ///
  /// In en, this message translates to:
  /// **'Islamic pattern'**
  String get shareImageBackgroundPattern;

  /// No description provided for @shareImageBackgroundMosque.
  ///
  /// In en, this message translates to:
  /// **'Mosque'**
  String get shareImageBackgroundMosque;

  /// No description provided for @shareImageBackgroundFrame.
  ///
  /// In en, this message translates to:
  /// **'Ornamental frame'**
  String get shareImageBackgroundFrame;

  /// No description provided for @shareImageAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get shareImageAppearance;

  /// No description provided for @shareImageColors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get shareImageColors;

  /// No description provided for @shareImageTypography.
  ///
  /// In en, this message translates to:
  /// **'Fonts'**
  String get shareImageTypography;

  /// No description provided for @shareImageContentOptions.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get shareImageContentOptions;

  /// No description provided for @shareImageBodyFont.
  ///
  /// In en, this message translates to:
  /// **'Text font'**
  String get shareImageBodyFont;

  /// No description provided for @shareImageTitleFont.
  ///
  /// In en, this message translates to:
  /// **'Title font'**
  String get shareImageTitleFont;

  /// No description provided for @shareImageFontSize.
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get shareImageFontSize;

  /// No description provided for @shareImageMatchTheme.
  ///
  /// In en, this message translates to:
  /// **'Match current theme'**
  String get shareImageMatchTheme;

  /// No description provided for @shareImageCustomize.
  ///
  /// In en, this message translates to:
  /// **'Customize design'**
  String get shareImageCustomize;

  /// No description provided for @shareImageZikrNumber.
  ///
  /// In en, this message translates to:
  /// **'Dhikr #{number}'**
  String shareImageZikrNumber(int number);

  /// No description provided for @shareImageBrand.
  ///
  /// In en, this message translates to:
  /// **'Elmoslem Pro app'**
  String get shareImageBrand;

  /// No description provided for @mushafFontsTitle.
  ///
  /// In en, this message translates to:
  /// **'Mushaf fonts (604 pages)'**
  String get mushafFontsTitle;

  /// No description provided for @mushafFontsDownload.
  ///
  /// In en, this message translates to:
  /// **'Download all Mushaf fonts'**
  String get mushafFontsDownload;

  /// No description provided for @mushafFontsDownloadNote.
  ///
  /// In en, this message translates to:
  /// **'About 65 MB. Downloaded once, the Mushaf then works fully offline.'**
  String get mushafFontsDownloadNote;

  /// No description provided for @mushafFontsReady.
  ///
  /// In en, this message translates to:
  /// **'All Mushaf fonts are downloaded'**
  String get mushafFontsReady;

  /// Seeded Mushaf font pages count
  ///
  /// In en, this message translates to:
  /// **'{count} of 604 pages on this device'**
  String mushafFontsSeededPages(int count);

  /// No description provided for @mushafFontsDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading Mushaf fonts…'**
  String get mushafFontsDownloading;

  /// No description provided for @mushafFontsDownloadDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'The Mushaf page fonts (about 65 MB) are not built into the app to keep it small. Download them once so every page opens instantly offline — or continue now and pages will load one by one as you read.'**
  String get mushafFontsDownloadDialogMessage;

  /// No description provided for @fontsDownloadNow.
  ///
  /// In en, this message translates to:
  /// **'Download now'**
  String get fontsDownloadNow;

  /// No description provided for @fontsDownloadInBackground.
  ///
  /// In en, this message translates to:
  /// **'In background'**
  String get fontsDownloadInBackground;

  /// No description provided for @fontsDownloadingInBackground.
  ///
  /// In en, this message translates to:
  /// **'Downloading Mushaf fonts in the background'**
  String get fontsDownloadingInBackground;

  /// No description provided for @azkarSoundsTitle.
  ///
  /// In en, this message translates to:
  /// **'Azkar audio (offline)'**
  String get azkarSoundsTitle;

  /// No description provided for @azkarSoundsDownload.
  ///
  /// In en, this message translates to:
  /// **'Download azkar audio'**
  String get azkarSoundsDownload;

  /// No description provided for @azkarSoundsDownloadNote.
  ///
  /// In en, this message translates to:
  /// **'About 6 MB. Downloaded once for offline recitation playback.'**
  String get azkarSoundsDownloadNote;

  /// No description provided for @azkarSoundsReady.
  ///
  /// In en, this message translates to:
  /// **'Azkar audio is downloaded'**
  String get azkarSoundsReady;

  /// No description provided for @ali_mulla.
  ///
  /// In en, this message translates to:
  /// **'Ali Ibn Ahmad Mulla (Makkah Haram)'**
  String get ali_mulla;

  /// No description provided for @makkah_haram.
  ///
  /// In en, this message translates to:
  /// **'Adhan of Makkah Haram'**
  String get makkah_haram;

  /// No description provided for @madinah_haram.
  ///
  /// In en, this message translates to:
  /// **'Adhan of Madinah Haram'**
  String get madinah_haram;

  /// No description provided for @al_aqsa.
  ///
  /// In en, this message translates to:
  /// **'Adhan of Al-Aqsa Mosque'**
  String get al_aqsa;

  /// Pack download progress
  ///
  /// In en, this message translates to:
  /// **'{received} MB of {total} MB ({percent}%)'**
  String downloadProgressText(String received, String total, int percent);

  /// Pack download progress unknown total
  ///
  /// In en, this message translates to:
  /// **'Downloading… {received} MB'**
  String downloadProgressUnknown(String received);

  /// Pack extraction progress
  ///
  /// In en, this message translates to:
  /// **'Extracting… {done}/{total}'**
  String extractProgressText(int done, int total);

  /// No description provided for @downloadCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Download complete'**
  String get downloadCompleteTitle;

  /// No description provided for @downloadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get downloadFailedTitle;

  /// No description provided for @downloadFailedText.
  ///
  /// In en, this message translates to:
  /// **'Download failed — tap download to retry'**
  String get downloadFailedText;
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();

  @override
  Future<S> load(Locale locale) {
    return SynchronousFuture<S>(lookupS(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'ar', 'en', 'fr', 'hi', 'tr', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_SDelegate old) => false;
}

S lookupS(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return SAm();
    case 'ar':
      return SAr();
    case 'en':
      return SEn();
    case 'fr':
      return SFr();
    case 'hi':
      return SHi();
    case 'tr':
      return STr();
    case 'ur':
      return SUr();
  }

  throw FlutterError(
    'S.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
