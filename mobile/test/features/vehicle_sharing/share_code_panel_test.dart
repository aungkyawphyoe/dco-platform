import 'package:dco_mobile/core/analytics/analytics.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/features/vehicle_sharing/domain/entities/vehicle_share.dart';
import 'package:dco_mobile/features/vehicle_sharing/presentation/widgets/share_code_panel.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/analytics/recording_analytics_sink.dart';

void main() {
  testWidgets('only a successful share records the anonymous invite event', (
    tester,
  ) async {
    final sink = RecordingAnalyticsSink();
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    final results = <String?>['', null, 'selected.target'];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      expect(call.method, 'share');
      return results.removeAt(0);
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [analyticsProvider.overrideWithValue(Analytics(sink))],
        child: MaterialApp(
          theme: ThemeData(extensions: [DcoTokens.asciiGarageLight]),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ShareCodePanel(
              detail: VehicleSharesDetail.fromJson({'share_code': 'PRIVATE'}),
              loading: false,
              onGenerate: () {},
              onRegenerate: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final button = find.text('Share');
    await tester.ensureVisible(button);
    for (var i = 0; i < 3; i++) {
      expect(sink.events, isEmpty);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }
    expect(sink.events.single.$1, 'share');
    expect(sink.events.single.$2, {
      'method': 'share_sheet',
      'content_type': 'vehicle_invite',
      'item_id': 'join_link',
    });
  });
}
