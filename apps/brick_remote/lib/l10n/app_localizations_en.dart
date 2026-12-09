// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Brick Remote';

  @override
  String get devicesTitle => 'Remotes';

  @override
  String get devicesEmptyTitle => 'No TVs yet';

  @override
  String get devicesEmptyMessage =>
      'Add a Sony TV on your home network to control it from here.';

  @override
  String get devicesAdd => 'Add by address';

  @override
  String get devicesRetry => 'Try again';

  @override
  String get devicesRemove => 'Remove';

  @override
  String get devicesCancel => 'Cancel';

  @override
  String get addDeviceTitle => 'Add a TV';

  @override
  String get addDeviceAddressLabel => 'TV address';

  @override
  String get addDeviceAddressHint => 'For example 192.168.1.20';

  @override
  String get addDeviceNameLabel => 'Name (optional)';

  @override
  String get addDeviceSubmit => 'Add';

  @override
  String get remotePairTitle => 'Pair with this TV';

  @override
  String get remotePairMessage =>
      'In the TV\'s network settings, turn on IP control with a pre-shared key. Enter the same key here.';

  @override
  String get remotePairKeyLabel => 'Pre-shared key';

  @override
  String get remotePairSubmit => 'Pair';

  @override
  String get remoteForget => 'Forget pairing';

  @override
  String get remoteRetry => 'Try again';

  @override
  String get remoteControlDisabledTitle =>
      'Remote control is turned off on the TV';

  @override
  String get remoteControlDisabledMessage =>
      'Turn on IP control in the TV\'s network settings, then try again.';

  @override
  String get remoteAsleepTitle => 'The TV is asleep';

  @override
  String get remoteAsleepMessage => 'Turn the TV on, then try again.';

  @override
  String get remoteUnreachableTitle => 'Can\'t reach the TV';

  @override
  String get remoteUnreachableMessage =>
      'Check that the TV is on and on the same Wi-Fi network as this phone.';

  @override
  String get remoteNoKeysTitle => 'No buttons available';

  @override
  String get remoteNoKeysMessage =>
      'This TV did not list any controls Brick Remote supports.';

  @override
  String get failureLocked =>
      'Your saved TVs could not be unlocked on this device.';

  @override
  String get failureNewerData =>
      'This data was saved by a newer version of Brick Remote. Update the app to open it.';

  @override
  String get failureInvalidName => 'Use a name of 1 to 60 characters.';

  @override
  String get failureInvalidAddress =>
      'That doesn\'t look like an address. Use something like 192.168.1.20.';

  @override
  String get failureNotLocalAddress =>
      'Brick Remote only controls TVs on your home network.';

  @override
  String get failureDuplicate => 'This TV is already saved.';

  @override
  String get failureNotFound => 'This TV is no longer saved.';

  @override
  String get failureUnreachable => 'Can\'t reach a TV at that address.';

  @override
  String get failureNotIdentified =>
      'No supported TV answered at that address.';

  @override
  String get failureInvalidSecret => 'Enter the key, up to 128 characters.';

  @override
  String get failureWrongSecret => 'The TV didn\'t accept that key.';

  @override
  String get failureControlDisabled =>
      'Remote control is turned off on the TV.';

  @override
  String get failureNotPaired => 'Pair with the TV first.';

  @override
  String get failureUnsupportedKey => 'This TV doesn\'t support that button.';

  @override
  String get failureAsleep => 'The TV is asleep.';

  @override
  String get failureTimeout => 'The TV took too long to answer.';

  @override
  String get failureRejected => 'The TV refused that request.';

  @override
  String failureUnexpected(String code) {
    return 'Something went wrong ($code).';
  }

  @override
  String devicesRemoveConfirm(String name) {
    return 'Remove $name? Its pairing is forgotten too.';
  }

  @override
  String get keyPowerToggle => 'Power';

  @override
  String get keyPowerOn => 'Power on';

  @override
  String get keyPowerOff => 'Power off';

  @override
  String get keyVolumeUp => 'Volume up';

  @override
  String get keyVolumeDown => 'Volume down';

  @override
  String get keyMute => 'Mute';

  @override
  String get keyChannelUp => 'Channel up';

  @override
  String get keyChannelDown => 'Channel down';

  @override
  String get keyUp => 'Up';

  @override
  String get keyDown => 'Down';

  @override
  String get keyLeft => 'Left';

  @override
  String get keyRight => 'Right';

  @override
  String get keySelect => 'Select';

  @override
  String get keyBack => 'Back';

  @override
  String get keyHome => 'Home';

  @override
  String get keyMenu => 'Menu';

  @override
  String get keyInfo => 'Info';

  @override
  String get keyInput => 'Input';

  @override
  String get keyPlay => 'Play';

  @override
  String get keyPause => 'Pause';

  @override
  String get keyPlayPause => 'Play or pause';

  @override
  String get keyStop => 'Stop';

  @override
  String get keyRewind => 'Rewind';

  @override
  String get keyFastForward => 'Fast forward';

  @override
  String get keyPrevious => 'Previous';

  @override
  String get keyNext => 'Next';

  @override
  String keyDigit(int digit) {
    return '$digit';
  }

  @override
  String get keyRed => 'Red';

  @override
  String get keyGreen => 'Green';

  @override
  String get keyYellow => 'Yellow';

  @override
  String get keyBlue => 'Blue';

  @override
  String get keyCaptions => 'Captions';

  @override
  String get failureNoTextField => 'There\'s no text box open on the TV.';

  @override
  String get failureInvalidText => 'Enter 1 to 1,000 characters.';

  @override
  String get failureLaunchFailed => 'The TV couldn\'t open that app.';

  @override
  String get failureNotListed =>
      'That\'s no longer on the TV\'s list. Open the list again.';

  @override
  String get failureNotHeld => 'That button was already released.';

  @override
  String get remoteText => 'Type';

  @override
  String get remoteApps => 'Apps';

  @override
  String get remoteInputs => 'Inputs';

  @override
  String get textSheetTitle => 'Type on the TV';

  @override
  String get textSheetLabel => 'Text';

  @override
  String get textSheetNotice =>
      'Text is sent to the TV without encryption. Don\'t type passwords that matter.';

  @override
  String get textSheetSend => 'Send';

  @override
  String get appsSheetTitle => 'Apps on the TV';

  @override
  String get inputsSheetTitle => 'Inputs';

  @override
  String get listedEmpty => 'The TV didn\'t list anything.';

  @override
  String get appRequested => 'The TV is opening the app.';

  @override
  String get remoteWake => 'Wake TV';

  @override
  String get remoteWaking => 'Waking the TV';

  @override
  String get remoteWakeGaveUp =>
      'The TV didn\'t wake up. Check that waking over the network is turned on in the TV\'s settings.';

  @override
  String get failureNoHardwareAddress =>
      'This TV can\'t be woken from the app. Turn it on with its own remote.';

  @override
  String get devicesFind => 'Find TVs';

  @override
  String get discoveryTitle => 'TVs on this network';

  @override
  String get discoverySearching => 'Looking for TVs on this Wi-Fi network';

  @override
  String get discoveryStop => 'Stop';

  @override
  String get discoveryAlreadySaved => 'Already saved';

  @override
  String get discoveryManual => 'Add by address instead';

  @override
  String get discoveryNoneTitle => 'No TVs found';

  @override
  String get discoveryNoneMessage =>
      'Check that the TV is on and on the same Wi-Fi network as this phone, or add it by its address.';

  @override
  String get discoveryLimit =>
      'Too many devices answered. Some may be missing.';

  @override
  String get discoverySearchAgain => 'Search again';

  @override
  String get failureNoLocalNetwork =>
      'This phone isn\'t on a local network. Connect to Wi-Fi, or add the TV by its address.';

  @override
  String get failureLocalNetworkDenied =>
      'Brick Remote isn\'t allowed to search the local network. Allow it in Settings, or add the TV by its address.';

  @override
  String get failureMulticastUnavailable =>
      'Searching isn\'t available on this phone. Add the TV by its address.';

  @override
  String discoveryOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other devices found',
      one: '1 other device found',
    );
    return '$_temp0';
  }

  @override
  String get devicesInfrared => 'Infrared';

  @override
  String get devicesAddInfrared => 'Add infrared device';

  @override
  String get irSetupTitle => 'Infrared device';

  @override
  String get irChooseTitle => 'Choose a code file';

  @override
  String get irChooseMessage =>
      'Infrared devices are set up from a code file you provide in the Brick Remote code format, from number codes you enter one key at a time, or by trying the few code sets the app comes with.';

  @override
  String get irChooseFile => 'Choose file';

  @override
  String get irChooseAnother => 'Choose another file';

  @override
  String get irFileTooLarge =>
      'This file is larger than 1 MB, so it wasn\'t opened.';

  @override
  String get irFileNotReadable => 'This file isn\'t a Brick Remote code file.';

  @override
  String irFileNewer(int version) {
    return 'This file uses version $version of the code format, which is newer than this app. Update Brick Remote to use it.';
  }

  @override
  String irFileInvalidCode(int number, String field) {
    return 'Code $number in this file has a problem with \"$field\". Nothing was imported.';
  }

  @override
  String irFileInvalid(String field) {
    return 'This file has a problem with \"$field\". Nothing was imported.';
  }

  @override
  String irSendableCount(int sendable, int total) {
    return '$sendable of $total keys can be sent from this phone.';
  }

  @override
  String get irAlreadyPresent =>
      'These codes were already imported, so the saved copy is used.';

  @override
  String get irTestTitle => 'Try a key';

  @override
  String get irTestMessage =>
      'Point the phone at the device and tap a key to send it once.';

  @override
  String irTestSent(String key) {
    return '$key was sent. Infrared gets no reply, so check the device: did it respond?';
  }

  @override
  String get irTestYes => 'It responded';

  @override
  String get irTestNo => 'Nothing happened';

  @override
  String get irTestResponded => 'Good. Name the device and save it.';

  @override
  String get irTestNothing =>
      'Try another key, point the phone straight at the device, or choose another code file.';

  @override
  String get irSave => 'Save device';

  @override
  String get failureNoEmitter => 'This phone has no infrared emitter.';

  @override
  String get failureNoSendableCodes =>
      'This phone can\'t send any of the codes in this file.';

  @override
  String get failureCarrierOutOfRange =>
      'This phone\'s emitter can\'t send this code\'s frequency.';

  @override
  String get failurePatternTooLong => 'This code is too long to send.';

  @override
  String get failureUnsupportedProtocol =>
      'This kind of code isn\'t supported yet.';

  @override
  String get failureEmitterUnavailable =>
      'The infrared emitter isn\'t available right now.';

  @override
  String get failureTransmitFailed =>
      'The phone couldn\'t send the infrared signal.';

  @override
  String get devicesAddMenu => 'Add device';

  @override
  String get devicesAddAddressHint =>
      'For a TV on this Wi-Fi network, by its IP address or name';

  @override
  String get devicesAddInfraredHint =>
      'For a device with an infrared remote, from a code file';

  @override
  String get discoveryPermissionWhy =>
      'To find TVs, Brick Remote needs to look for devices on this Wi-Fi network. It only talks to devices at home, never to the internet. Android will ask you to allow this.';

  @override
  String get discoveryPermissionContinue => 'Continue';

  @override
  String get discoveryOpenSettings => 'Open settings';

  @override
  String get remoteModeButtons => 'Buttons';

  @override
  String get remoteModeTouchpad => 'Touchpad';

  @override
  String get remoteTouchpadLabel => 'Touchpad. Swipe to move, tap to select.';

  @override
  String get remoteTouchpadHint =>
      'Swipe to move. Tap to select. Swipe and hold to keep moving.';

  @override
  String get failureInvalidLayout =>
      'This arrangement could not be saved. Try resetting it.';

  @override
  String get layoutTitle => 'Arrange keys';

  @override
  String get layoutEdit => 'Arrange keys';

  @override
  String get layoutBaseFull => 'Full';

  @override
  String get layoutBaseCompact => 'Compact';

  @override
  String get layoutBaseMedia => 'Media';

  @override
  String get layoutShown => 'Shown keys';

  @override
  String get layoutShownHint => 'Tap to move or hide';

  @override
  String get layoutHidden => 'Hidden keys';

  @override
  String get layoutHiddenHint => 'Tap to show';

  @override
  String get layoutMoveUp => 'Move earlier';

  @override
  String get layoutMoveDown => 'Move later';

  @override
  String get layoutHide => 'Hide';

  @override
  String get layoutReset => 'Reset';

  @override
  String get compatTitle => 'What will work';

  @override
  String get compatOpen => 'Check what will work';

  @override
  String compatOpenFor(String family) {
    return 'What works with $family';
  }

  @override
  String get compatIntro =>
      'Pick the kind of device. Nothing is sent anywhere; the answer comes from this app.';

  @override
  String get compatLoading => 'Looking it up';

  @override
  String get compatSupported => 'Supported';

  @override
  String get compatNotYet => 'Not supported yet';

  @override
  String get compatChooseAnother => 'Choose another device';

  @override
  String get compatWorks => 'What works';

  @override
  String get compatBefore => 'Before you start, on the device';

  @override
  String get compatWontWork => 'What won\'t work';

  @override
  String get compatRouteNetwork => 'Works over your home Wi-Fi network.';

  @override
  String get compatRouteInfrared =>
      'Works by infrared from this phone, with a code file you import.';

  @override
  String get compatRouteNone =>
      'Brick Remote can\'t control this device from this phone yet.';

  @override
  String get compatFeatureKeys => 'Remote keys';

  @override
  String get compatFeatureText => 'Typing text';

  @override
  String get compatFeatureApps => 'Opening apps';

  @override
  String get compatFeatureInputs => 'Switching inputs';

  @override
  String get compatFeatureWake => 'Waking it from sleep';

  @override
  String get compatStepSameNetwork =>
      'Connect the device and this phone to the same Wi-Fi network';

  @override
  String get compatStepRemoteControl =>
      'Turn on remote control and IP control in the network settings';

  @override
  String get compatStepPreSharedKey =>
      'Set its sign-in to use a pre-shared key, and choose a key';

  @override
  String get compatStepRemoteStart =>
      'Turn on remote start, so it can be turned on from the phone';

  @override
  String get compatStepWakeFromNetwork =>
      'Turn on waking from the network, to wake it from sleep';

  @override
  String get compatStepImportCodeFile =>
      'Have a code file for this device ready to import';

  @override
  String get compatGapHttpsOnly => 'Models that only accept secure connections';

  @override
  String get compatGapNotYet => 'Control over the network: not supported yet';

  @override
  String get compatGapNoEmitter =>
      'Infrared: this phone has no infrared emitter';

  @override
  String get familySonyBravia => 'Sony BRAVIA';

  @override
  String get familyLgWebos => 'LG webOS';

  @override
  String get familyFireTv => 'Fire TV';

  @override
  String get familyAndroidTv => 'Android TV';

  @override
  String get familyGoogleTv => 'Google TV';

  @override
  String get familyRoku => 'Roku';

  @override
  String get familyOther => 'Not listed';

  @override
  String get settingsOpen => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get dataExportTitle => 'Export your data';

  @override
  String get dataExportHint =>
      'Saves your devices, key layouts and infrared code files to one file. Pairing keys are never included.';

  @override
  String get dataImportTitle => 'Import data';

  @override
  String get dataImportHint =>
      'Adds devices from an export file. TVs need pairing again.';

  @override
  String get dataExported => 'Your data was saved.';

  @override
  String dataImported(int devices, int skipped, int codeSets) {
    String _temp0 = intl.Intl.pluralLogic(
      devices,
      locale: localeName,
      other: '$devices devices',
      one: '1 device',
      zero: 'no devices',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped already saved',
      one: '1 already saved',
      zero: 'none already saved',
    );
    String _temp2 = intl.Intl.pluralLogic(
      codeSets,
      locale: localeName,
      other: '$codeSets new code files',
      one: '1 new code file',
      zero: 'no new code files',
    );
    return 'Added $_temp0, $_temp1, $_temp2.';
  }

  @override
  String get dataTooLarge =>
      'That file is too large to be an export from this app. Nothing was changed.';

  @override
  String get dataNotReadable =>
      'That file isn\'t an export from this app. Nothing was changed.';

  @override
  String dataNewer(int version, String writer) {
    return 'This file was written by $writer (export version $version). Update the app to import it. Nothing was changed.';
  }

  @override
  String dataNewerUnknown(int version) {
    return 'This file uses export version $version, newer than this app reads. Update the app to import it. Nothing was changed.';
  }

  @override
  String dataInvalid(String field) {
    return 'This file has a problem at $field. Nothing was changed.';
  }

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacySummary =>
      'Everything stays on this phone. Nothing is sent to us or anyone else.';

  @override
  String get privacyNetworkTitle => 'Your network';

  @override
  String get privacyNetworkBody =>
      'The app talks only to devices on your own network, to find them and send them keys. It doesn\'t use the internet.';

  @override
  String get privacyStorageTitle => 'Stored on this phone';

  @override
  String get privacyStorageBody =>
      'Your devices, pairing keys and code files are kept in an encrypted database on this phone.';

  @override
  String get privacyExportTitle => 'Exports';

  @override
  String get privacyExportBody =>
      'An export holds device names, addresses, key layouts and code files. It never holds pairing keys or a device\'s hardware address.';

  @override
  String get privacyTrackingTitle => 'No tracking';

  @override
  String get privacyTrackingBody =>
      'No analytics, ads, crash reports or accounts.';

  @override
  String get privacyPermissionsTitle => 'Permissions';

  @override
  String get privacyPermissionsBody =>
      'Local network access, asked when you first search, and the infrared emitter where the phone has one.';

  @override
  String get sleepOpen => 'Sleep timer';

  @override
  String get sleepTitle => 'Turn off after';

  @override
  String get sleepKeepOpen =>
      'Keep this remote open. The screen stays on while the timer runs. If you leave the app, the timer ends without turning anything off.';

  @override
  String sleepMinutes(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get sleepCustomLabel => 'Other time, in minutes';

  @override
  String sleepCustomHint(int min, int max) {
    return 'From $min to $max minutes';
  }

  @override
  String get sleepStartCustom => 'Start timer';

  @override
  String sleepRunning(String time) {
    return 'Turns off at $time';
  }

  @override
  String get sleepCancel => 'Cancel timer';

  @override
  String get sleepDismiss => 'OK';

  @override
  String get sleepSent => 'The sleep timer turned the device off.';

  @override
  String get sleepAlreadyOff =>
      'The sleep timer ended. The device was already off, so nothing was sent.';

  @override
  String get sleepAppClosed =>
      'The sleep timer ended without turning the device off, because the app was left or closed.';

  @override
  String sleepFailed(String reason) {
    return 'The sleep timer couldn\'t turn the device off: $reason';
  }

  @override
  String get irEnterCodes => 'Enter number codes';

  @override
  String get irCodesTitle => 'Number codes';

  @override
  String get irCodesIntroTitle => 'One code per key';

  @override
  String get irCodesIntro =>
      'Paste a number code written as groups of four hex digits, such as 0000 006D …. Each code is checked before it\'s added.';

  @override
  String irCodeKey(String key) {
    return 'Key: $key';
  }

  @override
  String get irCodeKeyTitle => 'Choose a key';

  @override
  String get irCodeLabel => 'Number code';

  @override
  String get irCodeHint => '0000 006D 0022 0002 …';

  @override
  String get irCodeAdd => 'Check and add';

  @override
  String get irCodeRemove => 'Remove';

  @override
  String get irCodeSendable => 'Can be sent from this phone';

  @override
  String irCodeInvalid(int number) {
    return 'Group $number of this code isn\'t right. Nothing was added.';
  }

  @override
  String get irCodeUnsupported =>
      'This kind of number code isn\'t supported. Nothing was added.';

  @override
  String get irCodesEmpty => 'No codes added yet.';

  @override
  String get irCodesName => 'Name for these codes';

  @override
  String get irCodesDefaultName => 'My codes';

  @override
  String get irCodesSource => 'Source (optional)';

  @override
  String get irCodesSourceHint => 'Entered by me';

  @override
  String get irCodesLicence => 'Licence (optional)';

  @override
  String get irCodesSave => 'Save codes';

  @override
  String irCodesInvalidKey(int number) {
    return 'Code $number has a problem. Nothing was saved.';
  }

  @override
  String get failureNotApproved =>
      'The device didn\'t accept this phone. Accept the prompt on the device within a minute, then try again.';

  @override
  String get failureProtocolError =>
      'The device answered in a way the app doesn\'t understand, so the connection was closed.';

  @override
  String get failurePairWithCode =>
      'This device asks for pairing with a six-digit code, which the app can\'t do yet.';

  @override
  String get failureUnsupportedCharacter =>
      'The device can\'t receive some of this text this way. Use plain letters, digits and punctuation, without \' or %.';

  @override
  String get failureDebuggingOff =>
      'Network debugging is turned off on the device.';

  @override
  String get compatStepTurnOnDebugging =>
      'Turn on developer options and network debugging on the device';

  @override
  String get compatStepAcceptOnDevice =>
      'Accept this phone on the device when it asks';

  @override
  String get compatGapOlderAndroid =>
      'Android 12 or older: turning on network debugging needs a computer and a cable, which the app doesn\'t cover';

  @override
  String get devicesAddBridge => 'Fire TV, Android TV or Google TV';

  @override
  String get devicesAddBridgeHint =>
      'Control a streaming device through its debugging setting';

  @override
  String get bridgeSetupTitle => 'Set up a streaming device';

  @override
  String get bridgeRiskTitle => 'Before you start';

  @override
  String get bridgeRiskDeveloper =>
      'This works through a debugging setting meant for app developers.';

  @override
  String get bridgeRiskTurnOn =>
      'You\'ll turn on developer options and network debugging on the device.';

  @override
  String get bridgeRiskOthers =>
      'While it\'s on, other apps on the same network could also ask to connect to the device.';

  @override
  String get bridgeRiskPrompt =>
      'The device will ask whether to trust this phone. Only accept when you started the connection here.';

  @override
  String get bridgeTurnOff =>
      'To stop, turn off network debugging in the device\'s developer options. You can also turn developer options off altogether.';

  @override
  String get bridgeRiskConfirm => 'I understand, continue';

  @override
  String get bridgeStepsTitle => 'On the device';

  @override
  String get bridgeStepsFireTv =>
      'Open the device\'s settings, go to the section about the device itself and open developer options. Turn on network debugging. The device\'s address is shown with its network details.';

  @override
  String get bridgeStepsAndroid =>
      'Turn on developer options, then network debugging or wireless debugging, and note the address it shows. If the device only offers pairing with a code, the app can\'t connect yet.';

  @override
  String get bridgePortLabel => 'Port';

  @override
  String get bridgePortHint => '5555 unless the device shows another';

  @override
  String get bridgeAdd => 'Add and connect';

  @override
  String get bridgeAcceptTitle => 'Accept this phone on the device';

  @override
  String get bridgeAcceptMessage =>
      'Press Connect. The device will ask whether to trust this phone: accept, and choose to always trust it so it doesn\'t ask again. You have one minute.';

  @override
  String get bridgeAcceptConnect => 'Connect';

  @override
  String get remoteDebuggingOffTitle =>
      'Network debugging is off on the device';

  @override
  String get remoteDebuggingOffMessage =>
      'Turn network debugging back on in the device\'s developer options, then try again.';

  @override
  String get remoteDebuggingHelp => 'Debugging';

  @override
  String get bridgeTurnOffTitle => 'Turning debugging off';

  @override
  String get irFindCodes => 'Try the app\'s code sets';

  @override
  String get irFindTitle => 'What kind of device is it?';

  @override
  String get irFindMessage =>
      'The app proposes its own code sets for that kind, one at a time. Nothing is saved until you save the device.';

  @override
  String get irNoMatchTitle => 'No code set matched';

  @override
  String get irNoMatchMessage =>
      'None of the app\'s code sets suits this device. Use a code file or enter number codes instead.';

  @override
  String irCandidateOf(int number, int count) {
    return 'Code set $number of $count.';
  }

  @override
  String get irCandidateUnverified => 'Not yet confirmed on a real device.';

  @override
  String irCandidateTry(String key) {
    return 'Try $key first.';
  }

  @override
  String get irNextSet => 'Try the next set';

  @override
  String get irTestNothingSet =>
      'Point the phone straight at the device and try again, or move on to the next code set.';

  @override
  String get failureNoBundledSets =>
      'The app has no code sets for this kind of device yet.';

  @override
  String get kindTv => 'TV';

  @override
  String get kindProjector => 'Projector';

  @override
  String get kindSound => 'Sound system';

  @override
  String get kindSetTop => 'Set-top box';

  @override
  String get kindMediaPlayer => 'Media player';

  @override
  String get controlNoDevice => 'Open Brick Remote and use a device';

  @override
  String get controlKeyMissing =>
      'This device has no such key. Open the app to check.';

  @override
  String get remoteConnected => 'Connected';
}
