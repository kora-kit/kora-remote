import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Brick Remote'**
  String get appTitle;

  /// No description provided for @devicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Remotes'**
  String get devicesTitle;

  /// No description provided for @devicesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No TVs yet'**
  String get devicesEmptyTitle;

  /// No description provided for @devicesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a Sony TV on your home network to control it from here.'**
  String get devicesEmptyMessage;

  /// No description provided for @devicesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add by address'**
  String get devicesAdd;

  /// No description provided for @devicesRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get devicesRetry;

  /// No description provided for @devicesRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get devicesRemove;

  /// No description provided for @devicesCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get devicesCancel;

  /// No description provided for @addDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a TV'**
  String get addDeviceTitle;

  /// No description provided for @addDeviceAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'TV address'**
  String get addDeviceAddressLabel;

  /// No description provided for @addDeviceAddressHint.
  ///
  /// In en, this message translates to:
  /// **'For example 192.168.1.20'**
  String get addDeviceAddressHint;

  /// No description provided for @addDeviceNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get addDeviceNameLabel;

  /// No description provided for @addDeviceSubmit.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addDeviceSubmit;

  /// No description provided for @remotePairTitle.
  ///
  /// In en, this message translates to:
  /// **'Pair with this TV'**
  String get remotePairTitle;

  /// No description provided for @remotePairMessage.
  ///
  /// In en, this message translates to:
  /// **'In the TV\'s network settings, turn on IP control with a pre-shared key. Enter the same key here.'**
  String get remotePairMessage;

  /// No description provided for @remotePairKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Pre-shared key'**
  String get remotePairKeyLabel;

  /// No description provided for @remotePairSubmit.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get remotePairSubmit;

  /// No description provided for @remoteForget.
  ///
  /// In en, this message translates to:
  /// **'Forget pairing'**
  String get remoteForget;

  /// No description provided for @remoteRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get remoteRetry;

  /// No description provided for @remoteControlDisabledTitle.
  ///
  /// In en, this message translates to:
  /// **'Remote control is turned off on the TV'**
  String get remoteControlDisabledTitle;

  /// No description provided for @remoteControlDisabledMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn on IP control in the TV\'s network settings, then try again.'**
  String get remoteControlDisabledMessage;

  /// No description provided for @remoteAsleepTitle.
  ///
  /// In en, this message translates to:
  /// **'The TV is asleep'**
  String get remoteAsleepTitle;

  /// No description provided for @remoteAsleepMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn the TV on, then try again.'**
  String get remoteAsleepMessage;

  /// No description provided for @remoteUnreachableTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the TV'**
  String get remoteUnreachableTitle;

  /// No description provided for @remoteUnreachableMessage.
  ///
  /// In en, this message translates to:
  /// **'Check that the TV is on and on the same Wi-Fi network as this phone.'**
  String get remoteUnreachableMessage;

  /// No description provided for @remoteNoKeysTitle.
  ///
  /// In en, this message translates to:
  /// **'No buttons available'**
  String get remoteNoKeysTitle;

  /// No description provided for @remoteNoKeysMessage.
  ///
  /// In en, this message translates to:
  /// **'This TV did not list any controls Brick Remote supports.'**
  String get remoteNoKeysMessage;

  /// No description provided for @failureLocked.
  ///
  /// In en, this message translates to:
  /// **'Your saved TVs could not be unlocked on this device.'**
  String get failureLocked;

  /// No description provided for @failureNewerData.
  ///
  /// In en, this message translates to:
  /// **'This data was saved by a newer version of Brick Remote. Update the app to open it.'**
  String get failureNewerData;

  /// No description provided for @failureInvalidName.
  ///
  /// In en, this message translates to:
  /// **'Use a name of 1 to 60 characters.'**
  String get failureInvalidName;

  /// No description provided for @failureInvalidAddress.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like an address. Use something like 192.168.1.20.'**
  String get failureInvalidAddress;

  /// No description provided for @failureNotLocalAddress.
  ///
  /// In en, this message translates to:
  /// **'Brick Remote only controls TVs on your home network.'**
  String get failureNotLocalAddress;

  /// No description provided for @failureDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This TV is already saved.'**
  String get failureDuplicate;

  /// No description provided for @failureNotFound.
  ///
  /// In en, this message translates to:
  /// **'This TV is no longer saved.'**
  String get failureNotFound;

  /// No description provided for @failureUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach a TV at that address.'**
  String get failureUnreachable;

  /// No description provided for @failureNotIdentified.
  ///
  /// In en, this message translates to:
  /// **'No supported TV answered at that address.'**
  String get failureNotIdentified;

  /// No description provided for @failureInvalidSecret.
  ///
  /// In en, this message translates to:
  /// **'Enter the key, up to 128 characters.'**
  String get failureInvalidSecret;

  /// No description provided for @failureWrongSecret.
  ///
  /// In en, this message translates to:
  /// **'The TV didn\'t accept that key.'**
  String get failureWrongSecret;

  /// No description provided for @failureControlDisabled.
  ///
  /// In en, this message translates to:
  /// **'Remote control is turned off on the TV.'**
  String get failureControlDisabled;

  /// No description provided for @failureNotPaired.
  ///
  /// In en, this message translates to:
  /// **'Pair with the TV first.'**
  String get failureNotPaired;

  /// No description provided for @failureUnsupportedKey.
  ///
  /// In en, this message translates to:
  /// **'This TV doesn\'t support that button.'**
  String get failureUnsupportedKey;

  /// No description provided for @failureAsleep.
  ///
  /// In en, this message translates to:
  /// **'The TV is asleep.'**
  String get failureAsleep;

  /// No description provided for @failureTimeout.
  ///
  /// In en, this message translates to:
  /// **'The TV took too long to answer.'**
  String get failureTimeout;

  /// No description provided for @failureRejected.
  ///
  /// In en, this message translates to:
  /// **'The TV refused that request.'**
  String get failureRejected;

  /// No description provided for @failureUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}).'**
  String failureUnexpected(String code);

  /// No description provided for @devicesRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}? Its pairing is forgotten too.'**
  String devicesRemoveConfirm(String name);

  /// No description provided for @keyPowerToggle.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get keyPowerToggle;

  /// No description provided for @keyPowerOn.
  ///
  /// In en, this message translates to:
  /// **'Power on'**
  String get keyPowerOn;

  /// No description provided for @keyPowerOff.
  ///
  /// In en, this message translates to:
  /// **'Power off'**
  String get keyPowerOff;

  /// No description provided for @keyVolumeUp.
  ///
  /// In en, this message translates to:
  /// **'Volume up'**
  String get keyVolumeUp;

  /// No description provided for @keyVolumeDown.
  ///
  /// In en, this message translates to:
  /// **'Volume down'**
  String get keyVolumeDown;

  /// No description provided for @keyMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get keyMute;

  /// No description provided for @keyChannelUp.
  ///
  /// In en, this message translates to:
  /// **'Channel up'**
  String get keyChannelUp;

  /// No description provided for @keyChannelDown.
  ///
  /// In en, this message translates to:
  /// **'Channel down'**
  String get keyChannelDown;

  /// No description provided for @keyUp.
  ///
  /// In en, this message translates to:
  /// **'Up'**
  String get keyUp;

  /// No description provided for @keyDown.
  ///
  /// In en, this message translates to:
  /// **'Down'**
  String get keyDown;

  /// No description provided for @keyLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get keyLeft;

  /// No description provided for @keyRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get keyRight;

  /// No description provided for @keySelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get keySelect;

  /// No description provided for @keyBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get keyBack;

  /// No description provided for @keyHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get keyHome;

  /// No description provided for @keyMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get keyMenu;

  /// No description provided for @keyInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get keyInfo;

  /// No description provided for @keyInput.
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get keyInput;

  /// No description provided for @keyPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get keyPlay;

  /// No description provided for @keyPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get keyPause;

  /// No description provided for @keyPlayPause.
  ///
  /// In en, this message translates to:
  /// **'Play or pause'**
  String get keyPlayPause;

  /// No description provided for @keyStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get keyStop;

  /// No description provided for @keyRewind.
  ///
  /// In en, this message translates to:
  /// **'Rewind'**
  String get keyRewind;

  /// No description provided for @keyFastForward.
  ///
  /// In en, this message translates to:
  /// **'Fast forward'**
  String get keyFastForward;

  /// No description provided for @keyPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get keyPrevious;

  /// No description provided for @keyNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get keyNext;

  /// No description provided for @keyDigit.
  ///
  /// In en, this message translates to:
  /// **'{digit}'**
  String keyDigit(int digit);

  /// No description provided for @keyRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get keyRed;

  /// No description provided for @keyGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get keyGreen;

  /// No description provided for @keyYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get keyYellow;

  /// No description provided for @keyBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get keyBlue;

  /// No description provided for @keyCaptions.
  ///
  /// In en, this message translates to:
  /// **'Captions'**
  String get keyCaptions;

  /// No description provided for @failureNoTextField.
  ///
  /// In en, this message translates to:
  /// **'There\'s no text box open on the TV.'**
  String get failureNoTextField;

  /// No description provided for @failureInvalidText.
  ///
  /// In en, this message translates to:
  /// **'Enter 1 to 1,000 characters.'**
  String get failureInvalidText;

  /// No description provided for @failureLaunchFailed.
  ///
  /// In en, this message translates to:
  /// **'The TV couldn\'t open that app.'**
  String get failureLaunchFailed;

  /// No description provided for @failureNotListed.
  ///
  /// In en, this message translates to:
  /// **'That\'s no longer on the TV\'s list. Open the list again.'**
  String get failureNotListed;

  /// No description provided for @failureNotHeld.
  ///
  /// In en, this message translates to:
  /// **'That button was already released.'**
  String get failureNotHeld;

  /// No description provided for @remoteText.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get remoteText;

  /// No description provided for @remoteApps.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get remoteApps;

  /// No description provided for @remoteInputs.
  ///
  /// In en, this message translates to:
  /// **'Inputs'**
  String get remoteInputs;

  /// No description provided for @textSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Type on the TV'**
  String get textSheetTitle;

  /// No description provided for @textSheetLabel.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get textSheetLabel;

  /// No description provided for @textSheetNotice.
  ///
  /// In en, this message translates to:
  /// **'Text is sent to the TV without encryption. Don\'t type passwords that matter.'**
  String get textSheetNotice;

  /// No description provided for @textSheetSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get textSheetSend;

  /// No description provided for @appsSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Apps on the TV'**
  String get appsSheetTitle;

  /// No description provided for @inputsSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Inputs'**
  String get inputsSheetTitle;

  /// No description provided for @listedEmpty.
  ///
  /// In en, this message translates to:
  /// **'The TV didn\'t list anything.'**
  String get listedEmpty;

  /// No description provided for @appRequested.
  ///
  /// In en, this message translates to:
  /// **'The TV is opening the app.'**
  String get appRequested;

  /// No description provided for @remoteWake.
  ///
  /// In en, this message translates to:
  /// **'Wake TV'**
  String get remoteWake;

  /// No description provided for @remoteWaking.
  ///
  /// In en, this message translates to:
  /// **'Waking the TV'**
  String get remoteWaking;

  /// No description provided for @remoteWakeGaveUp.
  ///
  /// In en, this message translates to:
  /// **'The TV didn\'t wake up. Check that waking over the network is turned on in the TV\'s settings.'**
  String get remoteWakeGaveUp;

  /// No description provided for @failureNoHardwareAddress.
  ///
  /// In en, this message translates to:
  /// **'This TV can\'t be woken from the app. Turn it on with its own remote.'**
  String get failureNoHardwareAddress;

  /// No description provided for @devicesFind.
  ///
  /// In en, this message translates to:
  /// **'Find TVs'**
  String get devicesFind;

  /// No description provided for @discoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'TVs on this network'**
  String get discoveryTitle;

  /// No description provided for @discoverySearching.
  ///
  /// In en, this message translates to:
  /// **'Looking for TVs on this Wi-Fi network'**
  String get discoverySearching;

  /// No description provided for @discoveryStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get discoveryStop;

  /// No description provided for @discoveryAlreadySaved.
  ///
  /// In en, this message translates to:
  /// **'Already saved'**
  String get discoveryAlreadySaved;

  /// No description provided for @discoveryManual.
  ///
  /// In en, this message translates to:
  /// **'Add by address instead'**
  String get discoveryManual;

  /// No description provided for @discoveryNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No TVs found'**
  String get discoveryNoneTitle;

  /// No description provided for @discoveryNoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Check that the TV is on and on the same Wi-Fi network as this phone, or add it by its address.'**
  String get discoveryNoneMessage;

  /// No description provided for @discoveryLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many devices answered. Some may be missing.'**
  String get discoveryLimit;

  /// No description provided for @discoverySearchAgain.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get discoverySearchAgain;

  /// No description provided for @failureNoLocalNetwork.
  ///
  /// In en, this message translates to:
  /// **'This phone isn\'t on a local network. Connect to Wi-Fi, or add the TV by its address.'**
  String get failureNoLocalNetwork;

  /// No description provided for @failureLocalNetworkDenied.
  ///
  /// In en, this message translates to:
  /// **'Brick Remote isn\'t allowed to search the local network. Allow it in Settings, or add the TV by its address.'**
  String get failureLocalNetworkDenied;

  /// No description provided for @failureMulticastUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Searching isn\'t available on this phone. Add the TV by its address.'**
  String get failureMulticastUnavailable;

  /// No description provided for @discoveryOthers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 other device found} other{{count} other devices found}}'**
  String discoveryOthers(int count);

  /// No description provided for @devicesInfrared.
  ///
  /// In en, this message translates to:
  /// **'Infrared'**
  String get devicesInfrared;

  /// No description provided for @devicesAddInfrared.
  ///
  /// In en, this message translates to:
  /// **'Add infrared device'**
  String get devicesAddInfrared;

  /// No description provided for @irSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Infrared device'**
  String get irSetupTitle;

  /// No description provided for @irChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a code file'**
  String get irChooseTitle;

  /// No description provided for @irChooseMessage.
  ///
  /// In en, this message translates to:
  /// **'Infrared devices are set up from a code file you provide in the Brick Remote code format, from number codes you enter one key at a time, or by trying the few code sets the app comes with.'**
  String get irChooseMessage;

  /// No description provided for @irChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get irChooseFile;

  /// No description provided for @irChooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get irChooseAnother;

  /// No description provided for @irFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is larger than 1 MB, so it wasn\'t opened.'**
  String get irFileTooLarge;

  /// No description provided for @irFileNotReadable.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t a Brick Remote code file.'**
  String get irFileNotReadable;

  /// No description provided for @irFileNewer.
  ///
  /// In en, this message translates to:
  /// **'This file uses version {version} of the code format, which is newer than this app. Update Brick Remote to use it.'**
  String irFileNewer(int version);

  /// No description provided for @irFileInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'Code {number} in this file has a problem with \"{field}\". Nothing was imported.'**
  String irFileInvalidCode(int number, String field);

  /// No description provided for @irFileInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file has a problem with \"{field}\". Nothing was imported.'**
  String irFileInvalid(String field);

  /// No description provided for @irSendableCount.
  ///
  /// In en, this message translates to:
  /// **'{sendable} of {total} keys can be sent from this phone.'**
  String irSendableCount(int sendable, int total);

  /// No description provided for @irAlreadyPresent.
  ///
  /// In en, this message translates to:
  /// **'These codes were already imported, so the saved copy is used.'**
  String get irAlreadyPresent;

  /// No description provided for @irTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Try a key'**
  String get irTestTitle;

  /// No description provided for @irTestMessage.
  ///
  /// In en, this message translates to:
  /// **'Point the phone at the device and tap a key to send it once.'**
  String get irTestMessage;

  /// No description provided for @irTestSent.
  ///
  /// In en, this message translates to:
  /// **'{key} was sent. Infrared gets no reply, so check the device: did it respond?'**
  String irTestSent(String key);

  /// No description provided for @irTestYes.
  ///
  /// In en, this message translates to:
  /// **'It responded'**
  String get irTestYes;

  /// No description provided for @irTestNo.
  ///
  /// In en, this message translates to:
  /// **'Nothing happened'**
  String get irTestNo;

  /// No description provided for @irTestResponded.
  ///
  /// In en, this message translates to:
  /// **'Good. Name the device and save it.'**
  String get irTestResponded;

  /// No description provided for @irTestNothing.
  ///
  /// In en, this message translates to:
  /// **'Try another key, point the phone straight at the device, or choose another code file.'**
  String get irTestNothing;

  /// No description provided for @irSave.
  ///
  /// In en, this message translates to:
  /// **'Save device'**
  String get irSave;

  /// No description provided for @failureNoEmitter.
  ///
  /// In en, this message translates to:
  /// **'This phone has no infrared emitter.'**
  String get failureNoEmitter;

  /// No description provided for @failureNoSendableCodes.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t send any of the codes in this file.'**
  String get failureNoSendableCodes;

  /// No description provided for @failureCarrierOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'This phone\'s emitter can\'t send this code\'s frequency.'**
  String get failureCarrierOutOfRange;

  /// No description provided for @failurePatternTooLong.
  ///
  /// In en, this message translates to:
  /// **'This code is too long to send.'**
  String get failurePatternTooLong;

  /// No description provided for @failureUnsupportedProtocol.
  ///
  /// In en, this message translates to:
  /// **'This kind of code isn\'t supported yet.'**
  String get failureUnsupportedProtocol;

  /// No description provided for @failureEmitterUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The infrared emitter isn\'t available right now.'**
  String get failureEmitterUnavailable;

  /// No description provided for @failureTransmitFailed.
  ///
  /// In en, this message translates to:
  /// **'The phone couldn\'t send the infrared signal.'**
  String get failureTransmitFailed;

  /// No description provided for @devicesAddMenu.
  ///
  /// In en, this message translates to:
  /// **'Add device'**
  String get devicesAddMenu;

  /// No description provided for @devicesAddAddressHint.
  ///
  /// In en, this message translates to:
  /// **'For a TV on this Wi-Fi network, by its IP address or name'**
  String get devicesAddAddressHint;

  /// No description provided for @devicesAddInfraredHint.
  ///
  /// In en, this message translates to:
  /// **'For a device with an infrared remote, from a code file'**
  String get devicesAddInfraredHint;

  /// No description provided for @discoveryPermissionWhy.
  ///
  /// In en, this message translates to:
  /// **'To find TVs, Brick Remote needs to look for devices on this Wi-Fi network. It only talks to devices at home, never to the internet. Android will ask you to allow this.'**
  String get discoveryPermissionWhy;

  /// No description provided for @discoveryPermissionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get discoveryPermissionContinue;

  /// No description provided for @discoveryOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get discoveryOpenSettings;

  /// No description provided for @remoteModeButtons.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get remoteModeButtons;

  /// No description provided for @remoteModeTouchpad.
  ///
  /// In en, this message translates to:
  /// **'Touchpad'**
  String get remoteModeTouchpad;

  /// No description provided for @remoteTouchpadLabel.
  ///
  /// In en, this message translates to:
  /// **'Touchpad. Swipe to move, tap to select.'**
  String get remoteTouchpadLabel;

  /// No description provided for @remoteTouchpadHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe to move. Tap to select. Swipe and hold to keep moving.'**
  String get remoteTouchpadHint;

  /// No description provided for @failureInvalidLayout.
  ///
  /// In en, this message translates to:
  /// **'This arrangement could not be saved. Try resetting it.'**
  String get failureInvalidLayout;

  /// No description provided for @layoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Arrange keys'**
  String get layoutTitle;

  /// No description provided for @layoutEdit.
  ///
  /// In en, this message translates to:
  /// **'Arrange keys'**
  String get layoutEdit;

  /// No description provided for @layoutBaseFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get layoutBaseFull;

  /// No description provided for @layoutBaseCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get layoutBaseCompact;

  /// No description provided for @layoutBaseMedia.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get layoutBaseMedia;

  /// No description provided for @layoutShown.
  ///
  /// In en, this message translates to:
  /// **'Shown keys'**
  String get layoutShown;

  /// No description provided for @layoutShownHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to move or hide'**
  String get layoutShownHint;

  /// No description provided for @layoutHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden keys'**
  String get layoutHidden;

  /// No description provided for @layoutHiddenHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to show'**
  String get layoutHiddenHint;

  /// No description provided for @layoutMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get layoutMoveUp;

  /// No description provided for @layoutMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get layoutMoveDown;

  /// No description provided for @layoutHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get layoutHide;

  /// No description provided for @layoutReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get layoutReset;

  /// No description provided for @compatTitle.
  ///
  /// In en, this message translates to:
  /// **'What will work'**
  String get compatTitle;

  /// No description provided for @compatOpen.
  ///
  /// In en, this message translates to:
  /// **'Check what will work'**
  String get compatOpen;

  /// No description provided for @compatOpenFor.
  ///
  /// In en, this message translates to:
  /// **'What works with {family}'**
  String compatOpenFor(String family);

  /// No description provided for @compatIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick the kind of device. Nothing is sent anywhere; the answer comes from this app.'**
  String get compatIntro;

  /// No description provided for @compatLoading.
  ///
  /// In en, this message translates to:
  /// **'Looking it up'**
  String get compatLoading;

  /// No description provided for @compatSupported.
  ///
  /// In en, this message translates to:
  /// **'Supported'**
  String get compatSupported;

  /// No description provided for @compatNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not supported yet'**
  String get compatNotYet;

  /// No description provided for @compatChooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another device'**
  String get compatChooseAnother;

  /// No description provided for @compatWorks.
  ///
  /// In en, this message translates to:
  /// **'What works'**
  String get compatWorks;

  /// No description provided for @compatBefore.
  ///
  /// In en, this message translates to:
  /// **'Before you start, on the device'**
  String get compatBefore;

  /// No description provided for @compatWontWork.
  ///
  /// In en, this message translates to:
  /// **'What won\'t work'**
  String get compatWontWork;

  /// No description provided for @compatRouteNetwork.
  ///
  /// In en, this message translates to:
  /// **'Works over your home Wi-Fi network.'**
  String get compatRouteNetwork;

  /// No description provided for @compatRouteInfrared.
  ///
  /// In en, this message translates to:
  /// **'Works by infrared from this phone, with a code file you import.'**
  String get compatRouteInfrared;

  /// No description provided for @compatRouteNone.
  ///
  /// In en, this message translates to:
  /// **'Brick Remote can\'t control this device from this phone yet.'**
  String get compatRouteNone;

  /// No description provided for @compatFeatureKeys.
  ///
  /// In en, this message translates to:
  /// **'Remote keys'**
  String get compatFeatureKeys;

  /// No description provided for @compatFeatureText.
  ///
  /// In en, this message translates to:
  /// **'Typing text'**
  String get compatFeatureText;

  /// No description provided for @compatFeatureApps.
  ///
  /// In en, this message translates to:
  /// **'Opening apps'**
  String get compatFeatureApps;

  /// No description provided for @compatFeatureInputs.
  ///
  /// In en, this message translates to:
  /// **'Switching inputs'**
  String get compatFeatureInputs;

  /// No description provided for @compatFeatureWake.
  ///
  /// In en, this message translates to:
  /// **'Waking it from sleep'**
  String get compatFeatureWake;

  /// No description provided for @compatStepSameNetwork.
  ///
  /// In en, this message translates to:
  /// **'Connect the device and this phone to the same Wi-Fi network'**
  String get compatStepSameNetwork;

  /// No description provided for @compatStepRemoteControl.
  ///
  /// In en, this message translates to:
  /// **'Turn on remote control and IP control in the network settings'**
  String get compatStepRemoteControl;

  /// No description provided for @compatStepPreSharedKey.
  ///
  /// In en, this message translates to:
  /// **'Set its sign-in to use a pre-shared key, and choose a key'**
  String get compatStepPreSharedKey;

  /// No description provided for @compatStepRemoteStart.
  ///
  /// In en, this message translates to:
  /// **'Turn on remote start, so it can be turned on from the phone'**
  String get compatStepRemoteStart;

  /// No description provided for @compatStepWakeFromNetwork.
  ///
  /// In en, this message translates to:
  /// **'Turn on waking from the network, to wake it from sleep'**
  String get compatStepWakeFromNetwork;

  /// No description provided for @compatStepImportCodeFile.
  ///
  /// In en, this message translates to:
  /// **'Have a code file for this device ready to import'**
  String get compatStepImportCodeFile;

  /// No description provided for @compatGapHttpsOnly.
  ///
  /// In en, this message translates to:
  /// **'Models that only accept secure connections'**
  String get compatGapHttpsOnly;

  /// No description provided for @compatGapNotYet.
  ///
  /// In en, this message translates to:
  /// **'Control over the network: not supported yet'**
  String get compatGapNotYet;

  /// No description provided for @compatGapNoEmitter.
  ///
  /// In en, this message translates to:
  /// **'Infrared: this phone has no infrared emitter'**
  String get compatGapNoEmitter;

  /// No description provided for @familySonyBravia.
  ///
  /// In en, this message translates to:
  /// **'Sony BRAVIA'**
  String get familySonyBravia;

  /// No description provided for @familyLgWebos.
  ///
  /// In en, this message translates to:
  /// **'LG webOS'**
  String get familyLgWebos;

  /// No description provided for @familyFireTv.
  ///
  /// In en, this message translates to:
  /// **'Fire TV'**
  String get familyFireTv;

  /// No description provided for @familyAndroidTv.
  ///
  /// In en, this message translates to:
  /// **'Android TV'**
  String get familyAndroidTv;

  /// No description provided for @familyGoogleTv.
  ///
  /// In en, this message translates to:
  /// **'Google TV'**
  String get familyGoogleTv;

  /// No description provided for @familyRoku.
  ///
  /// In en, this message translates to:
  /// **'Roku'**
  String get familyRoku;

  /// No description provided for @familyOther.
  ///
  /// In en, this message translates to:
  /// **'Not listed'**
  String get familyOther;

  /// No description provided for @settingsOpen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsOpen;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @dataExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export your data'**
  String get dataExportTitle;

  /// No description provided for @dataExportHint.
  ///
  /// In en, this message translates to:
  /// **'Saves your devices, key layouts and infrared code files to one file. Pairing keys are never included.'**
  String get dataExportHint;

  /// No description provided for @dataImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get dataImportTitle;

  /// No description provided for @dataImportHint.
  ///
  /// In en, this message translates to:
  /// **'Adds devices from an export file. TVs need pairing again.'**
  String get dataImportHint;

  /// No description provided for @dataExported.
  ///
  /// In en, this message translates to:
  /// **'Your data was saved.'**
  String get dataExported;

  /// No description provided for @dataImported.
  ///
  /// In en, this message translates to:
  /// **'Added {devices, plural, =0{no devices} =1{1 device} other{{devices} devices}}, {skipped, plural, =0{none already saved} =1{1 already saved} other{{skipped} already saved}}, {codeSets, plural, =0{no new code files} =1{1 new code file} other{{codeSets} new code files}}.'**
  String dataImported(int devices, int skipped, int codeSets);

  /// No description provided for @dataTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That file is too large to be an export from this app. Nothing was changed.'**
  String get dataTooLarge;

  /// No description provided for @dataNotReadable.
  ///
  /// In en, this message translates to:
  /// **'That file isn\'t an export from this app. Nothing was changed.'**
  String get dataNotReadable;

  /// No description provided for @dataNewer.
  ///
  /// In en, this message translates to:
  /// **'This file was written by {writer} (export version {version}). Update the app to import it. Nothing was changed.'**
  String dataNewer(int version, String writer);

  /// No description provided for @dataNewerUnknown.
  ///
  /// In en, this message translates to:
  /// **'This file uses export version {version}, newer than this app reads. Update the app to import it. Nothing was changed.'**
  String dataNewerUnknown(int version);

  /// No description provided for @dataInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file has a problem at {field}. Nothing was changed.'**
  String dataInvalid(String field);

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyTitle;

  /// No description provided for @privacySummary.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on this phone. Nothing is sent to us or anyone else.'**
  String get privacySummary;

  /// No description provided for @privacyNetworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Your network'**
  String get privacyNetworkTitle;

  /// No description provided for @privacyNetworkBody.
  ///
  /// In en, this message translates to:
  /// **'The app talks only to devices on your own network, to find them and send them keys. It doesn\'t use the internet.'**
  String get privacyNetworkBody;

  /// No description provided for @privacyStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Stored on this phone'**
  String get privacyStorageTitle;

  /// No description provided for @privacyStorageBody.
  ///
  /// In en, this message translates to:
  /// **'Your devices, pairing keys and code files are kept in an encrypted database on this phone.'**
  String get privacyStorageBody;

  /// No description provided for @privacyExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Exports'**
  String get privacyExportTitle;

  /// No description provided for @privacyExportBody.
  ///
  /// In en, this message translates to:
  /// **'An export holds device names, addresses, key layouts and code files. It never holds pairing keys or a device\'s hardware address.'**
  String get privacyExportBody;

  /// No description provided for @privacyTrackingTitle.
  ///
  /// In en, this message translates to:
  /// **'No tracking'**
  String get privacyTrackingTitle;

  /// No description provided for @privacyTrackingBody.
  ///
  /// In en, this message translates to:
  /// **'No analytics, ads, crash reports or accounts.'**
  String get privacyTrackingBody;

  /// No description provided for @privacyPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get privacyPermissionsTitle;

  /// No description provided for @privacyPermissionsBody.
  ///
  /// In en, this message translates to:
  /// **'Local network access, asked when you first search, and the infrared emitter where the phone has one.'**
  String get privacyPermissionsBody;

  /// No description provided for @sleepOpen.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get sleepOpen;

  /// No description provided for @sleepTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off after'**
  String get sleepTitle;

  /// No description provided for @sleepKeepOpen.
  ///
  /// In en, this message translates to:
  /// **'Keep this remote open. The screen stays on while the timer runs. If you leave the app, the timer ends without turning anything off.'**
  String get sleepKeepOpen;

  /// No description provided for @sleepMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String sleepMinutes(int minutes);

  /// No description provided for @sleepCustomLabel.
  ///
  /// In en, this message translates to:
  /// **'Other time, in minutes'**
  String get sleepCustomLabel;

  /// No description provided for @sleepCustomHint.
  ///
  /// In en, this message translates to:
  /// **'From {min} to {max} minutes'**
  String sleepCustomHint(int min, int max);

  /// No description provided for @sleepStartCustom.
  ///
  /// In en, this message translates to:
  /// **'Start timer'**
  String get sleepStartCustom;

  /// No description provided for @sleepRunning.
  ///
  /// In en, this message translates to:
  /// **'Turns off at {time}'**
  String sleepRunning(String time);

  /// No description provided for @sleepCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel timer'**
  String get sleepCancel;

  /// No description provided for @sleepDismiss.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get sleepDismiss;

  /// No description provided for @sleepSent.
  ///
  /// In en, this message translates to:
  /// **'The sleep timer turned the device off.'**
  String get sleepSent;

  /// No description provided for @sleepAlreadyOff.
  ///
  /// In en, this message translates to:
  /// **'The sleep timer ended. The device was already off, so nothing was sent.'**
  String get sleepAlreadyOff;

  /// No description provided for @sleepAppClosed.
  ///
  /// In en, this message translates to:
  /// **'The sleep timer ended without turning the device off, because the app was left or closed.'**
  String get sleepAppClosed;

  /// No description provided for @sleepFailed.
  ///
  /// In en, this message translates to:
  /// **'The sleep timer couldn\'t turn the device off: {reason}'**
  String sleepFailed(String reason);

  /// No description provided for @irEnterCodes.
  ///
  /// In en, this message translates to:
  /// **'Enter number codes'**
  String get irEnterCodes;

  /// No description provided for @irCodesTitle.
  ///
  /// In en, this message translates to:
  /// **'Number codes'**
  String get irCodesTitle;

  /// No description provided for @irCodesIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'One code per key'**
  String get irCodesIntroTitle;

  /// No description provided for @irCodesIntro.
  ///
  /// In en, this message translates to:
  /// **'Paste a number code written as groups of four hex digits, such as 0000 006D …. Each code is checked before it\'s added.'**
  String get irCodesIntro;

  /// No description provided for @irCodeKey.
  ///
  /// In en, this message translates to:
  /// **'Key: {key}'**
  String irCodeKey(String key);

  /// No description provided for @irCodeKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a key'**
  String get irCodeKeyTitle;

  /// No description provided for @irCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Number code'**
  String get irCodeLabel;

  /// No description provided for @irCodeHint.
  ///
  /// In en, this message translates to:
  /// **'0000 006D 0022 0002 …'**
  String get irCodeHint;

  /// No description provided for @irCodeAdd.
  ///
  /// In en, this message translates to:
  /// **'Check and add'**
  String get irCodeAdd;

  /// No description provided for @irCodeRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get irCodeRemove;

  /// No description provided for @irCodeSendable.
  ///
  /// In en, this message translates to:
  /// **'Can be sent from this phone'**
  String get irCodeSendable;

  /// No description provided for @irCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Group {number} of this code isn\'t right. Nothing was added.'**
  String irCodeInvalid(int number);

  /// No description provided for @irCodeUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This kind of number code isn\'t supported. Nothing was added.'**
  String get irCodeUnsupported;

  /// No description provided for @irCodesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No codes added yet.'**
  String get irCodesEmpty;

  /// No description provided for @irCodesName.
  ///
  /// In en, this message translates to:
  /// **'Name for these codes'**
  String get irCodesName;

  /// No description provided for @irCodesDefaultName.
  ///
  /// In en, this message translates to:
  /// **'My codes'**
  String get irCodesDefaultName;

  /// No description provided for @irCodesSource.
  ///
  /// In en, this message translates to:
  /// **'Source (optional)'**
  String get irCodesSource;

  /// No description provided for @irCodesSourceHint.
  ///
  /// In en, this message translates to:
  /// **'Entered by me'**
  String get irCodesSourceHint;

  /// No description provided for @irCodesLicence.
  ///
  /// In en, this message translates to:
  /// **'Licence (optional)'**
  String get irCodesLicence;

  /// No description provided for @irCodesSave.
  ///
  /// In en, this message translates to:
  /// **'Save codes'**
  String get irCodesSave;

  /// No description provided for @irCodesInvalidKey.
  ///
  /// In en, this message translates to:
  /// **'Code {number} has a problem. Nothing was saved.'**
  String irCodesInvalidKey(int number);

  /// No description provided for @failureNotApproved.
  ///
  /// In en, this message translates to:
  /// **'The device didn\'t accept this phone. Accept the prompt on the device within a minute, then try again.'**
  String get failureNotApproved;

  /// No description provided for @failureProtocolError.
  ///
  /// In en, this message translates to:
  /// **'The device answered in a way the app doesn\'t understand, so the connection was closed.'**
  String get failureProtocolError;

  /// No description provided for @failurePairWithCode.
  ///
  /// In en, this message translates to:
  /// **'This device asks for pairing with a six-digit code, which the app can\'t do yet.'**
  String get failurePairWithCode;

  /// No description provided for @failureUnsupportedCharacter.
  ///
  /// In en, this message translates to:
  /// **'The device can\'t receive some of this text this way. Use plain letters, digits and punctuation, without \' or %.'**
  String get failureUnsupportedCharacter;

  /// No description provided for @failureDebuggingOff.
  ///
  /// In en, this message translates to:
  /// **'Network debugging is turned off on the device.'**
  String get failureDebuggingOff;

  /// No description provided for @compatStepTurnOnDebugging.
  ///
  /// In en, this message translates to:
  /// **'Turn on developer options and network debugging on the device'**
  String get compatStepTurnOnDebugging;

  /// No description provided for @compatStepAcceptOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Accept this phone on the device when it asks'**
  String get compatStepAcceptOnDevice;

  /// No description provided for @compatGapOlderAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android 12 or older: turning on network debugging needs a computer and a cable, which the app doesn\'t cover'**
  String get compatGapOlderAndroid;

  /// No description provided for @devicesAddBridge.
  ///
  /// In en, this message translates to:
  /// **'Fire TV, Android TV or Google TV'**
  String get devicesAddBridge;

  /// No description provided for @devicesAddBridgeHint.
  ///
  /// In en, this message translates to:
  /// **'Control a streaming device through its debugging setting'**
  String get devicesAddBridgeHint;

  /// No description provided for @bridgeSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up a streaming device'**
  String get bridgeSetupTitle;

  /// No description provided for @bridgeRiskTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get bridgeRiskTitle;

  /// No description provided for @bridgeRiskDeveloper.
  ///
  /// In en, this message translates to:
  /// **'This works through a debugging setting meant for app developers.'**
  String get bridgeRiskDeveloper;

  /// No description provided for @bridgeRiskTurnOn.
  ///
  /// In en, this message translates to:
  /// **'You\'ll turn on developer options and network debugging on the device.'**
  String get bridgeRiskTurnOn;

  /// No description provided for @bridgeRiskOthers.
  ///
  /// In en, this message translates to:
  /// **'While it\'s on, other apps on the same network could also ask to connect to the device.'**
  String get bridgeRiskOthers;

  /// No description provided for @bridgeRiskPrompt.
  ///
  /// In en, this message translates to:
  /// **'The device will ask whether to trust this phone. Only accept when you started the connection here.'**
  String get bridgeRiskPrompt;

  /// No description provided for @bridgeTurnOff.
  ///
  /// In en, this message translates to:
  /// **'To stop, turn off network debugging in the device\'s developer options. You can also turn developer options off altogether.'**
  String get bridgeTurnOff;

  /// No description provided for @bridgeRiskConfirm.
  ///
  /// In en, this message translates to:
  /// **'I understand, continue'**
  String get bridgeRiskConfirm;

  /// No description provided for @bridgeStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'On the device'**
  String get bridgeStepsTitle;

  /// No description provided for @bridgeStepsFireTv.
  ///
  /// In en, this message translates to:
  /// **'Open the device\'s settings, go to the section about the device itself and open developer options. Turn on network debugging. The device\'s address is shown with its network details.'**
  String get bridgeStepsFireTv;

  /// No description provided for @bridgeStepsAndroid.
  ///
  /// In en, this message translates to:
  /// **'Turn on developer options, then network debugging or wireless debugging, and note the address it shows. If the device only offers pairing with a code, the app can\'t connect yet.'**
  String get bridgeStepsAndroid;

  /// No description provided for @bridgePortLabel.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get bridgePortLabel;

  /// No description provided for @bridgePortHint.
  ///
  /// In en, this message translates to:
  /// **'5555 unless the device shows another'**
  String get bridgePortHint;

  /// No description provided for @bridgeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add and connect'**
  String get bridgeAdd;

  /// No description provided for @bridgeAcceptTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept this phone on the device'**
  String get bridgeAcceptTitle;

  /// No description provided for @bridgeAcceptMessage.
  ///
  /// In en, this message translates to:
  /// **'Press Connect. The device will ask whether to trust this phone: accept, and choose to always trust it so it doesn\'t ask again. You have one minute.'**
  String get bridgeAcceptMessage;

  /// No description provided for @bridgeAcceptConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get bridgeAcceptConnect;

  /// No description provided for @remoteDebuggingOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Network debugging is off on the device'**
  String get remoteDebuggingOffTitle;

  /// No description provided for @remoteDebuggingOffMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn network debugging back on in the device\'s developer options, then try again.'**
  String get remoteDebuggingOffMessage;

  /// No description provided for @remoteDebuggingHelp.
  ///
  /// In en, this message translates to:
  /// **'Debugging'**
  String get remoteDebuggingHelp;

  /// No description provided for @bridgeTurnOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Turning debugging off'**
  String get bridgeTurnOffTitle;

  /// No description provided for @irFindCodes.
  ///
  /// In en, this message translates to:
  /// **'Try the app\'s code sets'**
  String get irFindCodes;

  /// No description provided for @irFindTitle.
  ///
  /// In en, this message translates to:
  /// **'What kind of device is it?'**
  String get irFindTitle;

  /// No description provided for @irFindMessage.
  ///
  /// In en, this message translates to:
  /// **'The app proposes its own code sets for that kind, one at a time. Nothing is saved until you save the device.'**
  String get irFindMessage;

  /// No description provided for @irNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No code set matched'**
  String get irNoMatchTitle;

  /// No description provided for @irNoMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'None of the app\'s code sets suits this device. Use a code file or enter number codes instead.'**
  String get irNoMatchMessage;

  /// No description provided for @irCandidateOf.
  ///
  /// In en, this message translates to:
  /// **'Code set {number} of {count}.'**
  String irCandidateOf(int number, int count);

  /// No description provided for @irCandidateUnverified.
  ///
  /// In en, this message translates to:
  /// **'Not yet confirmed on a real device.'**
  String get irCandidateUnverified;

  /// No description provided for @irCandidateTry.
  ///
  /// In en, this message translates to:
  /// **'Try {key} first.'**
  String irCandidateTry(String key);

  /// No description provided for @irNextSet.
  ///
  /// In en, this message translates to:
  /// **'Try the next set'**
  String get irNextSet;

  /// No description provided for @irTestNothingSet.
  ///
  /// In en, this message translates to:
  /// **'Point the phone straight at the device and try again, or move on to the next code set.'**
  String get irTestNothingSet;

  /// No description provided for @failureNoBundledSets.
  ///
  /// In en, this message translates to:
  /// **'The app has no code sets for this kind of device yet.'**
  String get failureNoBundledSets;

  /// No description provided for @kindTv.
  ///
  /// In en, this message translates to:
  /// **'TV'**
  String get kindTv;

  /// No description provided for @kindProjector.
  ///
  /// In en, this message translates to:
  /// **'Projector'**
  String get kindProjector;

  /// No description provided for @kindSound.
  ///
  /// In en, this message translates to:
  /// **'Sound system'**
  String get kindSound;

  /// No description provided for @kindSetTop.
  ///
  /// In en, this message translates to:
  /// **'Set-top box'**
  String get kindSetTop;

  /// No description provided for @kindMediaPlayer.
  ///
  /// In en, this message translates to:
  /// **'Media player'**
  String get kindMediaPlayer;

  /// No description provided for @controlNoDevice.
  ///
  /// In en, this message translates to:
  /// **'Open Brick Remote and use a device'**
  String get controlNoDevice;

  /// No description provided for @controlKeyMissing.
  ///
  /// In en, this message translates to:
  /// **'This device has no such key. Open the app to check.'**
  String get controlKeyMissing;

  /// No description provided for @remoteConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get remoteConnected;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
