import 'package:camber/camber.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  Finder date(int day) => find.bySemanticsLabel(RegExp('February $day, 2024'));
  testWidgets('full dates, inclusive bounds and unavailable days', (
    tester,
  ) async {
    DateTime? picked;
    await pumpPage(
      tester,
      Center(
        child: CCalendar(
          value: DateTime.utc(2024, 2, 16, 23),
          firstDate: DateTime(2024, 2, 14, 18),
          lastDate: DateTime(2024, 2, 19),
          isUnavailable: (d) => d.day == 15,
          onChanged: (d) => picked = d,
        ),
      ),
    );
    expect(
      tester.getSemantics(date(16)),
      isSemantics(
        label: 'Friday, February 16, 2024',
        isSelected: true,
        isEnabled: true,
      ),
    );
    expect(
      tester.getSemantics(date(15)),
      isSemantics(hasEnabledState: true, isEnabled: false),
    );
    for (final day in [13, 15, 20]) {
      await tester.tap(date(day));
      expect(picked, isNull);
    }
    await tester.tap(date(14));
    expect(picked, DateTime(2024, 2, 14));
    await tester.tap(date(19));
    expect(picked, DateTime(2024, 2, 19));
  });

  testWidgets('single date field announces today and returns a local day', (
    tester,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime? picked;
    await pumpPage(
      tester,
      Align(
        alignment: Alignment.topCenter,
        child: CDateField(
          label: 'Delivery',
          placeholder: 'Choose a day',
          value: null,
          onChanged: (date) => picked = date,
        ),
      ),
      size: const Size(900, 700),
    );
    await tester.sendKeyEvent(.tab);
    await tester.sendKeyEvent(.arrowDown);
    await tester.pumpAndSettle();
    final label = '${const CLabels().fullDate(today)}, Today';
    expect(
      tester.getSemantics(find.bySemanticsLabel(label)),
      isSemantics(label: label, isFocused: true),
    );
    await tester.sendKeyEvent(.enter);
    await tester.pumpAndSettle();
    expect(picked, today);
    expect(find.byType(CCalendar), findsNothing);
  });

  testWidgets('RTL ranges restart at gaps and accept reversed ends', (
    tester,
  ) async {
    CDateRange? picked;
    await pumpPage(
      tester,
      Center(
        child: CCalendar.range(
          value: null,
          firstDate: DateTime(2024, 2),
          lastDate: DateTime(2024, 2, 29),
          isUnavailable: (d) => d.day == 12,
          onChanged: (r) => picked = r,
        ),
      ),
      direction: .rtl,
    );
    for (final day in [10, 21]) {
      await tester.tap(date(day));
      await tester.pump();
      expect(picked, isNull);
    }
    await tester.tap(date(14));
    expect(picked, (start: DateTime(2024, 2, 14), end: DateTime(2024, 2, 21)));
  });

  testWidgets('one tab stop for the days, localized week edges and leap day', (
    tester,
  ) async {
    final picks = <DateTime>[];
    final next = FocusNode();
    addTearDown(next.dispose);
    await pumpPage(
      tester,
      Column(
        children: [
          CCalendar(value: DateTime(2024, 1, 31), onChanged: picks.add),
          CButton('Next', focusNode: next, onPressed: () {}),
        ],
      ),
      direction: .rtl,
      still: true,
      theme: CThemeData(
        extensions: [
          CLabels(firstWeekday: DateTime.monday, formatNumber: (n) => '#$n'),
        ],
      ),
    );
    for (final key in <LogicalKeyboardKey>[
      // Past the title and the two arrows.
      .tab,
      .tab,
      .tab,
      .tab,
      .pageDown,
      .enter,
      .home,
      .enter,
      .arrowLeft,
      .enter,
      .end,
      .enter,
      .tab,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }
    expect(picks, [
      DateTime(2024, 2, 29),
      DateTime(2024, 2, 26),
      DateTime(2024, 2, 27),
      DateTime(2024, 3, 3),
    ]);
    expect(find.text('March #2024'), findsOneWidget);
    expect(next.hasFocus, isTrue);
  });

  testWidgets('swipe, buttons and header jump between months', (tester) async {
    await pumpPage(
      tester,
      Center(
        child: CCalendar(value: DateTime(2024, 2, 14), onChanged: (_) {}),
      ),
      size: const Size(320, 568),
    );
    await tester.drag(date(14), const Offset(-175, 0));
    await tester.pumpAndSettle();
    expect(find.text('March 2024'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Previous month'));
    await tester.pumpAndSettle();
    for (final label in ['February 2024', '2024', '2025', 'April']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(find.text('April 2025'), findsOneWidget);
  });

  for (final phone in [true, false]) {
    testWidgets('range field commits only the second pick, phone=$phone', (
      tester,
    ) async {
      CDateRange? picked;
      await pumpPage(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: CDateField.range(
            label: 'Stay',
            placeholder: 'Choose dates',
            value: null,
            firstDate: DateTime(2024, 2),
            lastDate: DateTime(2024, 2, 29),
            onChanged: (r) => picked = r,
          ),
        ),
        size: phone ? const Size(320, 568) : const Size(900, 700),
      );
      await tester.tap(find.text('Choose dates'));
      await tester.pumpAndSettle();
      expect(find.byType(CSheet), phone ? findsOneWidget : findsNothing);
      await tester.tap(date(14));
      await tester.pumpAndSettle();
      expect(picked, isNull);
      await tester.sendKeyEvent(.arrowDown);
      await tester.sendKeyEvent(.enter);
      await tester.pumpAndSettle();
      expect(picked, (
        start: DateTime(2024, 2, 14),
        end: DateTime(2024, 2, 21),
      ));
      expect(find.byType(CCalendar), findsNothing);
    });
  }
}
