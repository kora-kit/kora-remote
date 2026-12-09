import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/app/router.dart';
import 'package:brick_remote/features/compatibility/presentation/compat_text.dart';
import 'package:brick_remote/features/compatibility/presentation/compatibility_sheet.dart';
import 'package:brick_remote/features/devices/domain/device_failure.dart';
import 'package:brick_remote/features/devices/domain/discovery.dart';
import 'package:brick_remote/features/devices/presentation/add_device_sheet.dart';
import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/features/devices/presentation/devices_controller.dart';
import 'package:brick_remote/features/devices/presentation/discovery_controller.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DiscoverySheet extends ConsumerStatefulWidget {
  const new({super.key});

  static Future<void> show(BuildContext context) async {
    final id = await BrickBottomSheet.show<String>(
      context: context,
      title: AppLocalizations.of(context).discoveryTitle,
      builder: (_) => const DiscoverySheet(),
    );
    if (id != null && context.mounted) {
      await context.push(AppRoutes.remote(id));
    }
  }

  @override
  ConsumerState<DiscoverySheet> createState() => _DiscoverySheetState();
}

class _DiscoverySheetState extends ConsumerState<DiscoverySheet> {
  String? _adding;
  String? _error;

  Future<void> _add(Candidate candidate) async {
    setState(() => _adding = candidate.identity);
    final result = await ref
        .read(devicesControllerProvider.notifier)
        .add(
          address: candidate.address,
          name: candidate.name,
          stableIdentity: candidate.identity,
        );
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        Navigator.of(context).pop(value.id);
      case Err(:final failure):
        setState(() {
          _adding = null;
          _error = AppLocalizations.of(context).deviceFailure(failure);
        });
    }
  }

  Future<void> _manual() async {
    Navigator.of(context).pop();
    await AddDeviceSheet.show(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(discoveryControllerProvider);
    final failure = state.failure;
    final error = _error;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.askPermission) const _PermissionAsk(),
        if (failure != null)
          BrickStatusBanner(
            message: l10n.deviceFailure(failure),
            tone: BrickTone.warning,
          )
        else if (error != null)
          BrickStatusBanner(message: error, tone: BrickTone.warning),
        if (state.searching)
          BrickProgress(
            label: l10n.discoverySearching,
            cancelLabel: l10n.discoveryStop,
            onCancel: ref.read(discoveryControllerProvider.notifier).stop,
          ),
        for (final candidate in state.candidates)
          BrickListItem(
            title: candidate.name,
            below: Text(
              candidate.saved ? l10n.discoveryAlreadySaved : candidate.address,
              style: context.brick.typography.mono.copyWith(
                color: context.brick.colors.muted,
              ),
            ),
            icon: Icons.tv,
            hue: candidate.saved ? BrickHue.lagoon : BrickHue.accent,
            onTap: candidate.saved || _adding != null
                ? null
                : () => _add(candidate),
          ),
        _Summary(state: state),
        BrickButton(
          label: l10n.discoveryManual,
          variant: BrickButtonVariant.quiet,
          onPressed: _manual,
        ),
      ],
    );
  }
}

class _Summary extends ConsumerWidget {
  const new({required this.state});

  final DiscoveryState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (state.searching || state.askPermission) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.candidates.isEmpty && state.failure == null)
          BrickEmptyState(
            icon: Icons.search_off,
            title: l10n.discoveryNoneTitle,
            message: l10n.discoveryNoneMessage,
          ),
        if (state.failure case DeviceKnownFailure(
          kind: DeviceFailureKind.localNetworkDenied,
        ))
          BrickButton(
            label: l10n.discoveryOpenSettings,
            variant: BrickButtonVariant.secondary,
            onPressed: ref
                .read(discoveryControllerProvider.notifier)
                .openSettings,
          ),
        for (final family in {
          for (final candidate in state.candidates) candidate.family,
        })
          BrickListItem(
            title: l10n.compatOpenFor(l10n.familyName(family)),
            icon: Icons.fact_check_outlined,
            onTap: () => CompatibilitySheet.show(context, family: family),
          ),
        if (state.others > 0)
          BrickListItem(title: l10n.discoveryOthers(state.others)),
        if (state.limitReached) BrickListItem(title: l10n.discoveryLimit),
        BrickButton(
          label: l10n.discoverySearchAgain,
          variant: BrickButtonVariant.secondary,
          onPressed: () =>
              ref.read(discoveryControllerProvider.notifier).restart(),
        ),
      ],
    );
  }
}

class _PermissionAsk extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickStatusBanner(message: l10n.discoveryPermissionWhy),
        SizedBox(height: spacing.sm),
        BrickButton(
          label: l10n.discoveryPermissionContinue,
          onPressed: ref.read(discoveryControllerProvider.notifier).allow,
        ),
      ],
    );
  }
}
