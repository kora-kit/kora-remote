import 'package:brick_remote/features/home/data/home_providers.dart';
import 'package:brick_remote/features/home/data/memory_home_repository.dart';
import 'package:brick_remote/features/home/domain/home_failure.dart';
import 'package:brick_remote/features/home/presentation/home_screen.dart';
import 'package:brick_remote/l10n/app_localizations.dart';
import 'package:brick_remote/l10n/app_localizations_en.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsEn();

Future<void> _pump(WidgetTester tester, MemoryHomeRepository repository) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [homeRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: BrickTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeScreen(),
      ),
    ),
  );
}

void main() {
  testWidgets('an opened engine with no devices shows the empty state', (
    tester,
  ) async {
    await _pump(tester, MemoryHomeRepository());
    await tester.pumpAndSettle();
    expect(find.text(_l10n.homeEmptyTitle), findsOneWidget);
  });

  testWidgets('a locked store is explained and retry recovers', (tester) async {
    final repository = MemoryHomeRepository(failure: const HomeLocked());
    await _pump(tester, repository);
    await tester.pumpAndSettle();
    expect(find.text(_l10n.homeFailureLocked), findsOneWidget);
    expect(find.text(_l10n.homeEmptyTitle), findsNothing);
    repository.failure = null;
    await tester.tap(find.text(_l10n.homeRetry));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.homeEmptyTitle), findsOneWidget);
  });

  testWidgets('a store from a newer app version asks for an update', (
    tester,
  ) async {
    await _pump(tester, MemoryHomeRepository(failure: const HomeNewerData()));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.homeFailureNewerData), findsOneWidget);
  });
}
