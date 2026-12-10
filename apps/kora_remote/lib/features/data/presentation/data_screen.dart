import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kora_remote/app/router.dart';
import 'package:kora_remote/features/data/domain/user_data.dart';
import 'package:kora_remote/features/data/presentation/data_controller.dart';
import 'package:kora_remote/features/devices/presentation/device_failure_text.dart';
import 'package:kora_remote/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class DataScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(dataControllerProvider);
    final controller = ref.read(dataControllerProvider.notifier);
    final spacing = context.kora.spacing;
    final notice = state.notice;
    return KoraScaffold(
      title: l10n.settingsTitle,
      body: ListView(
        children: [
          if (notice != null) _Notice(notice: notice),
          SizedBox(height: spacing.sm),
          KoraListItem(
            title: l10n.dataExportTitle,
            subtitle: l10n.dataExportHint,
            icon: Icons.upload_file,
            onTap: state.busy ? null : controller.export,
          ),
          KoraListItem(
            title: l10n.dataImportTitle,
            subtitle: l10n.dataImportHint,
            icon: Icons.download,
            onTap: state.busy ? null : controller.import,
          ),
          KoraListItem(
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
      DataExported() => (l10n.dataExported, KoraTone.success),
      DataFailed(:final failure) => (
        l10n.deviceFailure(failure),
        KoraTone.danger,
      ),
      DataImportFinished(:final outcome) => switch (outcome) {
        DataImported(
          :final devicesAdded,
          :final devicesSkipped,
          :final codeSetsAdded,
        ) =>
          (
            l10n.dataImported(devicesAdded, devicesSkipped, codeSetsAdded),
            KoraTone.success,
          ),
        DataFileTooLarge() => (l10n.dataTooLarge, KoraTone.warning),
        DataFileNotReadable() => (l10n.dataNotReadable, KoraTone.warning),
        DataFileNewer(:final version, :final writer) => (
          writer.isEmpty
              ? l10n.dataNewerUnknown(version)
              : l10n.dataNewer(version, writer),
          KoraTone.warning,
        ),
        DataFileInvalid(:final field) => (
          l10n.dataInvalid(field),
          KoraTone.warning,
        ),
      },
    };
    return KoraStatusBanner(message: message, tone: tone);
  }
}
