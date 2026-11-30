import 'package:flutter_test/flutter_test.dart';
import 'package:una_scaffolding/config.dart';

import 'support.dart';

/// Every top bar, of every kind (with a title, without, with a custom
/// builder), on Liquid Glass and off it, translucent and opaque, with and
/// without the picture, builds and scrolls at a phone's size and at a
/// desktop's (the phone frame there) with nothing thrown and nothing
/// overflowing: an overflow is reported as an error, which fails the test.
///
/// What is along the bottom, the page it opens at — every destination's
/// first page and a pushed page of each — and the rest of the options
/// rotate through the product, so each of them is met with every top bar
/// of every kind.
void main() {
  setUpAll(setUpFonts);

  const locations = [
    '/trips',
    '/explore',
    '/journal',
    '/profile',
    '/trips/lofoten',
    '/explore/seceda',
    '/trips/kyoto/days/3',
    '/journal/photos/2',
    '/profile/settings',
  ];

  final bottoms = <(String, DemoConfig Function(DemoConfig))>[
    ('no bottom', (c) => c.copyWith(bottom: BottomKind.none)),
    (
      'floating tab bar, detached action',
      (c) => c.copyWith(
        bottom: BottomKind.tabBar,
        action: ActionKind.detached,
        labels: true,
      ),
    ),
    (
      'docked tab bar, action between',
      (c) => c.copyWith(
        bottom: BottomKind.tabBar,
        floating: false,
        action: ActionKind.between,
      ),
    ),
    ('floating toolbar', (c) => c.copyWith(bottom: BottomKind.toolbar)),
    (
      'docked toolbar',
      (c) => c.copyWith(bottom: BottomKind.toolbar, floating: false),
    ),
    ('footer', (c) => c.copyWith(bottom: BottomKind.footer)),
  ];

  for (final (sizeName, size) in [
    ('phone', phoneSize),
    ('desktop', desktopSize),
  ]) {
    var n = 0;
    for (final topBar in TopBar.values) {
      for (final kind in BarKind.values) {
        for (final glass in [AppGlass.on, AppGlass.off]) {
          for (final translucent in [true, false]) {
            for (final picture in [false, true]) {
              final i = n++;
              final location = locations[i % locations.length];
              final (bottomName, bottom) = bottoms[i % bottoms.length];
              final config = bottom(
                DemoConfig(
                  topBar: topBar,
                  kind: kind,
                  glass: glass,
                  translucent: translucent,
                  picture: picture,
                  largeTitle: i % 4 != 1,
                  scrolling:
                      SliverScroll.values[i % SliverScroll.values.length],
                  under: BarBottom.values[i % BarBottom.values.length],
                  whenScrolled: i % 3 == 1,
                  webScrollEdge: i % 5 == 0,
                  gradient: i % 3 == 0,
                  bottomMaterial:
                      BarMaterial.values[i % BarMaterial.values.length],
                  dark: i % 7 == 0,
                  fab: i % 3 == 0,
                  banner: i % 8 == 0,
                  bottomSheet: i % 6 == 0,
                  viewport: i % 9 == 0 ? ViewMode.full : ViewMode.phone,
                ),
              );
              final name =
                  '$sizeName: ${topBar.name}, ${kind.name}, glass '
                  '${glass.name}, ${translucent ? 'translucent' : 'opaque'}, '
                  '${picture ? 'picture' : 'no picture'}, $bottomName, '
                  '$location, ${config.under.name} under the bar'
                  '${config.isLarge ? ', large title' : ''}, '
                  '${config.scrolling.name}';
              testWidgets(name, (tester) async {
                await pumpApp(
                  tester,
                  size: size,
                  config: config,
                  location: location,
                );
                expect(locationOf(tester).path, location);
                await tester.drag(demoScrollView, const Offset(0, -500));
                await settle(tester);
                await tester.drag(demoScrollView, const Offset(0, -3000));
                await settle(tester);
                // Back to the top, past it: a large bar stretches.
                await tester.drag(demoScrollView, const Offset(0, 6000));
                await settle(tester, frames: 30);
                expect(tester.takeException(), isNull);
              });
            }
          }
        }
      }
    }
  }
}
