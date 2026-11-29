import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';
import 'package:una_scaffolding/demo/app_shell.dart';
import 'package:una_scaffolding/shell.dart';

import 'support.dart';

void main() {
  setUpAll(setUpFonts);

  group('the extras', () {
    for (final (name, size) in [
      ('phone', phoneSize),
      ('desktop', desktopSize),
    ]) {
      testWidgets('open and close inside the demo ($name)', (tester) async {
        await pumpApp(
          tester,
          size: size,
          config: const DemoConfig(
            topBar: TopBar.appBar,
            picture: false,
            fab: true,
            drawer: true,
            endDrawer: true,
            banner: true,
            bottomSheet: true,
          ),
        );
        expect(find.text('You are offline'), findsOneWidget);
        expect(find.text('Day 2 of 7 · Lofoten'), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsOneWidget);

        // The drawers are the app's own scaffold's, around the pages.
        final scaffold = tester.state<ScaffoldState>(
          find
              .descendant(
                of: find.byType(AppShell),
                matching: find.byType(Scaffold),
              )
              .first,
        );
        scaffold.openDrawer();
        await settle(tester, frames: 20);
        expect(find.text('Waymark'), findsOneWidget);
        await tester.tap(find.text('Explore').last);
        await settle(tester, frames: 20);
        expect(scaffold.isDrawerOpen, isFalse);

        // The filter button opens the end drawer.
        await tester.tap(find.bySemanticsLabel('Filters'));
        await settle(tester, frames: 20);
        expect(find.text('Multi-day routes'), findsOneWidget);
        scaffold.closeEndDrawer();
        await settle(tester, frames: 20);

        // Dismissing the banner turns its switch off.
        await tester.tap(
          find.descendant(
            of: find.byType(Alert),
            matching: find.byType(IconButton),
          ),
        );
        await settle(tester, frames: 40);
        expect(configOf(tester).value.banner, isFalse);
        expect(find.text('You are offline'), findsNothing);

        // A button with nowhere to go answers with a toast.
        await tester.tap(find.byType(FloatingActionButton));
        await settle(tester);
        expect(find.byType(Toast), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('the docked panel changes the screen', (tester) async {
    await pumpApp(tester, size: desktopSize);
    expect(find.byType(ControlsPanel), findsOneWidget);
    expect(find.byType(OptionsButton), findsNothing);

    // Turn the picture off; the large bar loses its background.
    await tester.ensureVisible(find.text('Picture at the top'));
    await settle(tester);
    await tester.tap(find.text('Picture at the top'));
    await settle(tester);
    expect(configOf(tester).value.picture, isFalse);

    // Full size: the demo leaves its phone frame.
    await tester.ensureVisible(find.text('Full size'));
    await settle(tester);
    await tester.tap(find.text('Full size'));
    await settle(tester);
    expect(configOf(tester).value.viewport, ViewMode.full);

    // Dark, and back.
    await tester.ensureVisible(find.text('Dark'));
    await tester.tap(find.text('Dark'), kind: PointerDeviceKind.mouse);
    await settle(tester);
    expect(configOf(tester).value.dark, isTrue);

    // Start over keeps the look.
    await tester.tap(find.byIcon(PhosphorIconsRegular.arrowCounterClockwise));
    await settle(tester);
    expect(configOf(tester).value.picture, isTrue);
    expect(configOf(tester).value.dark, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('on a phone the controls come up in a sheet', (tester) async {
    await pumpApp(tester, size: phoneSize);
    expect(find.byType(ControlsPanel), findsNothing);
    await tester.tap(find.byType(OptionsButton));
    await settle(tester, frames: 20);
    expect(find.byType(Sheet), findsOneWidget);
    expect(find.text('Options'), findsWidgets);

    await tester.ensureVisible(find.text('Picture at the top'));
    await settle(tester);
    await tester.tap(find.text('Picture at the top'));
    await settle(tester);
    expect(configOf(tester).value.picture, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('what cannot change the screen is disabled', (tester) async {
    await pumpApp(
      tester,
      size: desktopSize,
      config: const DemoConfig(
        topBar: TopBar.appBar,
        material: BarMaterial.filled,
        bottom: BottomKind.footer,
      ),
    );
    bool switchEnabled(String title) => tester
        .widget<SwitchListTile>(
          find.ancestor(
            of: find.text(title),
            matching: find.byType(SwitchListTile),
          ),
        )
        .enabled;
    // A large title is the sliver bar's; the web's edge, a bar that
    // follows the app's; labels and floating, a bottom bar's.
    expect(switchEnabled('Large title'), isFalse);
    expect(switchEnabled('Soft edge on the web'), isFalse);
    expect(switchEnabled('Labels'), isFalse);
    expect(switchEnabled('Floating'), isFalse);
    expect(switchEnabled('Surface only when scrolled'), isTrue);
    expect(
      tester
          .widget<SegmentedControl<SliverScroll>>(
            find.byType(SegmentedControl<SliverScroll>),
          )
          .onChanged,
      isNull,
    );

    // A scrim is a transparent bar's.
    SegmentedControl<BarScrim> scrim() =>
        tester.widget<SegmentedControl<BarScrim>>(
          find.byType(SegmentedControl<BarScrim>),
        );
    expect(scrim().onChanged, isNull);
    configOf(tester).value = configOf(
      tester,
    ).value.copyWith(material: BarMaterial.transparent);
    await settle(tester);
    expect(scrim().onChanged, isNotNull);
    expect(switchEnabled('Surface only when scrolled'), isTrue);

    // A Liquid Glass bar's edge comes with the scroll, unless the picture
    // is behind the bar: then the bar can keep it at rest.
    configOf(tester).value = configOf(
      tester,
    ).value.copyWith(material: BarMaterial.liquid, picture: false);
    await settle(tester);
    expect(scrim().onChanged, isNull);
    expect(switchEnabled('Surface only when scrolled'), isFalse);
    configOf(tester).value = configOf(tester).value.copyWith(picture: true);
    await settle(tester);
    expect(switchEnabled('Surface only when scrolled'), isTrue);
    configOf(tester).value = configOf(
      tester,
    ).value.copyWith(material: BarMaterial.filled);
    await settle(tester);

    // A sliver bar with a large title: no floating, and no fill to delay.
    configOf(tester).value = configOf(
      tester,
    ).value.copyWith(topBar: TopBar.sliverAppBar);
    await settle(tester);
    expect(switchEnabled('Large title'), isTrue);
    expect(switchEnabled('Surface only when scrolled'), isFalse);
    final scrolling = tester.widget<SegmentedControl<SliverScroll>>(
      find.byType(SegmentedControl<SliverScroll>),
    );
    expect(scrolling.onChanged, isNotNull);
    expect(
      {for (final s in scrolling.segments) s.value: s.enabled},
      {
        SliverScroll.pinned: true,
        SliverScroll.floating: false,
        SliverScroll.unpinned: true,
      },
    );

    // Without a bar, nothing goes under it.
    configOf(tester).value = configOf(
      tester,
    ).value.copyWith(topBar: TopBar.none);
    await settle(tester);
    expect(
      tester
          .widget<Select<BarBottom>>(find.byType(Select<BarBottom>))
          .onChanged,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  test('a link sets the demo up', () {
    final config = DemoConfig.fromQuery({
      'top': 'appBar',
      'picture': '0',
      'material': 'app',
      'edge': '1',
      'bottom': 'toolbar',
      'floating': 'false',
      'action': 'detached',
      'tabs': '1',
      'dark': 'yes',
      'glass': 'on',
      'view': 'full',
      'fab': 'nonsense',
    });
    expect(config.topBar, TopBar.appBar);
    expect(config.picture, isFalse);
    expect(config.material, BarMaterial.app);
    expect(config.webScrollEdge, isTrue);
    expect(config.bottom, BottomKind.toolbar);
    expect(config.floating, isFalse);
    expect(config.action, ActionKind.detached);
    // A link from before the bar's bottom took any widget.
    expect(config.under, BarBottom.tabBar);
    expect(config.dark, isTrue);
    expect(config.glass, AppGlass.on);
    expect(config.viewport, ViewMode.full);
    // Not understood: the default.
    expect(config.fab, const DemoConfig().fab);
    expect(DemoConfig.fromQuery(const {}), const DemoConfig());
    // Links from before the sliver bar had its own options: a large title.
    for (final old in ['large', 'sliver']) {
      final config = DemoConfig.fromQuery({'top': old, 'large': '0'});
      expect(config.topBar, TopBar.sliverAppBar);
      expect(config.isLarge, isTrue);
    }
    expect(
      DemoConfig.fromQuery(const {'tabs': '1', 'under': 'searchField'}).under,
      BarBottom.searchField,
    );
  });

  test('a configuration goes into the query and back', () {
    expect(const DemoConfig().toQuery(), isEmpty);
    const config = DemoConfig(
      topBar: TopBar.none,
      largeTitle: false,
      scrolling: SliverScroll.floating,
      under: BarBottom.chipGroup,
      picture: false,
      material: BarMaterial.transparent,
      scrim: BarScrim.dark,
      webScrollEdge: true,
      whenScrolled: true,
      bottom: BottomKind.footer,
      floating: false,
      labels: true,
      action: ActionKind.between,
      fab: true,
      drawer: true,
      endDrawer: true,
      banner: true,
      bottomSheet: true,
      dark: true,
      glass: AppGlass.off,
      viewport: ViewMode.full,
    );
    expect(config.toQuery(), hasLength(21));
    expect(config.toQuery()['material'], 'transparent');
    expect(config.toQuery()['scrim'], 'dark');
    expect(DemoConfig.fromQuery(config.toQuery()), config);
    expect(const DemoConfig(fab: true).toQuery(), {'fab': '1'});
  });
}
