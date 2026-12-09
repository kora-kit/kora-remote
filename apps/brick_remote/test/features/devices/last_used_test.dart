import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

MemoryDevicesRepository _loungeOpenedBefore() => MemoryDevicesRepository()
  ..devices.add(lounge)
  ..paired.add('lounge')
  ..lastOpened = 'lounge';

void main() {
  testWidgets('the app opens the last-used TV at launch', (tester) async {
    await pumpApp(tester, _loungeOpenedBefore());
    expect(find.text(l10n.keySelect), findsOneWidget);
  });

  testWidgets('going back from the restored TV shows the list', (tester) async {
    await pumpApp(tester, _loungeOpenedBefore());
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Lounge'), findsOneWidget);
    expect(find.text(l10n.keySelect), findsNothing);
  });

  testWidgets('with no TV opened before, the app opens the list', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MemoryDevicesRepository()
        ..devices.add(lounge)
        ..paired.add('lounge'),
    );
    expect(find.text('Lounge'), findsOneWidget);
    expect(find.text(l10n.keySelect), findsNothing);
  });
}
