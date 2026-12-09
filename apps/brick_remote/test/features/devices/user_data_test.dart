import 'dart:convert';
import 'dart:typed_data';

import 'package:brick_remote/features/data/data/memory_user_data_repository.dart';
import 'package:brick_remote/features/data/domain/user_data.dart';
import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.text(l10n.settingsOpen));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('export saves the engine file under the export name', (
    tester,
  ) async {
    final files = MemoryDataFileStore();
    final data = MemoryUserDataRepository()
      ..exported = Uint8List.fromList(utf8.encode('{"devices":[]}'));
    await pumpApp(
      tester,
      MemoryDevicesRepository(),
      userData: data,
      dataFiles: files,
    );
    await openSettings(tester);
    await tester.tap(find.text(l10n.dataExportTitle));
    await tester.pumpAndSettle();
    expect(files.saved.single.$1, exportFileName);
    expect(files.saved.single.$2, data.exported);
    expect(find.text(l10n.dataExported), findsOneWidget);
  });

  testWidgets('a cancelled save says nothing was saved', (tester) async {
    await pumpApp(
      tester,
      MemoryDevicesRepository(),
      dataFiles: MemoryDataFileStore()..saves = false,
    );
    await openSettings(tester);
    await tester.tap(find.text(l10n.dataExportTitle));
    await tester.pumpAndSettle();
    expect(find.text(l10n.dataExported), findsNothing);
  });

  testWidgets('an import reports what it added', (tester) async {
    final bytes = Uint8List.fromList(utf8.encode('{}'));
    final data = MemoryUserDataRepository()
      ..outcome = const DataImported(
        devicesAdded: 2,
        devicesSkipped: 1,
        codeSetsAdded: 1,
      );
    await pumpApp(
      tester,
      MemoryDevicesRepository(),
      userData: data,
      dataFiles: MemoryDataFileStore()..next = DataPicked(bytes),
    );
    await openSettings(tester);
    await tester.tap(find.text(l10n.dataImportTitle));
    await tester.pumpAndSettle();
    expect(data.imported.single, bytes);
    expect(find.text(l10n.dataImported(2, 1, 1)), findsOneWidget);
  });

  testWidgets('a newer file is refused naming the app that wrote it', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MemoryDevicesRepository(),
      userData: MemoryUserDataRepository()
        ..outcome = const DataFileNewer(version: 2, writer: 'brick-remote 9'),
      dataFiles: MemoryDataFileStore()
        ..next = DataPicked(Uint8List.fromList(utf8.encode('{}'))),
    );
    await openSettings(tester);
    await tester.tap(find.text(l10n.dataImportTitle));
    await tester.pumpAndSettle();
    expect(find.text(l10n.dataNewer(2, 'brick-remote 9')), findsOneWidget);
  });

  testWidgets('a file too large to be an export is never read by the engine', (
    tester,
  ) async {
    final data = MemoryUserDataRepository();
    await pumpApp(
      tester,
      MemoryDevicesRepository(),
      userData: data,
      dataFiles: MemoryDataFileStore()..next = const DataPickTooLarge(),
    );
    await openSettings(tester);
    await tester.tap(find.text(l10n.dataImportTitle));
    await tester.pumpAndSettle();
    expect(data.imported, isEmpty);
    expect(find.text(l10n.dataTooLarge), findsOneWidget);
  });

  testWidgets('the privacy screen is reachable from settings', (tester) async {
    await pumpApp(tester, MemoryDevicesRepository());
    await openSettings(tester);
    await tester.tap(find.text(l10n.privacyTitle));
    await tester.pumpAndSettle();
    expect(find.text(l10n.privacySummary), findsOneWidget);
  });
}
