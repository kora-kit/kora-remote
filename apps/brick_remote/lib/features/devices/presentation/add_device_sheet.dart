import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/app/router.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/features/devices/presentation/devices_controller.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AddDeviceSheet extends ConsumerStatefulWidget {
  const new({super.key});

  static Future<void> show(BuildContext context) async {
    final id = await BrickBottomSheet.show<String>(
      context: context,
      title: AppLocalizations.of(context).addDeviceTitle,
      builder: (_) => const AddDeviceSheet(),
    );
    if (id != null && context.mounted) {
      await context.push(AppRoutes.remote(id));
    }
  }

  @override
  ConsumerState<AddDeviceSheet> createState() => _AddDeviceSheetState();
}

class _AddDeviceSheetState extends ConsumerState<AddDeviceSheet> {
  final _address = TextEditingController();
  final _name = TextEditingController();
  DeviceFailure? _failure;
  bool _saving = false;

  @override
  void dispose() {
    _address.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    final result = await ref
        .read(devicesControllerProvider.notifier)
        .add(address: _address.text, name: _name.text);
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        Navigator.of(context).pop(value.id);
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
    final spacing = context.brick.spacing;
    final failure = _failure;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickInput(
          label: l10n.addDeviceAddressLabel,
          hint: l10n.addDeviceAddressHint,
          controller: _address,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.next,
          errorText: failure == null ? null : l10n.deviceFailure(failure),
        ),
        SizedBox(height: spacing.md),
        BrickInput(
          label: l10n.addDeviceNameLabel,
          controller: _name,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        SizedBox(height: spacing.md),
        BrickButton(
          label: l10n.addDeviceSubmit,
          loading: _saving,
          expand: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}
