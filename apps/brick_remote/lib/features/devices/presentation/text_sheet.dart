import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/features/devices/presentation/remote_controller.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class TextSheet extends ConsumerStatefulWidget {
  const new({required this.deviceId, super.key});

  final String deviceId;

  static Future<void> show(BuildContext context, String deviceId) {
    return BrickBottomSheet.show<void>(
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
    final spacing = context.brick.spacing;
    final failure = _failure;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickStatusBanner(
          message: l10n.textSheetNotice,
          tone: BrickTone.warning,
          icon: Icons.lock_open,
        ),
        SizedBox(height: spacing.md),
        BrickInput(
          label: l10n.textSheetLabel,
          controller: _text,
          maxLines: 3,
          errorText: failure == null ? null : l10n.deviceFailure(failure),
        ),
        SizedBox(height: spacing.md),
        BrickButton(
          label: l10n.textSheetSend,
          loading: _sending,
          expand: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}
