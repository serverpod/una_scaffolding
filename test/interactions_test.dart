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
    // A large title is the sliver bar's, and so is a gradient under it;
    // labels, floating and a material of its own, a bottom bar's.
    expect(switchEnabled('Large title'), isFalse);
    expect(switchEnabled('Gradient under the title'), isFalse);
    expect(switchEnabled('Labels'), isFalse);
    expect(switchEnabled('Floating'), isFalse);
    expect(switchEnabled('Surface only when scrolled'), isTrue);
    // The app's Liquid Glass setting, and each bar's own over it: the
    // top bar's first, then the bottom bar's, which has no transparent.
    final materials = tester
        .widgetList<Select<BarMaterial>>(find.byType(Select<BarMaterial>))
        .toList();
    expect(materials, hasLength(2));
    expect(materials.first.onChanged, isNotNull);
    expect(materials.first.options, hasLength(4));
    expect(materials.last.onChanged, isNull);
    expect(materials.last.options, hasLength(3));
    expect(
      tester
          .widget<SegmentedControl<SliverScroll>>(
            find.byType(SegmentedControl<SliverScroll>),
          )
          .onChanged,
      isNull,
    );

    // A scrim is a transparent bar's, which has no surface without one.
    expect(switchEnabled('Scrim'), isFalse);
    configOf(tester).value = configOf(
      tester,
    ).value.copyWith(material: BarMaterial.transparent);
    await settle(tester);
    expect(switchEnabled('Scrim'), isTrue);
    expect(switchEnabled('Surface only when scrolled'), isFalse);
    expect(
      tester
          .widget<AppBar>(
            find.descendant(of: topPage, matching: find.byType(AppBar)),
          )
          .scrim,
      isNull,
    );
    configOf(tester).value = configOf(tester).value.copyWith(scrim: true);
    await settle(tester);
    expect(switchEnabled('Surface only when scrolled'), isTrue);
    final transparent = tester.widget<AppBar>(
      find.descendant(of: topPage, matching: find.byType(AppBar)),
    );
    expect(transparent.variant, AppBarVariant.transparent);
    expect(transparent.scrim, isNotNull);

    // A Liquid Glass bar's edge comes with the scroll, unless the picture
    // is behind the bar: then the bar can keep it at rest.
    configOf(tester).value = configOf(
      tester,
    ).value.copyWith(material: BarMaterial.liquid, picture: false);
    await settle(tester);
    expect(switchEnabled('Scrim'), isFalse);
    expect(switchEnabled('Surface only when scrolled'), isFalse);
    configOf(tester).value = configOf(tester).value.copyWith(picture: true);
    await settle(tester);
    expect(switchEnabled('Surface only when scrolled'), isTrue);
    // A bar that follows the app is glass where the app is: the same.
    configOf(tester).value = configOf(tester).value.copyWith(
      material: BarMaterial.app,
      glass: AppGlass.on,
      picture: false,
    );
    await settle(tester);
    expect(switchEnabled('Surface only when scrolled'), isFalse);
    configOf(tester).value = configOf(tester).value.copyWith(
      glass: AppGlass.off,
    );
    await settle(tester);
    expect(switchEnabled('Surface only when scrolled'), isTrue);
    configOf(tester).value = configOf(
      tester,
    ).value.copyWith(material: BarMaterial.filled, picture: true);
    await settle(tester);

    // A sliver bar with a large title: no floating, and no fill to delay.
    configOf(tester).value = configOf(
      tester,
    ).value.copyWith(topBar: TopBar.sliverAppBar);
    await settle(tester);
    expect(switchEnabled('Large title'), isTrue);
    expect(switchEnabled('Gradient under the title'), isTrue);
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

  testWidgets("each bar's own material is its own Liquid Glass mode, over "
      "the app's: the top bar's parameter, the bottom bar's theme", (
    tester,
  ) async {
    await pumpApp(
      tester,
      size: phoneSize,
      config: const DemoConfig(topBar: TopBar.appBar, picture: false),
    );
    LiquidGlassMode? top() => tester
        .widget<AppBar>(
          find.descendant(of: topPage, matching: find.byType(AppBar)),
        )
        .liquidGlass;
    LiquidGlassMode? bottom(Type bar) => Theme.of(
      tester.element(find.byType(bar)),
    ).bottomNavigationBarTheme.liquidGlass;
    // Both follow the app.
    expect(top(), isNull);
    expect(bottom(BottomNavigationBar), isNull);

    for (final material in BarMaterial.forBottomBar) {
      configOf(tester).value = configOf(tester).value.copyWith(
        bottomMaterial: material,
        glass: AppGlass.on,
      );
      await settle(tester);
      // The top bar still follows the app.
      expect(top(), isNull);
      expect(bottom(BottomNavigationBar), material.mode);
    }
    // A toolbar reads the same theme.
    configOf(tester).value = configOf(tester).value.copyWith(
      bottom: BottomKind.toolbar,
      bottomMaterial: BarMaterial.filled,
      material: BarMaterial.liquid,
    );
    await settle(tester);
    expect(bottom(Toolbar), LiquidGlassMode.never);
    expect(top(), LiquidGlassMode.always);
    expect(tester.takeException(), isNull);
  });

  test('a link sets the demo up', () {
    final config = DemoConfig.fromQuery({
      'top': 'appBar',
      'picture': '0',
      'material': 'liquid',
      'bottomMaterial': 'filled',
      'scrim': 'dark',
      'edge': '0',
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
    expect(config.material, BarMaterial.liquid);
    expect(config.bottomMaterial, BarMaterial.filled);
    // A link from when the scrim was a choice of two: the switch's default.
    expect(config.scrim, isFalse);
    expect(config.webScrollEdge, isFalse);
    // A bottom bar has no transparent variant.
    expect(
      DemoConfig.fromQuery(const {
        'bottomMaterial': 'transparent',
      }).bottomMaterial,
      BarMaterial.app,
    );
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
      gradient: true,
      material: BarMaterial.transparent,
      scrim: true,
      bottomMaterial: BarMaterial.liquid,
      webScrollEdge: false,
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
    expect(config.toQuery(), hasLength(23));
    expect(config.toQuery()['material'], 'transparent');
    expect(config.toQuery()['scrim'], '1');
    expect(config.toQuery()['bottomMaterial'], 'liquid');
    expect(DemoConfig.fromQuery(config.toQuery()), config);
    expect(const DemoConfig(fab: true).toQuery(), {'fab': '1'});
  });
}
