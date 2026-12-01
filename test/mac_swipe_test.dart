import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';

import 'support.dart';

void main() {
  setUpAll(setUpFonts);

  // A Mac in a browser: the page route takes a mouse drag from the start
  // edge as Material's route there does, inside the phone frame too.
  testWidgets('on macOS a mouse drag from the edge takes a pushed page back, '
      'inside the phone frame', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      await pumpApp(
        tester,
        config: const DemoConfig(topBar: TopBar.appBar),
        location: '/trips/lofoten',
      );
      final page = tester.getRect(find.byType(UnaAppBar).last);
      final start = Offset(page.left + 4, page.top + 300);
      final gesture = await tester.startGesture(
        start,
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 0; i < 20; i++) {
        await gesture.moveBy(const Offset(15, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await settle(tester, frames: 20);
      expect(locationOf(tester).path, '/trips');
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
