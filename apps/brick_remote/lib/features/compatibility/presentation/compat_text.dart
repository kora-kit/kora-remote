import 'package:brick_remote/features/compatibility/domain/compatibility.dart';
import 'package:brick_remote/l10n/app_localizations.dart';

extension CompatText on AppLocalizations {
  String familyName(String id) => switch (id) {
    'sony-bravia' => familySonyBravia,
    'lg-webos' => familyLgWebos,
    'fire-tv' => familyFireTv,
    'android-tv' => familyAndroidTv,
    'google-tv' => familyGoogleTv,
    'roku' => familyRoku,
    DeviceFamily.other => familyOther,
    _ => id,
  };

  String compatRoute(CompatRoute route) => switch (route) {
    CompatRoute.network => compatRouteNetwork,
    CompatRoute.infrared => compatRouteInfrared,
    CompatRoute.none => compatRouteNone,
  };

  String compatFeature(CompatFeature feature) => switch (feature) {
    CompatFeature.keys => compatFeatureKeys,
    CompatFeature.text => compatFeatureText,
    CompatFeature.apps => compatFeatureApps,
    CompatFeature.inputs => compatFeatureInputs,
    CompatFeature.wake => compatFeatureWake,
  };

  String compatStep(CompatStep step) => switch (step) {
    CompatStep.sameNetwork => compatStepSameNetwork,
    CompatStep.turnOnRemoteControl => compatStepRemoteControl,
    CompatStep.usePreSharedKey => compatStepPreSharedKey,
    CompatStep.turnOnRemoteStart => compatStepRemoteStart,
    CompatStep.turnOnWakeFromNetwork => compatStepWakeFromNetwork,
    CompatStep.importCodeFile => compatStepImportCodeFile,
    CompatStep.turnOnDebugging => compatStepTurnOnDebugging,
    CompatStep.acceptOnDevice => compatStepAcceptOnDevice,
  };

  String compatGap(CompatGap gap) => switch (gap) {
    CompatGap.keys => compatFeatureKeys,
    CompatGap.text => compatFeatureText,
    CompatGap.apps => compatFeatureApps,
    CompatGap.inputs => compatFeatureInputs,
    CompatGap.wake => compatFeatureWake,
    CompatGap.httpsOnlyModels => compatGapHttpsOnly,
    CompatGap.notYetSupported => compatGapNotYet,
    CompatGap.noEmitter => compatGapNoEmitter,
    CompatGap.olderAndroidNeedsComputer => compatGapOlderAndroid,
  };
}
