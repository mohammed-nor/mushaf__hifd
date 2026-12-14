import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mushaf_hifd/src/constants.dart';
import 'package:mushaf_hifd/src/pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const reviewChannel = MethodChannel('dev.britannio.in_app_review');
  const launcherChannel = MethodChannel('plugins.flutter.io/url_launcher');

  for (final action in ['لا تذكّرني مجدداً', 'تقييم الآن ⭐']) {
    testWidgets('Rating prompt stays dismissed after tapping $action', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        reviewChannel,
        (call) async => call.method == 'isAvailable' ? true : null,
      );

      await tester.pumpWidget(const MaterialApp(home: MainHomePage()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.text(action));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(AlertDialog), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      SharedPreferences.resetStatic();
      await tester.pumpWidget(const MaterialApp(home: MainHomePage()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(AlertDialog), findsNothing);

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pump();
      final ratingTile = find.ancestor(
        of: find.byIcon(Icons.star_outline),
        matching: find.byType(ListTile),
      );
      await tester.ensureVisible(ratingTile);
      await tester.pump();

      String? launchedUrl;
      messenger.setMockMethodCallHandler(launcherChannel, (call) async {
        launchedUrl = (call.arguments as Map)['url'] as String?;
        return true;
      });
      await tester.tap(ratingTile);
      await tester.pump();
      expect(launchedUrl, kGooglePlayAppUrl);
    });
  }
}
