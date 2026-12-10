import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kora_remote/app/result.dart';
import 'package:kora_remote/app/router.dart';
import 'package:kora_remote/features/compatibility/presentation/compat_text.dart';
import 'package:kora_remote/features/devices/domain/bridge_family.dart';
import 'package:kora_remote/features/devices/domain/device_failure.dart';
import 'package:kora_remote/features/devices/presentation/device_failure_text.dart';
import 'package:kora_remote/features/devices/presentation/devices_controller.dart';
import 'package:kora_remote/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class BridgeDetailsForm extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<BridgeDetailsForm> createState() => _BridgeDetailsFormState();
}

class _BridgeDetailsFormState extends ConsumerState<BridgeDetailsForm> {
  final _address = TextEditingController();
  final _port = TextEditingController(text: '${BridgeFamily.defaultPort}');
  final _name = TextEditingController();
  BridgeFamily _family = BridgeFamily.fireTv;
  DeviceFailure? _failure;
  bool _saving = false;

  @override
  void dispose() {
    _address.dispose();
    _port.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    final result = await ref
        .read(devicesControllerProvider.notifier)
        .addBridge(
          family: _family,
          address: _address.text.trim(),
          port: int.tryParse(_port.text.trim()) ?? 0,
          name: _name.text,
        );
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        context.pushReplacement(AppRoutes.remote(value.id));
      case Err(:final failure):
        setState(() {
          _failure = failure;
          _saving = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    final failure = _failure;
    return ListView(
      children: [
        KoraSegmentedChoice<BridgeFamily>(
          segments: [
            for (final family in BridgeFamily.values)
              KoraSegment(value: family, label: l10n.familyName(family.id)),
          ],
          selected: _family,
          onChanged: (family) => setState(() => _family = family),
        ),
        SizedBox(height: tokens.spacing.md),
        _Steps(family: _family),
        SizedBox(height: tokens.spacing.lg),
        KoraInput(
          label: l10n.addDeviceAddressLabel,
          hint: l10n.addDeviceAddressHint,
          controller: _address,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.next,
          errorText: failure == null ? null : l10n.deviceFailure(failure),
        ),
        SizedBox(height: tokens.spacing.md),
        KoraInput(
          label: l10n.bridgePortLabel,
          hint: l10n.bridgePortHint,
          controller: _port,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
        ),
        SizedBox(height: tokens.spacing.md),
        KoraInput(
          label: l10n.addDeviceNameLabel,
          controller: _name,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        SizedBox(height: tokens.spacing.md),
        KoraButton(
          label: l10n.bridgeAdd,
          loading: _saving,
          expand: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}

class _Steps extends StatelessWidget {
  const new({required this.family});

  final BridgeFamily family;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.bridgeStepsTitle, style: tokens.typography.title),
        SizedBox(height: tokens.spacing.sm),
        Text(switch (family) {
          BridgeFamily.fireTv => l10n.bridgeStepsFireTv,
          BridgeFamily.androidTv ||
          BridgeFamily.googleTv => l10n.bridgeStepsAndroid,
        }, style: tokens.typography.body.copyWith(color: tokens.colors.muted)),
      ],
    );
  }
}
