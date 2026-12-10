import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_remote/features/devices/domain/device_failure.dart';
import 'package:kora_remote/features/devices/presentation/device_failure_text.dart';
import 'package:kora_remote/features/devices/presentation/remote_controller.dart';
import 'package:kora_remote/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class BridgeAcceptView extends ConsumerStatefulWidget {
  const new({required this.deviceId, super.key});

  final String deviceId;

  @override
  ConsumerState<BridgeAcceptView> createState() => _BridgeAcceptViewState();
}

class _BridgeAcceptViewState extends ConsumerState<BridgeAcceptView> {
  DeviceFailure? _failure;
  bool _waiting = false;

  Future<void> _connect() async {
    setState(() => _waiting = true);
    final failure = await ref
        .read(remoteControllerProvider(widget.deviceId).notifier)
        .pair('');
    if (!mounted) return;
    setState(() {
      _failure = failure;
      _waiting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.kora;
    final failure = _failure;
    return ListView(
      children: [
        Text(l10n.bridgeAcceptTitle, style: tokens.typography.title),
        SizedBox(height: tokens.spacing.sm),
        Text(
          l10n.bridgeAcceptMessage,
          style: tokens.typography.body.copyWith(color: tokens.colors.muted),
        ),
        if (failure != null) ...[
          SizedBox(height: tokens.spacing.md),
          KoraStatusBanner(
            message: l10n.deviceFailure(failure),
            tone: KoraTone.warning,
          ),
        ],
        SizedBox(height: tokens.spacing.lg),
        KoraButton(
          label: l10n.bridgeAcceptConnect,
          loading: _waiting,
          expand: true,
          onPressed: _connect,
        ),
      ],
    );
  }
}
