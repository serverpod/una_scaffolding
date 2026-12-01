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
        expect(find.byType(UnaFloatingActionButton), findsOneWidget);

        // The drawers are the app's own scaffold's, around the pages.
        final scaffold = tester.state<UnaScaffoldState>(
          find
              .descendant(
                of: find.byType(AppShell),
                matching: find.byType(UnaScaffold),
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
            of: find.byType(UnaAlert),
            matching: find.byType(UnaIconButton),
          ),
        );
        await settle(tester, frames: 40);
        expect(configOf(tester).value.banner, isFalse);
        expect(find.text('You are offline'), findsNothing);

        // A button with nowhere to go answers with a toast.
        await tester.tap(find.byType(UnaFloatingActionButton));
        await settle(tester);
        expect(find.byType(UnaToast), findsOneWidget);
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
    expect(find.byType(UnaSheet), findsOneWidget);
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
        glass: AppGlass.off,
        bottom: BottomKind.footer,
      ),
    );
    bool switchEnabled(String title) => tester
        .widget<UnaSwitchListTile>(
          find.ancestor(
            of: find.text(title),
            matching: find.byType(UnaSwitchListTile),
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
    // Only the bottom bar has a material of its own, over the app's.
    final material = tester.widget<UnaSelect<BarMaterial>>(
      find.byType(UnaSelect<BarMaterial>),
    );
    expect(material.onChanged, isNull);
    expect(material.options, hasLength(3));
    UnaSegmentedControl<bool> transparency() => tester
        .widgetList<UnaSegmentedControl<bool>>(
          find.byType(UnaSegmentedControl<bool>),
        )
        .first;
    expect(transparency().onChanged, isNotNull);
    expect(
      tester
          .widget<UnaSegmentedControl<SliverScroll>>(
            find.byType(UnaSegmentedControl<SliverScroll>),
          )
          .onChanged,
      isNull,
    );

    // A custom builder has no surface of the bar's own: nothing to be
    // translucent, nothing to wait for the scroll. It is told the scroll.
    UnaAppBar bar() => tester.widget<UnaAppBar>(
      find.descendant(of: topPage, matching: find.byType(UnaAppBar)),
    );
    expect(bar().surfaceBuilder, isNull);
    expect(bar().title, isNotNull);
    configOf(tester).value = configOf(
      tester,
    ).value.copyWith(kind: BarKind.custom);
    await settle(tester);
    expect(bar().surfaceBuilder, isNotNull);
    expect(bar().title, isNotNull);
    expect(transparency().onChanged, isNull);
    expect(switchEnabled('Surface only when scrolled'), isFalse);

    // Without a title: only the buttons. On translucent Liquid Glass that
    // is the soft edge, which comes with the scroll by itself.
    configOf(tester).value = configOf(
      tester,
    ).value.copyWith(kind: BarKind.untitled);
    await settle(tester);
    expect(bar().surfaceBuilder, isNull);
    expect(bar().title, isNull);
    expect(transparency().onChanged, isNotNull);
    expect(switchEnabled('Surface only when scrolled'), isTrue);
    configOf(tester).value = configOf(
      tester,
    ).value.copyWith(glass: AppGlass.on);
    await settle(tester);
    expect(switchEnabled('Surface only when scrolled'), isFalse);
    configOf(tester).value = configOf(
      tester,
    ).value.copyWith(translucent: false);
    await settle(tester);
    expect(bar().translucent, isFalse);
    expect(switchEnabled('Surface only when scrolled'), isTrue);
    // A large title is a bar with a title's.
    configOf(tester).value = configOf(
      tester,
    ).value.copyWith(topBar: TopBar.sliverAppBar);
    await settle(tester);
    expect(switchEnabled('Large title'), isFalse);
    expect(configOf(tester).value.isLarge, isFalse);
    // Off Liquid Glass a sliver bar with no title is only its buttons
    // until the page scrolls, whatever the switch says.
    expect(switchEnabled('Surface only when scrolled'), isTrue);
    configOf(tester).value = configOf(
      tester,
    ).value.copyWith(glass: AppGlass.off);
    await settle(tester);
    expect(switchEnabled('Surface only when scrolled'), isFalse);
    configOf(tester).value = configOf(tester).value.copyWith(
      topBar: TopBar.appBar,
      kind: BarKind.titled,
      glass: AppGlass.off,
      translucent: true,
    );
    await settle(tester);

    // A sliver bar with a large title: no floating, and no fill to delay.
    configOf(tester).value = configOf(
      tester,
    ).value.copyWith(topBar: TopBar.sliverAppBar);
    await settle(tester);
    expect(switchEnabled('Large title'), isTrue);
    expect(switchEnabled('Gradient under the title'), isTrue);
    expect(switchEnabled('Surface only when scrolled'), isFalse);
    final scrolling = tester.widget<UnaSegmentedControl<SliverScroll>>(
      find.byType(UnaSegmentedControl<SliverScroll>),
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
          .widget<UnaSelect<BarBottom>>(find.byType(UnaSelect<BarBottom>))
          .onChanged,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets("the bottom bar's own material is its theme's Liquid Glass "
      "mode, over the app's; the top bar follows the app, and takes the "
      'transparency', (tester) async {
    await pumpApp(
      tester,
      size: phoneSize,
      config: const DemoConfig(topBar: TopBar.appBar, picture: false),
    );
    UnaAppBar top() => tester.widget<UnaAppBar>(
      find.descendant(of: topPage, matching: find.byType(UnaAppBar)),
    );
    LiquidGlassMode? bottom(Type bar) => UnaTheme.of(
      tester.element(find.byType(bar)),
    ).bottomNavigationBarTheme.liquidGlass;
    // Both follow the app.
    expect(top().liquidGlass, isNull);
    expect(top().translucent, isTrue);
    expect(bottom(UnaBottomNavigationBar), isNull);

    for (final material in BarMaterial.values) {
      configOf(tester).value = configOf(tester).value.copyWith(
        bottomMaterial: material,
        glass: AppGlass.on,
      );
      await settle(tester);
      // The top bar still follows the app.
      expect(top().liquidGlass, isNull);
      expect(bottom(UnaBottomNavigationBar), material.mode);
    }
    // A toolbar reads the same theme; the transparency is the top bar's.
    configOf(tester).value = configOf(tester).value.copyWith(
      bottom: BottomKind.toolbar,
      bottomMaterial: BarMaterial.filled,
      translucent: false,
    );
    await settle(tester);
    expect(bottom(UnaToolbar), LiquidGlassMode.never);
    expect(top().liquidGlass, isNull);
    expect(top().translucent, isFalse);
    expect(tester.takeException(), isNull);
  });

  test('a link sets the demo up', () {
    final config = DemoConfig.fromQuery({
      'top': 'appBar',
      'picture': '0',
      'kind': 'untitled',
      'translucent': '0',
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
    expect(config.kind, BarKind.untitled);
    expect(config.translucent, isFalse);
    expect(config.bottomMaterial, BarMaterial.filled);
    expect(config.webScrollEdge, isFalse);
    // Links from when the top bar had a material of its own: Liquid Glass
    // on or off for the app, unless the link says; a transparent bar is a
    // custom builder. The scrim is gone, and ignored.
    expect(
      DemoConfig.fromQuery(const {'material': 'liquid'}).glass,
      AppGlass.on,
    );
    expect(
      DemoConfig.fromQuery(const {'material': 'filled'}).glass,
      AppGlass.off,
    );
    expect(
      DemoConfig.fromQuery(const {'material': 'liquid', 'glass': 'off'}).glass,
      AppGlass.off,
    );
    final transparent = DemoConfig.fromQuery(const {
      'material': 'transparent',
      'scrim': '1',
    });
    expect(transparent.kind, BarKind.custom);
    expect(transparent.glass, AppGlass.off);
    expect(DemoConfig.fromQuery(const {'material': 'app'}), const DemoConfig());
    // A bottom bar never had a transparent material.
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
      kind: BarKind.custom,
      largeTitle: false,
      scrolling: SliverScroll.floating,
      under: BarBottom.chipGroup,
      picture: false,
      gradient: true,
      translucent: false,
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
    expect(config.toQuery()['kind'], 'custom');
    expect(config.toQuery()['translucent'], '0');
    expect(config.toQuery()['bottomMaterial'], 'liquid');
    expect(DemoConfig.fromQuery(config.toQuery()), config);
    expect(const DemoConfig(fab: true).toQuery(), {'fab': '1'});
  });
}
