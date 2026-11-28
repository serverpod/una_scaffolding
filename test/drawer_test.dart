import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';

import 'support.dart';

/// The bar's own menu button opens the drawer, whichever bar it is and
/// whatever it is made of: on Liquid Glass it is on a capsule.
void main() {
  setUpAll(setUpFonts);
  for (final top in [TopBar.appBar, TopBar.sliver, TopBar.large]) {
    for (final m in BarMaterial.values) {
      testWidgets('menu button ${top.name} ${m.name}', (tester) async {
        await pumpApp(
          tester,
          size: phoneSize,
          config: DemoConfig(
            topBar: top,
            material: m,
            drawer: true,
            bottom: BottomKind.footer,
          ),
        );
        final menu = find.byIcon(PhosphorIconsRegular.list);
        expect(menu, findsOneWidget);
        await tester.tap(menu);
        await settle(tester, frames: 20);
        expect(find.text('Waymark'), findsOneWidget);
      });
    }
  }
}
