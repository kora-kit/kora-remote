import 'package:brick_remote/app/router.dart';
import 'package:brick_remote/features/data/domain/user_data.dart';
import 'package:brick_remote/features/data/presentation/data_controller.dart';
import 'package:brick_remote/features/devices/presentation/device_failure_text.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DataScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(dataControllerProvider);
    final controller = ref.read(dataControllerProvider.notifier);
    final spacing = context.brick.spacing;
    final notice = state.notice;
    return BrickScaffold(
      title: l10n.settingsTitle,
      body: ListView(
        children: [
          if (notice != null) _Notice(notice: notice),
          SizedBox(height: spacing.sm),
          BrickListItem(
            title: l10n.dataExportTitle,
            subtitle: l10n.dataExportHint,
            icon: Icons.upload_file,
            onTap: state.busy ? null : controller.export,
          ),
          BrickListItem(
            title: l10n.dataImportTitle,
            subtitle: l10n.dataImportHint,
            icon: Icons.download,
            onTap: state.busy ? null : controller.import,
          ),
          BrickListItem(
            title: l10n.privacyTitle,
            icon: Icons.privacy_tip_outlined,
            onTap: () => context.push(AppRoutes.privacy),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const new({required this.notice});

  final DataNotice notice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (message, tone) = switch (notice) {
      DataExported() => (l10n.dataExported, BrickTone.success),
      DataFailed(:final failure) => (
        l10n.deviceFailure(failure),
        BrickTone.danger,
      ),
      DataImportFinished(:final outcome) => switch (outcome) {
        DataImported(
          :final devicesAdded,
          :final devicesSkipped,
          :final codeSetsAdded,
        ) =>
          (
            l10n.dataImported(devicesAdded, devicesSkipped, codeSetsAdded),
            BrickTone.success,
          ),
        DataFileTooLarge() => (l10n.dataTooLarge, BrickTone.warning),
        DataFileNotReadable() => (l10n.dataNotReadable, BrickTone.warning),
        DataFileNewer(:final version, :final writer) => (
          writer.isEmpty
              ? l10n.dataNewerUnknown(version)
              : l10n.dataNewer(version, writer),
          BrickTone.warning,
        ),
        DataFileInvalid(:final field) => (
          l10n.dataInvalid(field),
          BrickTone.warning,
        ),
      },
    };
    return BrickStatusBanner(message: message, tone: tone);
  }
}
