import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kora_remote/app/result.dart';
import 'package:kora_remote/app/router.dart';
import 'package:kora_remote/features/compatibility/presentation/compat_text.dart';
import 'package:kora_remote/features/compatibility/presentation/compatibility_sheet.dart';
import 'package:kora_remote/features/devices/domain/device_failure.dart';
import 'package:kora_remote/features/devices/domain/discovery.dart';
import 'package:kora_remote/features/devices/presentation/add_device_sheet.dart';
import 'package:kora_remote/features/devices/presentation/device_failure_text.dart';
import 'package:kora_remote/features/devices/presentation/devices_controller.dart';
import 'package:kora_remote/features/devices/presentation/discovery_controller.dart';
import 'package:kora_remote/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class DiscoverySheet extends ConsumerStatefulWidget {
  const new({super.key});

  static Future<void> show(BuildContext context) async {
    final id = await KoraBottomSheet.show<String>(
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
          KoraStatusBanner(
            message: l10n.deviceFailure(failure),
            tone: KoraTone.warning,
          )
        else if (error != null)
          KoraStatusBanner(message: error, tone: KoraTone.warning),
        if (state.searching)
          KoraProgress(
            label: l10n.discoverySearching,
            cancelLabel: l10n.discoveryStop,
            onCancel: ref.read(discoveryControllerProvider.notifier).stop,
          ),
        for (final candidate in state.candidates)
          KoraListItem(
            title: candidate.name,
            below: Text(
              candidate.saved ? l10n.discoveryAlreadySaved : candidate.address,
              style: context.kora.typography.mono.copyWith(
                color: context.kora.colors.muted,
              ),
            ),
            icon: Icons.tv,
            hue: candidate.saved ? KoraHue.lagoon : KoraHue.accent,
            onTap: candidate.saved || _adding != null
                ? null
                : () => _add(candidate),
          ),
        _Summary(state: state),
        KoraButton(
          label: l10n.discoveryManual,
          variant: KoraButtonVariant.quiet,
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
          KoraEmptyState(
            icon: Icons.search_off,
            title: l10n.discoveryNoneTitle,
            message: l10n.discoveryNoneMessage,
          ),
        if (state.failure case DeviceKnownFailure(
          kind: DeviceFailureKind.localNetworkDenied,
        ))
          KoraButton(
            label: l10n.discoveryOpenSettings,
            variant: KoraButtonVariant.secondary,
            onPressed: ref
                .read(discoveryControllerProvider.notifier)
                .openSettings,
          ),
        for (final family in {
          for (final candidate in state.candidates) candidate.family,
        })
          KoraListItem(
            title: l10n.compatOpenFor(l10n.familyName(family)),
            icon: Icons.fact_check_outlined,
            onTap: () => CompatibilitySheet.show(context, family: family),
          ),
        if (state.others > 0)
          KoraListItem(title: l10n.discoveryOthers(state.others)),
        if (state.limitReached) KoraListItem(title: l10n.discoveryLimit),
        KoraButton(
          label: l10n.discoverySearchAgain,
          variant: KoraButtonVariant.secondary,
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
    final spacing = context.kora.spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KoraStatusBanner(message: l10n.discoveryPermissionWhy),
        SizedBox(height: spacing.sm),
        KoraButton(
          label: l10n.discoveryPermissionContinue,
          onPressed: ref.read(discoveryControllerProvider.notifier).allow,
        ),
      ],
    );
  }
}
