import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vela/core/startup/startup_app.dart';
import 'package:vela/main.dart' as entry;

import '../onboarding_test_support.dart' show beijingProfile;

void main() {
  void locale(WidgetTester tester, String language) {
    tester.platformDispatcher.localeTestValue = Locale(language);
    tester.platformDispatcher.localesTestValue = [Locale(language)];
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  }

  void documents(WidgetTester tester, Future<String> result) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) => result,
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        null,
      );
    });
  }

  Widget ready() => const MaterialApp(home: Text('Ready'));

  testWidgets('entry renders startup while local storage is still opening', (
    tester,
  ) async {
    locale(tester, 'en');
    SharedPreferences.setMockInitialValues({});
    documents(tester, Completer<String>().future);

    entry.main();
    await tester.pump();
    await tester.pump();

    expect(find.text('Starting BeLumia…'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final language in ['en', 'zh']) {
    final loading = language == 'zh' ? '正在启动 BeLumia…' : 'Starting BeLumia…';
    final failure = language == 'zh'
        ? '暂时无法连接，请检查网络后重试。'
        : 'Couldn’t connect. Check your connection and try again.';
    final retry = language == 'zh' ? '重试' : 'Try again';

    testWidgets(
      '$language retry remains usable offline and recovers in place',
      (tester) async {
        locale(tester, language);
        final attempts = <Completer<Widget>>[];
        Future<Widget> initialize() {
          final attempt = Completer<Widget>();
          attempts.add(attempt);
          return attempt.future;
        }

        await tester.pumpWidget(StartupApp(initialize: initialize));
        await tester.pump();
        expect(find.text(loading), findsOneWidget);
        expect(attempts, hasLength(1));

        // Transient server failures use the same retry path without exposing details.
        attempts.last.completeError(
          AuthRetryableFetchException(
            message: 'internal response from a private endpoint',
            statusCode: '503',
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(failure), findsOneWidget);
        expect(find.text(retry), findsOneWidget);
        expect(find.textContaining('private endpoint'), findsNothing);
        expect(find.text('Ready'), findsNothing);

        await tester.tap(find.text(retry));
        await tester.tap(find.text(retry));
        expect(attempts, hasLength(2));
        await tester.pump();
        expect(find.text(loading), findsOneWidget);
        expect(find.text(retry), findsNothing);
        await tester.pumpWidget(StartupApp(initialize: initialize));
        await tester.pump();
        expect(attempts, hasLength(2));

        attempts.last.completeError(const SocketException('offline'));
        await tester.pumpAndSettle();
        expect(find.text(failure), findsOneWidget);
        await tester.tap(find.text(retry));
        expect(attempts, hasLength(3));
        attempts.last.complete(ready());
        await tester.pumpAndSettle();
        expect(find.text('Ready'), findsOneWidget);
        expect(find.text(failure), findsNothing);
        expect(find.text(retry), findsNothing);
        await tester.pump();
        expect(attempts, hasLength(3));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('$language startup fits dark mode and large text', (
      tester,
    ) async {
      locale(tester, language);
      tester.view.physicalSize = const Size(320, 300);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          StartupApp(
            initialize: () =>
                Future.error(TimeoutException('connection timeout')),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(failure), findsOneWidget);
        await tester.ensureVisible(find.byType(FilledButton));
        final button = find.byType(FilledButton);
        expect(tester.getSize(button).height, greaterThanOrEqualTo(52));
        expect(tester.getSemantics(button).label, retry);
        expect(
          Theme.of(tester.element(button)).colorScheme.brightness,
          Brightness.dark,
        );
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    });
  }

  testWidgets(
    'non-network failures remain diagnosable without leaking details',
    (tester) async {
      locale(tester, 'en');
      final diagnostics = <FlutterErrorDetails>[];
      final original = FlutterError.onError;
      FlutterError.onError = diagnostics.add;
      addTearDown(() => FlutterError.onError = original);
      const error = AuthException('internal service configuration');
      await tester.pumpWidget(
        StartupApp(initialize: () => Future.error(error)),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Couldn’t start BeLumia. Please try again.'),
        findsOneWidget,
      );
      expect(find.textContaining('internal service'), findsNothing);
      expect(find.textContaining('Check your connection'), findsNothing);
      expect(
        diagnostics.single.exception.toString(),
        contains('AuthException'),
      );
      expect(
        diagnostics.single.exception.toString(),
        isNot(contains(error.message)),
      );
      expect(diagnostics.single.stack, isNotNull);
      expect(find.text('Try again'), findsOneWidget);
    },
  );

  testWidgets('late initialization does not update a disposed startup screen', (
    tester,
  ) async {
    final attempt = Completer<Widget>();
    await tester.pumpWidget(StartupApp(initialize: () => attempt.future));
    await tester.pumpWidget(ready());
    attempt.complete(ready());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  for (final cachedProfile in [false, true]) {
    testWidgets('startup preserves local mode (cached=$cachedProfile)', (
      tester,
    ) async {
      locale(tester, 'en');
      SharedPreferences.setMockInitialValues({
        if (cachedProfile)
          'onboarding.profile': jsonEncode(beijingProfile().toJson()),
      });
      final directory = Directory.systemTemp.createTempSync('belumia-startup-');
      addTearDown(() => directory.deleteSync(recursive: true));
      documents(tester, Future.value(directory.path));

      await tester.pumpWidget(StartupApp(initialize: entry.initializeVelaApp));
      await tester.pumpAndSettle();

      expect(
        find.text(cachedProfile ? 'Home' : 'Your birth details'),
        findsOneWidget,
      );
      expect(find.text('Starting BeLumia…'), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('legacyCacheOwner'), isNull);
      expect(prefs.getBool('legacyCloudSynced'), isNull);
      expect(prefs.getBool('localTarotImported'), isNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
