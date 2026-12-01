import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';

import 'support.dart';

/// Pages are pushed with una's transition and popped by the bar's own back
/// button; the URL follows, and opens the app where it says.
void main() {
  setUpAll(setUpFonts);

  // A plain bar and no picture, so rows and titles are in view.
  const plain = DemoConfig(
    topBar: TopBar.appBar,
    picture: false,
    labels: true,
  );

  Finder destination(String label) => find.descendant(
    of: find.byType(UnaBottomNavigationBar),
    matching: find.text(label),
  );

  for (final (name, size) in [('phone', phoneSize), ('desktop', desktopSize)]) {
    testWidgets('a link to a trip opens it over the list ($name)', (
      tester,
    ) async {
      await pumpApp(
        tester,
        size: size,
        config: plain,
        location: '/trips/lofoten',
      );
      expect(locationOf(tester).path, '/trips/lofoten');
      expect(find.text('Lofoten'), findsWidgets);
      expect(backButton, findsOneWidget);

      await tester.tap(backButton);
      await settle(tester, frames: 20);
      expect(locationOf(tester).path, '/trips');
      expect(backButton, findsNothing);
      expect(find.text('Coming up'.toUpperCase()), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tapping a row pushes its page and changes the URL', (
    tester,
  ) async {
    await pumpApp(tester, size: phoneSize, config: plain);
    expect(backButton, findsNothing);
    await tester.tap(find.text('Dolomites'));
    // Mid-way through the push, both pages are there.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('The plan'.toUpperCase()), findsOneWidget);
    await settle(tester, frames: 20);
    expect(locationOf(tester).path, '/trips/dolomites');
    expect(backButton, findsOneWidget);

    // A level further down, and back up one at a time.
    await tester.tap(find.text('Day 2'));
    await settle(tester, frames: 20);
    expect(locationOf(tester).path, '/trips/dolomites/days/2');
    await tester.tap(backButton);
    await settle(tester, frames: 20);
    expect(locationOf(tester).path, '/trips/dolomites');
    await tester.tap(backButton);
    await settle(tester, frames: 20);
    expect(locationOf(tester).path, '/trips');
    expect(tester.takeException(), isNull);
  });

  testWidgets('each destination keeps its stack; the selected tab pops it', (
    tester,
  ) async {
    await pumpApp(
      tester,
      size: phoneSize,
      config: plain,
      location: '/trips/lofoten',
    );
    await tester.tap(destination('Explore'));
    await settle(tester, frames: 20);
    expect(locationOf(tester).path, '/explore');

    await tester.tap(find.text('Seceda'));
    await settle(tester, frames: 20);
    expect(locationOf(tester).path, '/explore/seceda');

    // Trips comes back where it was left.
    await tester.tap(destination('Trips'));
    await settle(tester, frames: 20);
    expect(locationOf(tester).path, '/trips/lofoten');
    expect(backButton, findsOneWidget);

    // Tapped again, it goes back to its first page.
    await tester.tap(destination('Trips'));
    await settle(tester, frames: 20);
    expect(locationOf(tester).path, '/trips');
    expect(backButton, findsNothing);

    // And Explore still has its place open.
    await tester.tap(destination('Explore'));
    await settle(tester, frames: 20);
    expect(locationOf(tester).path, '/explore/seceda');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the options are the query, and navigating keeps them', (
    tester,
  ) async {
    await pumpApp(tester, size: phoneSize);
    expect(locationOf(tester).toString(), '/trips');

    configOf(tester).value = configOf(
      tester,
    ).value.copyWith(topBar: TopBar.appBar, picture: false, labels: true);
    await settle(tester);
    expect(locationOf(tester).path, '/trips');
    expect(locationOf(tester).queryParameters, {
      'top': 'appBar',
      'picture': '0',
      'labels': '1',
    });

    await tester.tap(find.text('Kyoto'));
    await settle(tester, frames: 20);
    expect(locationOf(tester).path, '/trips/kyoto');
    expect(locationOf(tester).queryParameters['top'], 'appBar');

    await tester.tap(destination('Journal'));
    await settle(tester, frames: 20);
    expect(locationOf(tester).path, '/journal');
    expect(locationOf(tester).queryParameters['top'], 'appBar');

    // Back to the default: the query goes.
    configOf(tester).value = const DemoConfig();
    await settle(tester);
    expect(locationOf(tester).toString(), '/journal');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a link sets the options and the page together', (
    tester,
  ) async {
    final link = Uri.parse('/explore/reine?top=appBar&picture=0&dark=1');
    await pumpApp(
      tester,
      size: phoneSize,
      config: DemoConfig.fromQuery(link.queryParameters),
      location: link.toString(),
    );
    expect(configOf(tester).value.dark, isTrue);
    expect(configOf(tester).value.topBar, TopBar.appBar);
    expect(locationOf(tester), link);
    expect(find.text('Reine'), findsWidgets);
    expect(backButton, findsOneWidget);
  });

  testWidgets('a link to nothing goes to the first page', (tester) async {
    await pumpApp(tester, size: phoneSize, location: '/trips/atlantis');
    expect(locationOf(tester).path, '/trips');
    await pumpApp(tester, size: phoneSize, location: '/');
    expect(locationOf(tester).path, '/trips');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a page finds the app\'s drawer for its menu button', (
    tester,
  ) async {
    await pumpApp(
      tester,
      size: phoneSize,
      config: plain.copyWith(drawer: true),
    );
    final menu = find.descendant(
      of: topPage,
      matching: find.byIcon(PhosphorIconsRegular.list),
    );
    expect(menu, findsOneWidget);
    await tester.tap(menu);
    await settle(tester, frames: 20);
    expect(find.text('Waymark'), findsOneWidget);

    // The drawer goes to a destination.
    await tester.tap(find.text('Explore').last);
    await settle(tester, frames: 20);
    expect(find.text('Waymark'), findsNothing);
    expect(locationOf(tester).path, '/explore');

    // A pushed page shows its way back instead.
    await tester.tap(find.byType(UnaCard).first);
    await settle(tester, frames: 20);
    expect(locationOf(tester).path, '/explore/reine');
    expect(backButton, findsOneWidget);
    expect(
      find.descendant(
        of: topPage,
        matching: find.byIcon(PhosphorIconsRegular.list),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  for (final top in [TopBar.appBar, TopBar.sliverAppBar]) {
    for (final (under, type) in [
      (BarBottom.tabBar, UnaTabBar<bool>),
      (BarBottom.segmentedControl, UnaSegmentedControl<bool>),
      (BarBottom.chipGroup, UnaChipGroup<bool>),
    ]) {
      testWidgets('a ${under.label} under the ${top.label} picks what the '
          'page shows', (tester) async {
        await pumpApp(
          tester,
          size: phoneSize,
          config: plain.copyWith(topBar: top, under: under),
        );
        expect(find.byType(type), findsOneWidget);
        expect(find.text('Lofoten'), findsOneWidget);
        expect(find.text('Sarek'), findsNothing);

        await tester.tap(find.text('Past'));
        await settle(tester);
        expect(find.text('Lofoten'), findsNothing);
        expect(find.text('Sarek'), findsOneWidget);

        // A pushed page has nothing under its bar.
        await tester.tap(find.text('Sarek'));
        await settle(tester, frames: 20);
        expect(
          find.descendant(of: topPage, matching: find.byType(type)),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a UnaSearchField under the ${top.label} filters the page', (
      tester,
    ) async {
      await pumpApp(
        tester,
        size: phoneSize,
        config: plain.copyWith(topBar: top, under: BarBottom.searchField),
      );
      expect(find.text('Lofoten'), findsOneWidget);
      expect(find.text('Sarek'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'sar');
      await settle(tester);
      expect(find.text('Lofoten'), findsNothing);
      expect(find.text('Sarek'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'nowhere');
      await settle(tester);
      expect(find.text('No trips match “nowhere”.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final scrolling in SliverScroll.values) {
    testWidgets('a plain UnaSliverAppBar that is ${scrolling.label}', (
      tester,
    ) async {
      await pumpApp(
        tester,
        size: phoneSize,
        config: plain.copyWith(
          topBar: TopBar.sliverAppBar,
          largeTitle: false,
          scrolling: scrolling,
        ),
      );
      final bar = tester.widget<UnaSliverAppBar>(find.byType(UnaSliverAppBar));
      expect(bar.pinned, scrolling.isPinned);
      expect(bar.floating, scrolling.isFloating);
      await tester.drag(demoScrollView, const Offset(0, -600));
      await settle(tester);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a large title asked to float is unpinned', (tester) async {
    await pumpApp(
      tester,
      size: phoneSize,
      config: plain.copyWith(
        topBar: TopBar.sliverAppBar,
        scrolling: SliverScroll.floating,
      ),
    );
    final bar = tester.widget<UnaSliverAppBar>(find.byType(UnaSliverAppBar));
    expect(bar.pinned, isFalse);
    expect(bar.floating, isFalse);
  });

  testWidgets('without a bar there are no tabs, and a pushed page keeps one', (
    tester,
  ) async {
    await pumpApp(
      tester,
      size: phoneSize,
      config: plain.copyWith(topBar: TopBar.none, under: BarBottom.tabBar),
    );
    expect(find.byType(UnaTabBar<bool>), findsNothing);
    expect(find.byType(UnaAppBar), findsNothing);
    await tester.tap(find.text('Madeira'));
    await settle(tester, frames: 20);
    expect(
      find.descendant(of: topPage, matching: find.byType(UnaAppBar)),
      findsOneWidget,
    );
    expect(backButton, findsOneWidget);
  });

  testWidgets('on iOS the edge swipe takes a pushed page back, and opens '
      'the drawer on a first page', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await pumpApp(
      tester,
      size: phoneSize,
      config: plain.copyWith(drawer: true, glass: AppGlass.off),
      location: '/trips/lofoten',
    );

    Future<void> swipeFromEdge() async {
      final gesture = await tester.startGesture(const Offset(4, 400));
      for (var i = 0; i < 20; i++) {
        await gesture.moveBy(const Offset(15, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await settle(tester, frames: 20);
    }

    await swipeFromEdge();
    expect(locationOf(tester).path, '/trips');
    expect(find.text('Waymark'), findsNothing);

    await swipeFromEdge();
    expect(find.text('Waymark'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('the picture starts at the top of the screen behind a small '
      'bar that lets it show, translucent or custom or bare until '
      'scrolled, and below an opaque bar, which would cover it: a UnaAppBar, '
      'and a UnaSliverAppBar that overlaps its content or does not', (
    tester,
  ) async {
    for (final topBar in [TopBar.appBar, TopBar.sliverAppBar]) {
      for (final (kind, glass, translucent) in [
        (BarKind.titled, AppGlass.on, true),
        (BarKind.titled, AppGlass.on, false),
        (BarKind.titled, AppGlass.off, true),
        (BarKind.titled, AppGlass.off, false),
        (BarKind.untitled, AppGlass.on, true),
        (BarKind.untitled, AppGlass.off, false),
        (BarKind.custom, AppGlass.on, false),
        (BarKind.custom, AppGlass.off, false),
      ]) {
        for (final whenScrolled in [false, true]) {
          await pumpApp(
            tester,
            size: phoneSize,
            config: plain.copyWith(
              topBar: topBar,
              kind: kind,
              largeTitle: false,
              picture: true,
              glass: glass,
              translucent: translucent,
              whenScrolled: whenScrolled,
            ),
          );
          final reason =
              '${topBar.name} ${kind.name} ${glass.name} $translucent '
              '$whenScrolled';
          // Una's own sliver bar with no title is bare until the page
          // scrolls, opaque or not.
          final bareSliver =
              topBar == TopBar.sliverAppBar &&
              kind == BarKind.untitled &&
              glass == AppGlass.off;
          final behind =
              whenScrolled ||
              translucent ||
              kind == BarKind.custom ||
              bareSliver;
          final photo = tester.getRect(
            find
                .descendant(of: demoScrollView, matching: find.byType(Image))
                .first,
          );
          final UnaSliverAppBar? sliver = topBar == TopBar.sliverAppBar
              ? tester.widget<UnaSliverAppBar>(find.byType(UnaSliverAppBar))
              : null;
          final UnaAppBar? bar = topBar == TopBar.appBar
              ? tester.widget<UnaAppBar>(
                  find.descendant(
                    of: topPage,
                    matching: find.byType(UnaAppBar),
                  ),
                )
              : null;
          // The three kinds, and the style.
          expect(
            (sliver?.title ?? bar?.title) != null,
            kind != BarKind.untitled,
            reason: reason,
          );
          expect(
            (sliver?.surfaceBuilder ?? bar?.surfaceBuilder) != null,
            kind == BarKind.custom,
            reason: reason,
          );
          expect(sliver?.translucent ?? bar?.translucent, translucent);
          final behavior = sliver?.surfaceBehavior ?? bar?.surfaceBehavior;
          // Only what the switch asks for: the bar's own default stands
          // otherwise.
          expect(
            behavior,
            whenScrolled ? UnaAppBarSurfaceBehavior.whenScrolled : null,
            reason: reason,
          );
          final buttons = find.descendant(
            of: topPage,
            matching: find.byIcon(PhosphorIconsRegular.magnifyingGlass),
          );
          if (behind) {
            expect(photo.top, 0, reason: reason);
            expect(
              photo.contains(tester.getCenter(buttons.first)),
              isTrue,
              reason: reason,
            );
            if (sliver != null) expect(sliver.overlapsContent, isTrue);
          } else {
            // All of the picture shows: it starts where the bar ends.
            if (bar != null) {
              final box = tester.getRect(
                find.descendant(of: topPage, matching: find.byType(UnaAppBar)),
              );
              expect(photo.top, box.bottom, reason: reason);
            } else {
              expect(
                photo.top,
                greaterThan(tester.getRect(buttons.first).bottom),
                reason: reason,
              );
            }
            if (sliver != null) expect(sliver.overlapsContent, isFalse);
          }
          expect(tester.takeException(), isNull, reason: reason);
        }
      }
    }
  });

  testWidgets('a drawer is swiped shut, by a finger and by a mouse', (
    tester,
  ) async {
    await pumpApp(
      tester,
      size: phoneSize,
      config: plain.copyWith(drawer: true, endDrawer: true),
    );
    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      UnaScaffold.withDrawerOf(tester.element(topPage))!.openDrawer();
      await settle(tester, frames: 20);
      expect(find.text('Waymark'), findsOneWidget);
      await tester.dragFrom(
        const Offset(250, 600),
        const Offset(-230, 0),
        kind: kind,
      );
      await settle(tester, frames: 20);
      expect(find.text('Waymark'), findsNothing, reason: '$kind');

      UnaScaffold.withDrawerOf(
        tester.element(topPage),
        end: true,
      )!.openEndDrawer();
      await settle(tester, frames: 20);
      expect(find.text('Filters'), findsOneWidget);
      // From the scrim beside the panel.
      await tester.dragFrom(
        const Offset(20, 600),
        const Offset(260, 0),
        kind: kind,
      );
      await settle(tester, frames: 20);
      expect(find.text('Filters'), findsNothing, reason: '$kind');
    }
    expect(tester.takeException(), isNull);
  });
}
