import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../tool/demo_data.dart';
import 'support.dart';

/// Takes the store screenshots in fastlane/metadata/android/en-GB/images/
/// phoneScreenshots/, using a set of everyday dishes and the bundled photos
/// (see `addDemoData`).
///
/// Run on a phone emulator:
///   `flutter drive --driver=test_driver/integration_test.dart`
///   `--target=integration_test/screenshots_test.dart -d <device>`
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    // Give pictures time to decode before capturing.
    await Future<void>.delayed(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    await binding.takeScreenshot(name);
  }

  testWidgets('store screenshots', (tester) async {
    await startApp(tester, setUp: addDemoData);
    if (Platform.isAndroid) await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();

    await shot(tester, '1');

    await tester.tap(find.text('Browse'));
    await shot(tester, '2');

    await tester.tap(find.text('Lunch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fried Shrimp, Rice & Beans'));
    await shot(tester, '3');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recipes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lasagne'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -320));
    await shot(tester, '4');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(SearchBar), 'chicken');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meals'));
    await shot(tester, '5');

    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan a meal').first);
    await shot(tester, '6');
    await tester.tapAt(const Offset(20, 60));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tapAt(Offset(tester.view.physicalSize.width / 3, 300));
    await shot(tester, '7');
  });
}
