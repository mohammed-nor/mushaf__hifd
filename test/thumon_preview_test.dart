import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mushaf_hifd/src/pages/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('A progress dot opens the full text of its thumon', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final passage = await tester.runAsync(
      () => rootBundle.loadString('lib/warsh_thomuns_txt/2-1.txt'),
    );
    expect(passage, isNotEmpty);

    await tester.pumpWidget(
      MaterialApp(
        home: DefaultAssetBundle(
          bundle: _ThumonAssetBundle(passage!),
          child: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final dot = find.byTooltip('الثمن 9');
    await tester.ensureVisible(dot);
    await tester.pumpAndSettle();
    await tester.tap(dot);
    await tester.pumpAndSettle();

    final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
    expect(dialog.scrollable, isTrue);
    expect(find.text('الثمن 9 — سورة البقرة'), findsOneWidget);
    expect(
      find.text(passage.replaceAll('(', '﴿').replaceAll(')', '﴾')),
      findsOneWidget,
    );

    await tester.tap(find.text('إغلاق'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(dot.hitTestable(), findsOneWidget);
  });
}

class _ThumonAssetBundle extends CachingAssetBundle {
  _ThumonAssetBundle(this.passage);

  final String passage;

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) {
    expect(key, 'lib/warsh_thomuns_txt/2-1.txt');
    return SynchronousFuture(passage);
  }
}
