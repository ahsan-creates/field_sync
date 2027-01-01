import 'dart:io';

import 'package:field_sync/app/router.dart';
import 'package:field_sync/core/theme/app_theme.dart';
import 'package:field_sync/shared/application/location_provider.dart';
import 'package:field_sync/shared/application/photo_providers.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_location_service.dart';
import '../support/fake_photo_store.dart';
import '../support/fake_server.dart';
import '../support/server_overrides.dart';
import '../support/test_database.dart';

/// The app's own font. The test font draws every letter as a square, which
/// would report overflows no phone would show.
Future<void> loadFonts() async {
  final font = FontLoader('Outfit');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    font.addFont(rootBundle.load('assets/fonts/Outfit-$weight.ttf'));
  }
  await font.load();
}

void main() {
  late GoRouter router;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
  });

  Future<void> open(
    WidgetTester tester,
    String location, {
    bool signedIn = true,
    Size size = const Size(400, 1600),
    double textScale = 1,
    ThemeMode theme = ThemeMode.light,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...serverOverrides(
            FakeServer(),
            signedIn ? signedInStore() : FakeSessionStore(),
          ),
          appDatabaseProvider.overrideWithValue(testDatabase()),
          photoStoreProvider.overrideWithValue(FakePhotoStore()),
          locationServiceProvider.overrideWithValue(FakeLocationService()),
        ],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: theme,
            routerConfig: router = ref.watch(routerProvider),
          ),
        ),
      ),
    );
    await settle(tester);
    if (signedIn && location != '/') {
      router.push(location);
      await settle(tester);
    }
  }

  final screens = {
    'sign-in': '/sign-in',
    'dashboard': '/',
    'history': '/history',
    'outbox': '/outbox',
    'settings': '/settings',
    'new observation': '/new-observation',
    'observation': '/observations/o1',
    'edit observation': '/observations/o1/edit',
  };

  final popups = {
    'project picker': ('/', 'Switch'),
    'retention dialog': ('/settings', 'Data Retention'),
    'theme dialog': ('/settings', 'Theme'),
  };

  for (final MapEntry(key: name, value: (location, opener)) in popups.entries) {
    testWidgets('$name: fits a small phone with large text', (tester) async {
      await open(tester, location, size: const Size(360, 700), textScale: 2);
      await tester.scrollUntilVisible(
        find.text(opener),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(opener));
      await settle(tester);

      expect(tester.takeException(), isNull);
    });
  }

  for (final MapEntry(key: name, value: location) in screens.entries) {
    final signedIn = name != 'sign-in';

    for (final theme in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('$name, ${theme.name}: labels, touch targets and contrast', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await open(tester, location, signedIn: signedIn, theme: theme);

        final problems = <String>[];
        for (final guideline in [
          androidTapTargetGuideline,
          labeledTapTargetGuideline,
          // Samples drawn pixels, and on Linux reads thin near-black text as
          // gray. contrast_test.dart checks the color values everywhere.
          if (Platform.isMacOS) textContrastGuideline,
        ]) {
          final result = await guideline.evaluate(tester);
          if (!result.passed) problems.add(result.reason!);
        }

        expect(problems.join('\n'), isEmpty);
        semantics.dispose();
      });
    }

    testWidgets('$name: fits a small phone with large text', (tester) async {
      await open(
        tester,
        location,
        signedIn: signedIn,
        size: const Size(360, 700),
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
    });
  }
}

/// Lets the database and the server answer.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
