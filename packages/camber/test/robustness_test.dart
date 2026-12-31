import 'package:camber/camber.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// Bugs that came back again and again in other kits.
void main() {
  const options = [
    COption('One', value: 1),
    COption('Two', value: 2, description: 'With a description'),
  ];
  const icon = SizedBox.square(dimension: 20);
  const tabs = [CTab('One', value: 1), CTab('Two', value: 2, badge: 3)];
  const places = [
    CDestination('Home', value: 1, icon: icon),
    CDestination('Orders', value: 2, icon: icon, badge: 3),
  ];
  void ignore(Object? _) {}
  void press() {}

  final components = <String, Widget Function()>{
    'CAccordion': () => const CAccordion(
      items: [CAccordionItem('Title', child: Text('Content'))],
    ),
    'CAlert': () => const CAlert('Title', description: 'Description'),
    'CAlert.soft': () => const CAlert(
      'Title',
      description: 'Description',
      variant: .soft,
      color: .warning,
    ),
    'CAlert.outline': () => const CAlert(
      'Title',
      description: 'Description',
      variant: .outline,
      color: .danger,
    ),
    'CAppBar': () => const CAppBar('Title'),
    'CAsyncView': () => const CAsyncView(child: Text('Content')),
    'CAutocomplete': () => CAutocomplete<int>(
      label: 'City',
      onSearch: (_) async => options,
      onSelected: ignore,
    ),
    'CAvatarGroup': () => CAvatarGroup(
      maxVisible: 1,
      onOverflowPressed: press,
      children: const [CAvatar('Ana Silva'), CAvatar('Bo'), CAvatar('Cy')],
    ),
    'CAvatar': () => const CAvatar('Ana Silva'),
    'CBadge': () => const CBadge(count: 3, child: icon),
    'CBreadcrumb': () => CBreadcrumb(
      items: [
        CCrumb('Home', onPressed: press),
        const .new('A'),
      ],
    ),
    'CButton': () => CButton('Save', onPressed: press),
    'CButton.icon': () => CButton.icon(icon, label: 'Save', onPressed: press),
    'CCalendar': () => CCalendar(value: null, onChanged: ignore),
    'CCard': () => CCard(
      title: 'Title',
      description: 'Description',
      actions: [CButton('Save', onPressed: press)],
    ),
    'CCarousel': () => const CCarousel(children: [icon, icon]),
    'CCheckbox': () =>
        CCheckbox(value: true, onChanged: ignore, label: 'Label'),
    'CChip': () => const CChip('New'),
    'CChipGroup': () =>
        CChipGroup(value: 1, onChanged: ignore, options: options),
    'COtpField': () => COtpField(onCompleted: ignore),
    'CContextMenu': () => CContextMenu(
      items: [CMenuItem('Copy', onPressed: press)],
      child: const Text('File'),
    ),
    'CDateField': () => CDateField(value: null, onChanged: ignore),
    'CEmpty': () => CEmpty(
      'Nothing',
      description: 'Description',
      icon: icon,
      actions: [CButton('Add', onPressed: press)],
    ),
    'CIconBadge': () => const CIconBadge(icon, color: .accent),
    'CImage': () => const CImage(null, width: 80, height: 60),
    'CImageViewer': () => const CImageViewer(images: []),
    'CList': () => CList(
      children: [CListItem('Row', description: 'More', onPressed: press)],
    ),
    'CLoadingOverlay': () =>
        const CLoadingOverlay(loading: true, label: 'Saving', child: icon),
    'CMenu': () => CMenu(
      items: [CMenuItem('Copy', onPressed: press)],
      builder: (context, menu) => CButton('Menu', onPressed: menu.toggle),
    ),
    'CNavigationBar': () =>
        CNavigationBar(value: 1, onChanged: ignore, destinations: places),
    'CNavigationBar.floating': () => CNavigationBar(
      value: 1,
      onChanged: ignore,
      destinations: places,
      variant: .floating,
    ),
    'CPressable.ripple': () => CPressable.child(
      onPressed: press,
      feedback: .ripple,
      radius: .lg,
      child: const Text('Tap'),
    ),
    'CNumberField': () => CNumberField(value: 1, onChanged: ignore),
    'CPagination': () => CPagination(page: 6, pageCount: 20, onChanged: ignore),
    'CProgress': () => const CProgress(value: .5),
    'CRadioGroup': () =>
        CRadioGroup(value: 1, onChanged: ignore, options: options),
    'CProgress.circle': () => const CProgress.circle(value: .5),
    'CRefresh': () => CRefresh(
      onRefresh: () async {},
      variant: .pill,
      child: ListView(children: const [Text('Row')]),
    ),
    'CResizablePanels': () =>
        const CResizablePanels(first: Text('A'), second: Text('B')),
    'CResizablePanels.multi': () => const CResizablePanels.multi(
      axis: Axis.vertical,
      panels: [
        CResizablePanel(
          initialSize: 80,
          minSize: 40,
          collapsible: true,
          child: Text('A'),
        ),
        CResizablePanel(child: Text('B')),
        CResizablePanel(initialSize: 60, fixed: true, child: Text('C')),
      ],
    ),
    'CSelect': () => CSelect(value: 1, onChanged: ignore, options: options),
    'CSeparator': () => const CSeparator(label: 'or'),
    'CSidebar': () => CSidebar(
      value: 1,
      onChanged: ignore,
      groups: const [CSidebarGroup(places, title: 'Shop')],
    ),
    'CSidebar.collapsed': () => CSidebar(
      value: 1,
      onChanged: ignore,
      collapsed: true,
      onCollapsedChanged: ignore,
      resizable: true,
      header: const Text('Logo'),
      collapsedFooter: const Text('A'),
      groups: const [CSidebarGroup(places, title: 'Shop', expandable: true)],
    ),
    'CChipInput': () => CChipInput(
      value: const ['One', 'Two'],
      onChanged: ignore,
      label: 'Label',
      description: 'Description',
      max: 5,
    ),
    'CChipInput.inline': () => CChipInput(
      value: const ['One', 'Two'],
      onChanged: ignore,
      inline: true,
      clearable: true,
    ),
    'CColorPicker': () => CColorPicker(
      value: const Color(0x80FF8800),
      onChanged: ignore,
      showAlpha: true,
      label: 'Label',
      swatches: const [Color(0xFFFF8800), Color(0xFF00FF00)],
    ),
    'CCommandPalette': () => CCommandPalette<int>(
      onSelected: ignore,
      commands: const [
        CCommand(1, 'One', group: 'Group', shortcut: 'Ctrl K'),
        CCommand(2, 'Two', description: 'Description'),
      ],
    ),
    'CTimeline': () => CTimeline(
      items: [
        CTimelineItem('One', trailing: const Text('9:00'), onPressed: press),
        const CTimelineItem('Two', description: 'Description'),
      ],
    ),
    for (final axis in Axis.values)
      'CTimeline.alternate.${axis.name}': () => CTimeline(
        axis: axis,
        alternate: true,
        items: const [CTimelineItem('One'), CTimelineItem('Two')],
      ),
    'CSortableList': () => CSortableList<String>(
      items: const ['One', 'Two'],
      itemKey: ValueKey.new,
      itemBuilder: (_, item) => Text(item),
      shrinkWrap: true,
      onChanged: ignore,
    ),
    'CSkeleton': () => const CSkeleton(),
    'CSkeleton.circle': () => const CSkeleton.circle(),
    'CSkeleton.text': () => const CSkeleton.text(),
    'CSkeleton.listTile': () => const CSkeleton.listTile(action: true),
    'CSkeleton.card': () => const CSkeleton.card(),
    'CSkeletonGroup': () => const CSkeletonGroup(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [CSkeleton(width: 80, height: 14)],
      ),
    ),
    'CSlider': () => CSlider(value: 1, onChanged: ignore, label: 'Volume'),
    'CSpinner': () => const CSpinner(),
    for (final variant in CSpinnerVariant.values)
      'CSpinner.${variant.name}': () =>
          CSpinner(variant: variant, label: 'Loading your orders'),
    'CStepFlow': () =>
        const CStepFlow(step: 0, children: [Text('Step 1'), Text('Step 2')]),
    'CStepper': () => const CStepper(step: 1, steps: [CStep('A'), CStep('B')]),
    'CStepper.dots': () => const CStepper.dots(step: 1, count: 3),
    'CSwipeActions': () => CSwipeActions(
      end: [CSwipeAction('Delete', icon: icon, onPressed: press)],
      child: const Text('Row'),
    ),
    'CSwitch': () => CSwitch(value: true, onChanged: ignore, label: 'Label'),
    'CTable': () => CTable<int>(
      rows: const [1, 2],
      columns: [CColumn('Name', cell: (row) => Text('$row'))],
    ),
    'CTabs': () => CTabs(value: 1, onChanged: ignore, tabs: tabs),
    'CTabView': () => CTabView(
      value: 1,
      onChanged: ignore,
      children: const {1: Text('A'), 2: Text('B')},
    ),
    'CTextField': () => const CTextField(label: 'Name', description: 'More'),
    'CTimeField': () => CTimeField(value: null, onChanged: ignore),
    'CTimePicker': () => CTimePicker(value: const CTime(9), onChanged: ignore),
    'CToggleGroup': () =>
        CToggleGroup(value: const {1}, onChanged: ignore, options: options),
    'CTooltip': () => const CTooltip('Tip', child: Text('Text')),
    'CTree': () => const CTree(nodes: [CTreeNode('Row', value: 1)]),
    'CAlert.actions': () => CAlert(
      'Title',
      onDismissed: press,
      liveRegion: true,
      actions: [CButton('Retry', onPressed: press)],
    ),
    'CAppBar.large': () => const CAppBar(
      'Title',
      description: 'Description',
      size: .large,
      bottom: Text('Below'),
    ),
    'CAppBar.cover': () => CAppBar(
      'Title',
      cover: const ColoredBox(color: red),
      onBack: press,
      actionsSpacing: 8,
      actions: const [icon, icon],
    ),
    'CBreadcrumb.separator': () => CBreadcrumb(
      separator: const Text('/'),
      items: [
        for (final name in ['A', 'B', 'C', 'D', 'E', 'F'])
          CCrumb(name, leading: icon, onPressed: press),
      ],
    ),
    'CCarousel.builder': () => CCarousel.builder(
      itemCount: 3,
      itemBuilder: (_, _) => icon,
      height: 120,
      arrows: .always,
    ),
    'CCheckboxGroup': () => CCheckboxGroup(
      value: const {1},
      onChanged: ignore,
      options: options,
      label: 'Label',
      error: 'Wrong',
      controlLast: true,
    ),
    for (final labels in CLabelVisibility.values)
      'CNavigationBar.${labels.name}': () => CNavigationBar(
        value: 1,
        onChanged: ignore,
        destinations: places,
        labelVisibility: labels,
      ),
    'CPagination.ends': () => CPagination(
      page: 6,
      pageCount: 2000,
      onChanged: ignore,
      showFirstLast: true,
      boundaries: 2,
      size: .lg,
      color: .accent,
    ),
    'CSlider.range': () => CSlider.range(
      value: (.2, .8),
      onChanged: ignore,
      divisions: 5,
      ticks: true,
    ),
    'CStepper.vertical': () => CStepper(
      step: 1,
      axis: .vertical,
      linear: false,
      onChanged: ignore,
      steps: const [
        CStep('A', error: 'Wrong'),
        CStep('B', icon: icon, child: Text('Here')),
        CStep('C', enabled: false),
      ],
    ),
    'CTable.loading': () => CTable<int>(
      rows: const [],
      loading: true,
      columns: [CColumn('Name', cell: (row) => Text('$row'))],
    ),
    'CTabs.none': () => CTabs<int>(value: 1, onChanged: ignore, tabs: const []),
    'CTabs.underline': () => CTabs(
      value: 1,
      onChanged: ignore,
      tabs: tabs,
      variant: .underline,
      size: .lg,
      color: .danger,
      expand: true,
    ),
    'CToggleGroup.single': () => CToggleGroup.single(
      value: 1,
      onChanged: ignore,
      options: options,
      variant: .outline,
      axis: .vertical,
    ),
  };

  // The ones that fill the height they are given.
  const fills = {
    'CTabView',
    'CSidebar',
    'CSidebar.collapsed',
    'CImageViewer',
    'CRefresh',
    'CResizablePanels',
    'CResizablePanels.multi',
  };

  // The ones that fit into something that scrolls sideways.
  const sideways = {
    'CBreadcrumb',
    'CButton',
    'CCheckbox',
    'CChip',
    'CPagination',
    'CPagination.ends',
    'CSeparator',
    'CSlider',
    'CSlider.range',
    'CStepper',
    'CStepper.dots',
    'CSwitch',
    'CTable',
    'CTable.loading',
    'CTabs',
    'CTabs.none',
    'CToggleGroup',
  };

  for (final MapEntry(key: name, value: build) in components.entries) {
    testWidgets('$name survives any size', (tester) async {
      for (final (where, wrap) in <(String, Widget Function(Widget))>[
        ('zero', (child) => Center(child: SizedBox.shrink(child: child))),
        ('tight', (child) => SizedBox.expand(child: child)),
        ('loose', (child) => Center(child: child)),
        (
          'unbounded height',
          (child) => ListView(
            children: [
              if (fills.contains(name))
                SizedBox(height: 300, child: child)
              else
                child,
            ],
          ),
        ),
        if (sideways.contains(name))
          (
            'unbounded width',
            (child) => Center(
              child: SizedBox(
                height: 300,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: child,
                ),
              ),
            ),
          ),
      ]) {
        await pumpPage(tester, wrap(build()));
        await tester.pump(const Duration(milliseconds: 500));
        final error = tester.takeException();
        // Too small for its content is fine, a broken layout is not.
        if (where != 'zero' || !'$error'.contains('overflowed')) {
          expect(error, isNull, reason: where);
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull, reason: 'gone from $where');
      }
    });
  }

  testWidgets('everything can leave in the middle of a tap', (tester) async {
    for (final MapEntry(key: name, value: build) in components.entries) {
      await pumpPage(tester, Center(child: build()));
      final gesture = await tester.startGesture(const Offset(200, 400));
      await tester.pump(const Duration(milliseconds: 60));
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 30));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull, reason: name);
    }
  });

  testWidgets('two quick taps on the backdrop close one overlay', (
    tester,
  ) async {
    await pumpPage(tester, const CScaffold(title: 'Home', children: []));
    for (final title in ['First', 'Second']) {
      CDialog.show<void>(page, builder: (_) => CDialog(title: title)).ignore();
      await tester.pumpAndSettle();
    }
    await tester.tapAt(const Offset(5, 5));
    await tester.pump(const Duration(milliseconds: 40));
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsNothing);
    expect(find.text('First'), findsOneWidget);
  });

  testWidgets('a closed overlay catches no taps', (tester) async {
    var taps = 0;
    await pumpPage(
      tester,
      Center(child: CButton('Tap', onPressed: () => taps++)),
    );
    CDialog.show<void>(
      page,
      builder: (_) => const CDialog(title: 'Hi'),
    ).ignore();
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tap'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('popups stay on the screen in a small nested navigator', (
    tester,
  ) async {
    await pumpPage(
      tester,
      Align(
        alignment: Alignment.bottomRight,
        child: SizedBox(
          width: 120,
          height: 80,
          child: Navigator(
            onGenerateRoute: (_) => PageRouteBuilder<void>(
              pageBuilder: (_, _, _) => Center(
                child: CMenu(
                  items: [
                    for (var i = 0; i < 6; i++)
                      CMenuItem('Item number $i', onPressed: press),
                  ],
                  builder: (_, menu) =>
                      CButton('Open', size: .sm, onPressed: menu.toggle),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    const screen = Rect.fromLTWH(0, 0, 400, 800);
    for (var i = 0; i < 6; i++) {
      final item = tester.getRect(find.text('Item number $i'));
      expect(screen.expandToInclude(item), screen);
    }
  });

  for (final (name, field) in [
    ('an empty field', const CTextField()),
    ('a password', const CTextField.password()),
  ]) {
    testWidgets('paste works in $name', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => switch (call.method) {
          'Clipboard.getData' => {'text': 'secret'},
          'Clipboard.hasStrings' => {'value': true},
          _ => null,
        },
      );
      await pumpPage(tester, Center(child: field));
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      final state = tester.state<EditableTextState>(find.byType(EditableText));
      expect(state.pasteEnabled, isTrue);
      await state.pasteText(SelectionChangedCause.toolbar);
      await tester.pump();
      expect(state.textEditingValue.text, 'secret');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('a change is reported once, and never while building', (
    tester,
  ) async {
    final log = <Object?>[];
    void add(Object? value) {
      expect(
        WidgetsBinding.instance.buildOwner!.debugBuilding,
        isFalse,
        reason: '$value',
      );
      log.add(value);
    }

    await pumpPage(
      tester,
      CScaffold(
        children: [
          CSwitch(value: false, onChanged: add, label: 'Switch'),
          CCheckbox(value: false, onChanged: add, label: 'Checkbox'),
          CTabs(value: 1, onChanged: add, tabs: tabs),
          CRadioGroup(
            value: 'a',
            onChanged: add,
            options: const [
              COption('A', value: 'a'),
              COption('B', value: 'b'),
            ],
          ),
          CTextField(label: 'Name', onChanged: add),
        ],
      ),
    );
    expect(log, isEmpty);
    for (final (target, value) in [
      ('Switch', true),
      ('Checkbox', true),
      ('Two', 2),
      ('B', 'b'),
    ]) {
      log.clear();
      await tester.tap(find.text(target));
      await tester.pumpAndSettle();
      expect(log, [value], reason: target);
    }
    log.clear();
    await tester.enterText(find.byType(EditableText), 'Ana');
    await tester.pump();
    expect(log, ['Ana']);
  });

  testWidgets('a mouse shows no focus ring, the keyboard does', (tester) async {
    late CPressState state;
    await pumpPage(
      tester,
      Center(
        child: CPressable(
          onPressed: press,
          builder: (_, now) {
            state = now;
            return const SizedBox.square(dimension: 60);
          },
        ),
      ),
    );
    await tester.tapAt(const Offset(200, 400), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(state.focus, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(state.focus, 1);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('codes and checkmarks do not mirror', (tester) async {
    await pumpPage(
      tester,
      Center(child: COtpField(length: 4, onCompleted: ignore)),
      direction: TextDirection.rtl,
    );
    await tester.enterText(find.byType(EditableText), '12');
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.text('1')).dx,
      lessThan(tester.getCenter(find.text('2')).dx),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
