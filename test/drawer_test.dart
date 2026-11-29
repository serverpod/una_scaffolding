import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';

import 'support.dart';

/// A destination's first page has its own `Scaffold`, and the drawer is the
/// app's, around the navigator the page is in. The page's bar finds it for
/// its menu button by itself, whichever bar it is and whatever it is made
/// of: on Liquid Glass the button is on a capsule.
void main() {
  setUpAll(setUpFonts);
  for (final top in [TopBar.appBar, TopBar.sliverAppBar]) {
    for (final m in BarMaterial.values) {
      for (final location in ['/trips', '/explore', '/journal', '/profile']) {
        testWidgets('menu button ${top.name} ${m.name} $location', (
          tester,
        ) async {
          await pumpApp(
            tester,
            size: phoneSize,
            location: location,
            config: DemoConfig(
              topBar: top,
              material: m,
              drawer: true,
              bottom: BottomKind.footer,
            ),
          );
          final menu = find.descendant(
            of: topPage,
            matching: find.byIcon(PhosphorIconsRegular.list),
          );
          expect(menu, findsOneWidget);
          await tester.tap(menu);
          await settle(tester, frames: 20);
          expect(find.text('Waymark'), findsOneWidget);
        });
      }
    }
  }
}
