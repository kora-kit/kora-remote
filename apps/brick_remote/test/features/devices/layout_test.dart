import 'package:brick_remote/features/devices/data/memory_devices_repository.dart';
import 'package:brick_remote/features/devices/data/memory_layout_repository.dart';
import 'package:brick_remote/features/devices/domain/key_layout.dart';
import 'package:brick_remote/features/devices/domain/remote_key.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

Future<MemoryLayoutRepository> _arrange(
  WidgetTester tester, {
  Set<RemoteKey>? keys,
}) async {
  tester.view
    ..physicalSize = const Size(800, 3000)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final layouts = MemoryLayoutRepository();
  final repository =
      MemoryDevicesRepository(keys: keys ?? RemoteKey.values.toSet())
        ..devices.add(lounge)
        ..paired.add('lounge');
  await pumpApp(tester, repository, layouts: layouts);
  await tester.tap(find.text('Lounge'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.layoutEdit));
  await tester.pumpAndSettle();
  return layouts;
}

Future<void> _back(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}

Future<void> _act(WidgetTester tester, String key, String action) async {
  await tester.tap(find.text(key));
  await tester.pumpAndSettle();
  await tester.tap(find.text(action));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a hidden key leaves the remote and can be shown again', (
    tester,
  ) async {
    await _arrange(tester);
    await _act(tester, l10n.keyMute, l10n.layoutHide);
    await _back(tester);
    expect(find.text(l10n.keyMute), findsNothing);
    await tester.tap(find.text(l10n.layoutEdit));
    await tester.pumpAndSettle();
    expect(find.text(l10n.layoutHidden), findsOneWidget);
    await tester.tap(find.text(l10n.keyMute));
    await tester.pumpAndSettle();
    await _back(tester);
    expect(find.text(l10n.keyMute), findsOneWidget);
  });

  testWidgets('moving a key later changes its place on the remote', (
    tester,
  ) async {
    await _arrange(tester);
    await _act(tester, l10n.keyVolumeDown, l10n.layoutMoveDown);
    await _back(tester);
    final down = tester.getCenter(find.text(l10n.keyVolumeDown)).dx;
    final mute = tester.getCenter(find.text(l10n.keyMute)).dx;
    expect(mute < down, isTrue);
  });

  testWidgets('the compact layout drops colour keys until reset', (
    tester,
  ) async {
    final layouts = await _arrange(tester);
    await tester.tap(find.text(l10n.layoutBaseCompact));
    await tester.pumpAndSettle();
    expect(layouts.layouts['lounge']?.base, LayoutBase.compact);
    await _back(tester);
    expect(find.text(l10n.keyRed), findsNothing);
    expect(find.text(l10n.keyVolumeUp), findsOneWidget);
    await tester.tap(find.text(l10n.layoutEdit));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.layoutReset));
    await tester.pumpAndSettle();
    await _back(tester);
    expect(find.text(l10n.keyRed), findsOneWidget);
  });

  testWidgets('only keys the device supports can be arranged', (tester) async {
    await _arrange(tester, keys: {RemoteKey.select, RemoteKey.mute});
    expect(find.text(l10n.keyMute), findsOneWidget);
    expect(find.text(l10n.keyRed), findsNothing);
    expect(find.text(l10n.layoutHidden), findsNothing);
  });
}
