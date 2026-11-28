import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';
import 'package:una_scaffolding/demo/demo_screen.dart';
import 'package:una_scaffolding/main.dart';

/// A desktop window and a phone.
const desktopSize = Size(1440, 900);
const phoneSize = Size(390, 844);

/// The `setUpAll` of every test that builds the app: no font fetching in
/// tests, so the text is set in the test font.
Future<void> setUpFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
}

/// Pumps fixed frames: Liquid Glass and the springs do not settle the way
/// `pumpAndSettle` needs.
Future<void> settle(WidgetTester tester, {int frames = 14}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Pumps the whole [App] in a window of [size], set up as [config].
Future<void> pumpApp(
  WidgetTester tester, {
  Size size = desktopSize,
  DemoConfig config = const DemoConfig(),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(App(initialConfig: config));
  await settle(tester, frames: 20);
}

/// The configuration the app is showing.
ValueNotifier<DemoConfig> configOf(WidgetTester tester) =>
    DemoScope.read(tester.element(find.byType(UnaApp)));

/// The demo screen's page.
Finder get demoScrollView => find
    .descendant(
      of: find.byType(DemoScreen),
      matching: find.byType(CustomScrollView),
    )
    .first;
