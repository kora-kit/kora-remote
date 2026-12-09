import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/presentation/bridge_accept_view.dart';
import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/features/devices/presentation/remote_controller.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class PairingForm extends StatelessWidget {
  const new({required this.deviceId, required this.onDevice, super.key});

  final String deviceId;
  final bool onDevice;

  @override
  Widget build(BuildContext context) => onDevice
      ? BridgeAcceptView(deviceId: deviceId)
      : _KeyForm(deviceId: deviceId);
}

class _KeyForm extends ConsumerStatefulWidget {
  const new({required this.deviceId});

  final String deviceId;

  @override
  ConsumerState<_KeyForm> createState() => _KeyFormState();
}

class _KeyFormState extends ConsumerState<_KeyForm> {
  final _secret = TextEditingController();
  DeviceFailure? _failure;
  bool _pairing = false;

  @override
  void dispose() {
    _secret.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _pairing = true);
    final failure = await ref
        .read(remoteControllerProvider(widget.deviceId).notifier)
        .pair(_secret.text);
    if (!mounted) return;
    setState(() {
      _failure = failure;
      _pairing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.brick;
    final failure = _failure;
    return ListView(
      children: [
        Text(l10n.remotePairTitle, style: tokens.typography.title),
        SizedBox(height: tokens.spacing.sm),
        Text(
          l10n.remotePairMessage,
          style: tokens.typography.body.copyWith(color: tokens.colors.muted),
        ),
        SizedBox(height: tokens.spacing.lg),
        BrickInput(
          label: l10n.remotePairKeyLabel,
          controller: _secret,
          obscureText: true,
          textInputAction: TextInputAction.done,
          errorText: failure == null ? null : l10n.deviceFailure(failure),
          onSubmitted: (_) => _submit(),
        ),
        SizedBox(height: tokens.spacing.md),
        BrickButton(
          label: l10n.remotePairSubmit,
          loading: _pairing,
          expand: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}
