import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_remote/features/devices/domain/device_failure.dart';
import 'package:kora_remote/features/devices/presentation/device_failure_text.dart';
import 'package:kora_remote/features/devices/presentation/remote_controller.dart';
import 'package:kora_remote/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class TextSheet extends ConsumerStatefulWidget {
  const new({required this.deviceId, super.key});

  final String deviceId;

  static Future<void> show(BuildContext context, String deviceId) {
    return KoraBottomSheet.show<void>(
      context: context,
      title: AppLocalizations.of(context).textSheetTitle,
      builder: (_) => TextSheet(deviceId: deviceId),
    );
  }

  @override
  ConsumerState<TextSheet> createState() => _TextSheetState();
}

class _TextSheetState extends ConsumerState<TextSheet> {
  final _text = TextEditingController();
  DeviceFailure? _failure;
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _sending = true);
    final failure = await ref
        .read(remoteControllerProvider(widget.deviceId).notifier)
        .sendText(_text.text);
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _failure = failure;
      _sending = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.kora.spacing;
    final failure = _failure;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KoraStatusBanner(
          message: l10n.textSheetNotice,
          tone: KoraTone.warning,
          icon: Icons.lock_open,
        ),
        SizedBox(height: spacing.md),
        KoraInput(
          label: l10n.textSheetLabel,
          controller: _text,
          maxLines: 3,
          errorText: failure == null ? null : l10n.deviceFailure(failure),
        ),
        SizedBox(height: spacing.md),
        KoraButton(
          label: l10n.textSheetSend,
          loading: _sending,
          expand: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}
