import 'package:dco_mobile/core/config/app_config.dart';
import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/router/app_drawer.dart';
import 'package:dco_mobile/core/storage/memory_token_store.dart';
import 'package:dco_mobile/core/theme/dco_theme.dart';
import 'package:dco_mobile/features/settings/domain/entities/mobile_release.dart';
import 'package:dco_mobile/features/settings/mobile_release_providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Driver mode hides the personal-only Sharing & Fleet entries
/// (Shared with Me / Join with code) in the drawer, matching
/// `GarageHomeScreen`'s `personal` gate.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  final db = AppDatabase(NativeDatabase.memory());
  tearDownAll(db.close);

  Future<void> pumpDrawer(
    WidgetTester tester, {
    required bool driver,
    MobileRelease? release,
    Locale locale = const Locale('en'),
    Brightness brightness = Brightness.dark,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPackageInfoProvider.overrideWith(
            (ref) async => PackageInfo(
              appName: 'AutoX',
              packageName: 'com.dco.dco_mobile',
              version: '1.9.0',
              buildNumber: '12',
            ),
          ),
          mobileReleaseProvider.overrideWith((ref) => Stream.value(release)),
          appConfigProvider.overrideWithValue(
            const AppConfig(
              apiBaseUrl: 'http://localhost:8080/v1',
              jwtOwnerAud: 'dco-owner',
              mockAuth: true,
              analyticsEnabled: false,
            ),
          ),
          tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
          appDatabaseProvider.overrideWithValue(db),
          driverOrganizationIdProvider.overrideWithValue(driver ? 'org' : null),
        ],
        child: MaterialApp(
          theme: buildDcoTheme(brightness),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          home: const Scaffold(body: SizedBox(), drawer: AppDrawer()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (platform, url, build, visible, label) in [
    (ReleasePlatform.android, null, 13, true, 'Update'),
    (ReleasePlatform.android, null, 12, false, 'Update'),
    (ReleasePlatform.ios, null, 13, false, 'အပ်ဒိတ်လုပ်ရန်'),
    (
      ReleasePlatform.ios,
      'https://apps.apple.com/app/id123',
      13,
      true,
      'အပ်ဒိတ်လုပ်ရန်',
    ),
  ]) {
    testWidgets('Drawer $platform build $build shows update: $visible', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final ios = platform == ReleasePlatform.ios;
      await pumpDrawer(
        tester,
        driver: ios,
        locale: Locale(ios ? 'my' : 'en'),
        brightness: ios ? Brightness.dark : Brightness.light,
        release: MobileRelease.parse(platform, {
          'platform': platform.name,
          'version': '1.9.0',
          'build_number': build,
          'app_store_url': url,
        }),
      );
      tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
      await tester.pumpAndSettle();
      expect(find.text('AutoX v1.9.0'), findsOneWidget);
      expect(find.text(label), visible ? findsOneWidget : findsNothing);
      if (visible) {
        MethodCall? launched;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/url_launcher'),
          (call) async {
            launched = call;
            return true;
          },
        );
        await tester.tap(find.text(label));
        await tester.pump();
        expect(launched?.method, 'launch');
        expect(
          launched?.arguments['url'],
          ios ? url : 'https://play.google.com/store/apps/details?id=com.dco.dco_mobile',
        );
        expect(launched?.arguments['useWebView'], false);
        expect(launched?.arguments['useSafariVC'], false);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Driver mode hides Shared with Me and Join with code', (
    tester,
  ) async {
    await pumpDrawer(tester, driver: true);
    tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
    await tester.pumpAndSettle();

    expect(find.text('Stats Report'), findsOneWidget);
    expect(find.text('Expense Stats'), findsNothing);
    expect(find.text('Maintenance Stats'), findsNothing);
    expect(find.text('Refuel Stats'), findsNothing);
    expect(find.text('Shared with Me'), findsNothing);
    expect(find.text('Additional'), findsNothing);
    expect(find.byIcon(Icons.qr_code_scanner), findsNothing);
    expect(find.byIcon(Icons.people_outline), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Personal mode keeps Shared with Me without a separate Join entry',
    (tester) async {
      await pumpDrawer(tester, driver: false);
      tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
      await tester.pumpAndSettle();

      expect(find.text('Shared with Me'), findsOneWidget);
      expect(find.text('Parts'), findsNothing);
      expect(find.byIcon(Icons.qr_code_scanner), findsNothing);
      expect(find.byIcon(Icons.people_outline), findsOneWidget);
    },
  );
}
