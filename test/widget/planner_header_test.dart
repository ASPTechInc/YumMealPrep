// Flutter imports:
import 'package:flutter/rendering.dart';

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

// Project imports:
import 'package:yummealprep/app.dart';
import 'package:yummealprep/app_services.dart';
import 'package:yummealprep/models/planned_meal.dart';
import 'package:yummealprep/screens/planner/calendar_header.dart';

void main() {
  late AppServices services;

  setUp(() async => services = await AppServices.inMemory());
  tearDown(() => services.close());

  Future<void> openPlanner(WidgetTester tester) async {
    await tester.pumpWidget(YumMealPrepApp(services: services));
    // The database answers asynchronously, outside the fake test clock.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  TableCalendar<PlannedMeal> calendar(WidgetTester tester) =>
      tester.widget(find.byType(TableCalendar<PlannedMeal>));

  String month(DateTime day) => DateFormat.yMMMM().format(day);

  testWidgets('the view button goes through every view', (tester) async {
    await openPlanner(tester);
    expect(calendar(tester).calendarFormat, CalendarFormat.twoWeeks);

    for (final (label, next) in [
      ('2 weeks', CalendarFormat.week),
      ('Week', CalendarFormat.month),
      ('Month', CalendarFormat.twoWeeks),
    ]) {
      await tester.tap(find.widgetWithText(OutlinedButton, label));
      await tester.pumpAndSettle();
      expect(calendar(tester).calendarFormat, next);
    }
  });

  testWidgets('the arrows turn the page and the title follows', (tester) async {
    await openPlanner(tester);
    // Switch to the month view, where each page has a different title.
    for (final label in ['2 weeks', 'Week']) {
      await tester.tap(find.widgetWithText(OutlinedButton, label));
      await tester.pumpAndSettle();
    }
    final now = DateTime.now();
    expect(find.text(month(now)), findsOneWidget);

    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();
    expect(find.text(month(DateTime(now.year, now.month + 1))), findsOneWidget);

    await tester.tap(find.byTooltip('Previous page'));
    await tester.pumpAndSettle();
    expect(find.text(month(now)), findsOneWidget);

    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Go to today'));
    await tester.pumpAndSettle();
    expect(find.text(month(now)), findsOneWidget);
  });

  testWidgets('the header is readable in both themes', (tester) async {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await tester.runAsync(() => services.settings.setThemeMode(mode));
      await openPlanner(tester);
      final title = find.descendant(
        of: find.byType(CalendarHeader),
        matching: find.text(month(DateTime.now())),
      );
      final text = tester
          .renderObject<RenderParagraph>(
            find.descendant(of: title, matching: find.byType(RichText)),
          )
          .text;
      final page = Theme.of(tester.element(title)).colorScheme.surface;
      final contrast =
          (text.style!.color!.computeLuminance() - page.computeLuminance())
              .abs();
      expect(contrast, greaterThan(0.5), reason: '$mode');
    }
  });
}
