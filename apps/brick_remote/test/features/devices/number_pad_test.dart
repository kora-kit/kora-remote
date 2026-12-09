import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

Future<MemoryDevicesRepository> _open(
  WidgetTester tester,
  Set<RemoteKey> keys,
) async {
  tester.view
    ..physicalSize = const Size(800, 2400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = MemoryDevicesRepository(keys: keys)
    ..devices.add(lounge)
    ..paired.add('lounge');
  await pumpApp(tester, repository);
  await tester.tap(find.text('Lounge'));
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets('digits are sent one press each, in the order tapped', (
    tester,
  ) async {
    final repository = await _open(tester, RemoteKey.values.toSet());
    for (final digit in ['4', '0', '2']) {
      await tester.tap(find.text(digit));
      await tester.pumpAndSettle();
    }
    expect(repository.pressed.map((press) => press.$2), [
      RemoteKey.digit4,
      RemoteKey.digit0,
      RemoteKey.digit2,
    ]);
  });

  testWidgets('channel keys sit with the number pad', (tester) async {
    await _open(tester, RemoteKey.values.toSet());
    final zero = tester.getCenter(find.text('0'));
    final up = tester.getCenter(find.text(l10n.keyChannelUp));
    final down = tester.getCenter(find.text(l10n.keyChannelDown));
    expect(up.dy, zero.dy);
    expect(down.dy, zero.dy);
    expect(down.dx < zero.dx && zero.dx < up.dx, isTrue);
  });

  testWidgets('a device without digits shows no number pad', (tester) async {
    await _open(tester, {RemoteKey.select, RemoteKey.channelUp});
    expect(find.text('0'), findsNothing);
    expect(find.text(l10n.keyChannelUp), findsOneWidget);
  });
}
