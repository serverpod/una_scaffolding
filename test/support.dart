import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';
import 'package:una_scaffolding/demo/demo_page.dart';
import 'package:una_scaffolding/main.dart';
import 'package:una_scaffolding/paths.dart';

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

/// Pumps the whole [App] in a window of [size], set up as [config] and
/// opened at [location], as a link would open it.
Future<void> pumpApp(
  WidgetTester tester, {
  Size size = desktopSize,
  DemoConfig config = const DemoConfig(),
  String location = Paths.trips,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    // A new app each time, not the last one's state.
    App(key: UniqueKey(), initialConfig: config, initialLocation: location),
  );
  await settle(tester, frames: 20);
}

/// The configuration the app is showing.
ValueNotifier<DemoConfig> configOf(WidgetTester tester) =>
    DemoScope.read(tester.element(find.byType(UnaApp)));

/// The app's router.
GoRouter routerOf(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(DemoPage).last));

/// Where the router is: the path and the query, as the address bar shows.
Uri locationOf(WidgetTester tester) =>
    routerOf(tester).routerDelegate.currentConfiguration.uri;

/// The page on top, the one showing.
Finder get topPage => find.byType(DemoPage).last;

/// The showing page's scroll view.
Finder get demoScrollView =>
    find.descendant(of: topPage, matching: find.byType(CustomScrollView)).first;

/// The showing page's bar's back button.
Finder get backButton =>
    find.descendant(of: topPage, matching: find.byType(UnaBackButton));
