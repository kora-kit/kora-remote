import 'package:brick_remote/app/result.dart';
import 'package:brick_remote/features/home/domain/engine_status.dart';
import 'package:brick_remote/features/home/domain/home_failure.dart';
import 'package:brick_remote/features/home/presentation/home_controller.dart';
import 'package:brick_remote/features/home/presentation/home_failure_text.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(homeControllerProvider);
    return BrickScaffold(
      title: l10n.homeTitle,
      body: BrickAsyncView<EngineStatus>(
        state: _loadState(status),
        data: (_, _) => const _NoRemotes(),
        empty: (_) => const _NoRemotes(),
        error: (_, failure) => _HomeError(failure: failure),
      ),
    );
  }
}

class _NoRemotes extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BrickEmptyState(
      icon: Icons.settings_remote_outlined,
      title: l10n.homeEmptyTitle,
      message: l10n.homeEmptyMessage,
    );
  }
}

class _HomeError extends ConsumerWidget {
  const new({required this.failure});

  final Object failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final failure = this.failure;
    return BrickEmptyState(
      icon: Icons.error_outline,
      title: l10n.homeFailure(
        failure is HomeFailure ? failure : const HomeUnexpected('app'),
      ),
      action: BrickButton(
        label: l10n.homeRetry,
        variant: BrickButtonVariant.secondary,
        onPressed: () => ref.read(homeControllerProvider.notifier).reload(),
      ),
    );
  }
}

BrickLoadState<EngineStatus> _loadState(
  AsyncValue<Result<EngineStatus, HomeFailure>> status,
) {
  return switch (status) {
    AsyncData(value: Ok(:final value)) => BrickLoaded(value),
    AsyncData(value: Err(:final failure)) => BrickLoadFailed(failure),
    AsyncError() => const BrickLoadFailed(HomeUnexpected('app.unexpected')),
    AsyncLoading() => const BrickLoading(),
  };
}
