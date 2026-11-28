import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @workspaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Files to Markdown'**
  String get workspaceTitle;

  /// No description provided for @workspaceIntro.
  ///
  /// In en, this message translates to:
  /// **'Convert documents, images, audio and links to .md.'**
  String get workspaceIntro;

  /// No description provided for @updatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updatesTitle;

  /// No description provided for @updateInstalledVersion.
  ///
  /// In en, this message translates to:
  /// **'Installed version {version}'**
  String updateInstalledVersion(String version);

  /// No description provided for @updateChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking GitHub for updates…'**
  String get updateChecking;

  /// No description provided for @updateCheckButton.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get updateCheckButton;

  /// No description provided for @updateCurrent.
  ///
  /// In en, this message translates to:
  /// **'You have the latest version.'**
  String get updateCurrent;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is available. Download size: {size} MB.'**
  String updateAvailable(String version, int size);

  /// No description provided for @updateDownloadButton.
  ///
  /// In en, this message translates to:
  /// **'Download update'**
  String get updateDownloadButton;

  /// No description provided for @updateReady.
  ///
  /// In en, this message translates to:
  /// **'The update is ready to install. Save any open results before continuing.'**
  String get updateReady;

  /// No description provided for @updateInstallButton.
  ///
  /// In en, this message translates to:
  /// **'Install update'**
  String get updateInstallButton;

  /// No description provided for @updateOpenDmg.
  ///
  /// In en, this message translates to:
  /// **'Open disk image'**
  String get updateOpenDmg;

  /// No description provided for @updateMacInstructions.
  ///
  /// In en, this message translates to:
  /// **'Quit MarkItDown UI after opening the disk image. Then drag the new app into Applications and choose Replace.'**
  String get updateMacInstructions;

  /// No description provided for @updateAndroidDownload.
  ///
  /// In en, this message translates to:
  /// **'Open APK download'**
  String get updateAndroidDownload;

  /// No description provided for @updateAndroidInstructions.
  ///
  /// In en, this message translates to:
  /// **'Open the downloaded APK to install the update. If Android reports a signature mismatch, save your results before reinstalling. Uninstalling deletes app data.'**
  String get updateAndroidInstructions;

  /// No description provided for @updateLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the download link. Check that a browser is available and try again.'**
  String get updateLinkFailed;

  /// No description provided for @updateFollowInstaller.
  ///
  /// In en, this message translates to:
  /// **'Follow the prompts in the installer to finish updating.'**
  String get updateFollowInstaller;

  /// No description provided for @updateUnsupported.
  ///
  /// In en, this message translates to:
  /// **'In-app updates are unavailable for this build.'**
  String get updateUnsupported;

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check for updates. Check your connection and try again.'**
  String get updateCheckFailed;

  /// No description provided for @updateDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not download or verify the update. Check your connection and free disk space, then try again.'**
  String get updateDownloadFailed;

  /// No description provided for @updateOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the installer. Check that the downloaded file is available and try again.'**
  String get updateOpenFailed;

  /// No description provided for @closeMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeMaintenance;

  /// No description provided for @maintenanceProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent}%'**
  String maintenanceProgress(int percent);

  /// No description provided for @speechModelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Speech models'**
  String get speechModelsTitle;

  /// No description provided for @speechModelWarning.
  ///
  /// In en, this message translates to:
  /// **'Whisper Medium may improve transcription. The download takes {size} MB. Transcription uses more RAM and CPU and may run more slowly.'**
  String speechModelWarning(int size);

  /// No description provided for @speechModelDownloadButton.
  ///
  /// In en, this message translates to:
  /// **'Download Whisper Medium'**
  String get speechModelDownloadButton;

  /// No description provided for @speechModelUse.
  ///
  /// In en, this message translates to:
  /// **'Use Whisper Medium'**
  String get speechModelUse;

  /// No description provided for @speechModelNext.
  ///
  /// In en, this message translates to:
  /// **'Takes effect on the next transcription.'**
  String get speechModelNext;

  /// No description provided for @speechModelBundled.
  ///
  /// In en, this message translates to:
  /// **'The next transcription will use the built-in model. Whisper Medium stays downloaded.'**
  String get speechModelBundled;

  /// No description provided for @speechModelUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This build has no optional speech model.'**
  String get speechModelUnavailable;

  /// No description provided for @speechModelFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare Whisper Medium. Check your connection and free disk space, then try again.'**
  String get speechModelFailed;

  /// No description provided for @dropTitle.
  ///
  /// In en, this message translates to:
  /// **'Drop files here'**
  String get dropTitle;

  /// No description provided for @mobileIntakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your files'**
  String get mobileIntakeTitle;

  /// No description provided for @chooseFilesButton.
  ///
  /// In en, this message translates to:
  /// **'Choose files'**
  String get chooseFilesButton;

  /// No description provided for @outputTitle.
  ///
  /// In en, this message translates to:
  /// **'Output'**
  String get outputTitle;

  /// No description provided for @separateOutput.
  ///
  /// In en, this message translates to:
  /// **'Separate files'**
  String get separateOutput;

  /// No description provided for @separateOutputHint.
  ///
  /// In en, this message translates to:
  /// **'One .md per source'**
  String get separateOutputHint;

  /// No description provided for @mergedOutput.
  ///
  /// In en, this message translates to:
  /// **'One document'**
  String get mergedOutput;

  /// No description provided for @mergedOutputHint.
  ///
  /// In en, this message translates to:
  /// **'Combine into a single .md'**
  String get mergedOutputHint;

  /// No description provided for @batchTitle.
  ///
  /// In en, this message translates to:
  /// **'File queue'**
  String get batchTitle;

  /// No description provided for @batchCount.
  ///
  /// In en, this message translates to:
  /// **'Ready: {ready} of {total}'**
  String batchCount(int ready, int total);

  /// No description provided for @previewTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open preview'**
  String get previewTooltip;

  /// No description provided for @saveFolderButton.
  ///
  /// In en, this message translates to:
  /// **'Save to folder'**
  String get saveFolderButton;

  /// No description provided for @savingLabel.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get savingLabel;

  /// No description provided for @saveFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder for Markdown files'**
  String get saveFolderTitle;

  /// No description provided for @batchSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved .md files: {count}'**
  String batchSaved(int count);

  /// No description provided for @batchSavePartial.
  ///
  /// In en, this message translates to:
  /// **'Saved: {saved}. Failed: {failed}. You can save each result from its preview.'**
  String batchSavePartial(int saved, int failed);

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Check access to the destination or choose another folder.'**
  String get saveFailed;

  /// No description provided for @pickFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the selected files.'**
  String get pickFailed;

  /// No description provided for @separateFailedHint.
  ///
  /// In en, this message translates to:
  /// **'You can save the files that converted successfully.'**
  String get separateFailedHint;

  /// No description provided for @pickAnotherButton.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get pickAnotherButton;

  /// No description provided for @noFilename.
  ///
  /// In en, this message translates to:
  /// **'(unnamed)'**
  String get noFilename;

  /// Opens the dialog for converting a web page or a file by its URL
  ///
  /// In en, this message translates to:
  /// **'Paste a link'**
  String get pasteLinkButton;

  /// No description provided for @linkDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Link to a page or file'**
  String get linkDialogTitle;

  /// No description provided for @linkDialogHint.
  ///
  /// In en, this message translates to:
  /// **'https://…'**
  String get linkDialogHint;

  /// Under the URL field: the only network use of the app is downloading what the link points to
  ///
  /// In en, this message translates to:
  /// **'The page or file is downloaded from this link. Your files are not sent anywhere.'**
  String get linkDialogNote;

  /// No description provided for @linkConvertButton.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get linkConvertButton;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// Shown next to the spinner while the linked page or file is being downloaded
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get downloadingLabel;

  /// Shown next to the spinner while conversion runs
  ///
  /// In en, this message translates to:
  /// **'Converting…'**
  String get convertingLabel;

  /// Audio file: speech recognition started, progress not known (decoding and loading the model, or the file has no duration in its metadata)
  ///
  /// In en, this message translates to:
  /// **'Recognizing speech…'**
  String get transcribingLabel;

  /// Audio file: share of the recording already recognized
  ///
  /// In en, this message translates to:
  /// **'Recognizing speech… {percent}%'**
  String transcribingProgressLabel(int percent);

  /// Under the speech recognition progress bar
  ///
  /// In en, this message translates to:
  /// **'Offline, on this device. A long recording takes minutes.'**
  String get transcribingHint;

  /// After Stop was pressed: whisper finishes the current 30-second window
  ///
  /// In en, this message translates to:
  /// **'Stopping — finishing the current fragment…'**
  String get stoppingLabel;

  /// Stops speech recognition; what is already recognized is kept
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopButton;

  /// No description provided for @copyButton.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyButton;

  /// No description provided for @copiedConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedConfirmation;

  /// No description provided for @saveAsButton.
  ///
  /// In en, this message translates to:
  /// **'Save as .md'**
  String get saveAsButton;

  /// No description provided for @savedConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedConfirmation;

  /// No description provided for @warningsLabel.
  ///
  /// In en, this message translates to:
  /// **'Warnings'**
  String get warningsLabel;

  /// Adds files to the queue, including from a single result
  ///
  /// In en, this message translates to:
  /// **'Add files'**
  String get addFilesButton;

  /// Joins all files of the list into one Markdown document
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get mergeButton;

  /// Title of the merged result preview
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Merged {count} file} other{Merged {count} files}}'**
  String mergedTitle(int count);

  /// No description provided for @mergeOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Files go in this order — drag to change it.'**
  String get mergeOrderHint;

  /// No description provided for @mergeWaitingHint.
  ///
  /// In en, this message translates to:
  /// **'Merging becomes available once all files are converted.'**
  String get mergeWaitingHint;

  /// A failed file blocks the merge until it's removed from the list
  ///
  /// In en, this message translates to:
  /// **'Remove the files with errors to merge the rest.'**
  String get mergeFailedHint;

  /// A merge list item waiting for its turn to be converted
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get waitingLabel;

  /// No description provided for @removeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeTooltip;

  /// Empties the queue and goes back to the start screen
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearButton;

  /// No description provided for @backToListButton.
  ///
  /// In en, this message translates to:
  /// **'Back to list'**
  String get backToListButton;

  /// Suggested name (without .md) for saving a merge: the first file's name and how many others follow it
  ///
  /// In en, this message translates to:
  /// **'{name}_and_{count}_more'**
  String mergedFileName(String name, int count);

  /// A file was dropped or shared while a result or the queue is on screen
  ///
  /// In en, this message translates to:
  /// **'Add to the file queue?'**
  String get incomingTitle;

  /// No description provided for @incomingBody.
  ///
  /// In en, this message translates to:
  /// **'There are files on screen already. Add the new ones to them, or start over?'**
  String get incomingBody;

  /// No description provided for @startOverButton.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get startOverButton;

  /// No description provided for @addButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addButton;

  /// No description provided for @errorUnsupportedTitle.
  ///
  /// In en, this message translates to:
  /// **'Format not supported'**
  String get errorUnsupportedTitle;

  /// Shown when no converter accepted the detected format
  ///
  /// In en, this message translates to:
  /// **'{format} isn\'t supported yet.'**
  String errorUnsupportedBody(String format);

  /// No description provided for @errorCorruptedTitle.
  ///
  /// In en, this message translates to:
  /// **'File is corrupted'**
  String get errorCorruptedTitle;

  /// Shown when the format is recognized but the content can't be parsed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the content: {reason}'**
  String errorCorruptedBody(String reason);

  /// No description provided for @errorLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Limit exceeded'**
  String get errorLimitTitle;

  /// Shown when a ConversionLimits value is exceeded
  ///
  /// In en, this message translates to:
  /// **'{description}'**
  String errorLimitBody(String description);

  /// No description provided for @errorNetworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download'**
  String get errorNetworkTitle;

  /// Link mode: the page or file couldn't be downloaded (no connection, HTTP error)
  ///
  /// In en, this message translates to:
  /// **'{description}'**
  String errorNetworkBody(String description);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
