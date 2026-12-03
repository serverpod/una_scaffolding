import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una_scaffolding/config.dart';

import 'support.dart';

/// Types in every text field on the screen with the keyboard up, and
/// expects each one to end above it and the screen not to overflow.
///
/// Copied from una's keyboard guide
/// (`skills/una-overview/guides/keyboard.md`).
Future<void> expectFieldsClearTheKeyboard(
  WidgetTester tester, {
  double keyboard = 336,
}) async {
  final view = tester.view;
  final ratio = view.devicePixelRatio;
  final keyboardTop = view.physicalSize.height / ratio - keyboard;
  addTearDown(view.resetViewInsets);

  final fields = find.byType(EditableText);
  final count = fields.evaluate().length;
  expect(count, greaterThan(0), reason: 'no text field on this screen');
  for (var i = 0; i < count; i++) {
    final field = fields.at(i);
    await tester.ensureVisible(field);
    await tester.pump();
    await tester.showKeyboard(field);
    view.viewInsets = FakeViewPadding(bottom: keyboard * ratio);
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      tester.takeException(),
      isNull,
      reason: 'the screen overflowed with field $i focused',
    );
    expect(
      tester.getRect(field).bottom,
      lessThanOrEqualTo(keyboardTop),
      reason: 'field $i is behind the keyboard',
    );
    view.resetViewInsets();
    await tester.pump();
  }
}

/// The one text field of the demo, the `UnaSearchField` under a bar, on a
/// phone with the keyboard up: under either bar and over everything that
/// can be along the bottom, it ends above the keys and nothing overflows.
void main() {
  setUpAll(setUpFonts);

  const plain = DemoConfig(
    topBar: TopBar.appBar,
    picture: false,
    labels: true,
    under: BarBottom.searchField,
  );

  for (final top in [TopBar.appBar, TopBar.sliverAppBar]) {
    for (final bottom in BottomKind.values) {
      testWidgets('the search field under the ${top.label}, over '
          '${bottom.label.toLowerCase()}, clears the keyboard', (tester) async {
        await pumpApp(
          tester,
          size: phoneSize,
          config: plain.copyWith(topBar: top, bottom: bottom),
        );
        await expectFieldsClearTheKeyboard(tester);
      });
    }
  }

  testWidgets('the footer rides the keyboard and the tab bar is covered', (
    tester,
  ) async {
    const keyboard = 336.0;
    final keyboardTop = phoneSize.height - keyboard;
    addTearDown(tester.view.resetViewInsets);

    await pumpApp(
      tester,
      size: phoneSize,
      config: plain.copyWith(bottom: BottomKind.footer),
    );
    await tester.showKeyboard(find.byType(EditableText));
    tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
    await settle(tester);
    expect(tester.getRect(find.text('Continue')).bottom, lessThan(keyboardTop));
    expect(tester.takeException(), isNull);
    tester.view.resetViewInsets();

    await pumpApp(tester, size: phoneSize, config: plain);
    final bar = tester.getRect(find.text('Trips').last);
    await tester.showKeyboard(find.byType(EditableText));
    tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
    await settle(tester);
    expect(tester.getRect(find.text('Trips').last), bar);
    expect(bar.top, greaterThan(keyboardTop));
    expect(tester.takeException(), isNull);
  });
}
