import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

Future<MemoryDevicesRepository> _touchpad(
  WidgetTester tester, {
  Set<RemoteKey>? keys,
}) async {
  tester.view
    ..physicalSize = const Size(800, 2400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository =
      MemoryDevicesRepository(keys: keys ?? RemoteKey.values.toSet())
        ..devices.add(lounge)
        ..paired.add('lounge');
  await pumpApp(tester, repository);
  await tester.tap(find.text('Lounge'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.remoteModeTouchpad));
  await tester.pumpAndSettle();
  return repository;
}

Finder get _pad => find.bySemanticsLabel(l10n.remoteTouchpadLabel);

List<RemoteKey> _pressed(MemoryDevicesRepository repository) =>
    repository.pressed.map((press) => press.$2).toList();

void main() {
  testWidgets('a swipe sends exactly one press of its direction', (
    tester,
  ) async {
    final repository = await _touchpad(tester);
    await tester.drag(_pad, const Offset(-120, 10));
    await tester.pumpAndSettle();
    expect(_pressed(repository), [RemoteKey.left]);
  });

  testWidgets('a movement shorter than a swipe sends nothing', (tester) async {
    final repository = await _touchpad(tester);
    await tester.drag(_pad, const Offset(0, 20));
    await tester.pumpAndSettle();
    expect(repository.pressed, isEmpty);
    expect(repository.events, isEmpty);
  });

  testWidgets('a tap selects', (tester) async {
    final repository = await _touchpad(tester);
    await tester.tap(_pad);
    await tester.pumpAndSettle();
    expect(_pressed(repository), [RemoteKey.select]);
  });

  testWidgets('swiping and holding holds the direction until lift', (
    tester,
  ) async {
    final repository = await _touchpad(tester);
    final gesture = await tester.startGesture(tester.getCenter(_pad));
    await gesture.moveBy(const Offset(0, 40));
    await gesture.moveBy(const Offset(0, 40));
    await tester.pump(const Duration(seconds: 1));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(repository.events, ['hold down', 'release down']);
    expect(repository.pressed, isEmpty);
  });

  testWidgets('a swipe towards a key the device lacks sends nothing', (
    tester,
  ) async {
    final repository = await _touchpad(
      tester,
      keys: {RemoteKey.up, RemoteKey.down, RemoteKey.select},
    );
    await tester.drag(_pad, const Offset(120, 0));
    await tester.pumpAndSettle();
    expect(repository.pressed, isEmpty);
  });

  testWidgets('the direction keys stay reachable as buttons', (tester) async {
    final repository = await _touchpad(tester);
    await tester.tap(find.text(l10n.keyUp));
    await tester.pumpAndSettle();
    expect(_pressed(repository), [RemoteKey.up]);
  });
}
