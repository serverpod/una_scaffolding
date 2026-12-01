import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The top bar of a destination's first page: the widget it is.
enum TopBar {
  none('None'),

  /// `UnaScaffold.appBar`: laid over the page, which scrolls beneath it.
  appBar('UnaAppBar'),

  /// The page's first sliver: it can carry a large title, scroll away or
  /// float back.
  sliverAppBar('UnaSliverAppBar');

  const TopBar(this.label);

  final String label;
}

/// What a top bar is, of the three kinds there are.
enum BarKind {
  /// A title on the bar, which stands on a surface.
  titled('With title'),

  /// Only the buttons.
  untitled('Without title'),

  /// A title and buttons over a background of the app's own
  /// (`surfaceBuilder`).
  custom('Custom builder');

  const BarKind(this.label);

  final String label;
}

/// How a `UnaSliverAppBar` moves with the page: its `pinned` and `floating`.
enum SliverScroll {
  pinned('Pinned', isPinned: true),
  floating('Floating', isFloating: true),
  unpinned('Unpinned');

  const SliverScroll(
    this.label, {
    this.isPinned = false,
    this.isFloating = false,
  });

  final String label;

  /// `UnaSliverAppBar.pinned`.
  final bool isPinned;

  /// `UnaSliverAppBar.floating`.
  final bool isFloating;
}

/// What sits under the bar's toolbar, in its `bottom`: any widget. The
/// first three choose what the page shows; the search field filters it.
enum BarBottom {
  none('Nothing'),
  tabBar('UnaTabBar'),
  segmentedControl('UnaSegmentedControl'),
  chipGroup('UnaChipGroup'),
  searchField('UnaSearchField');

  const BarBottom(this.label);

  final String label;

  /// Whether it picks one of the page's views.
  bool get chooses =>
      this == tabBar || this == segmentedControl || this == chipGroup;
}

/// The bottom bar's own material, over the app's Liquid Glass setting:
/// its theme's `liquidGlass` mode.
enum BarMaterial {
  /// No mode of its own: the app's Liquid Glass setting decides.
  app('Follow app', null),

  /// una's own bar (`LiquidGlassMode.never`).
  filled('Filled', LiquidGlassMode.never),

  /// Liquid Glass everywhere (`LiquidGlassMode.always`).
  liquid('Liquid Glass', LiquidGlassMode.always);

  const BarMaterial(this.label, this.mode);

  final String label;
  final LiquidGlassMode? mode;

  /// Whether a bar of this material is Liquid Glass where the app's
  /// setting makes glass [appGlass].
  bool isGlass({required bool appGlass}) =>
      this == liquid || (this == app && appGlass);
}

/// What sits along the bottom of the demo screen.
enum BottomKind {
  none('None'),
  tabBar('Tab bar'),
  toolbar('Toolbar'),
  footer('Footer');

  const BottomKind(this.label);

  final String label;
}

/// Where the tab bar's primary action goes, if it has one.
enum ActionKind {
  none('None', null),
  between('Between', UnaNavigationActionPlacement.between),
  detached('Detached', UnaNavigationActionPlacement.detached);

  const ActionKind(this.label, this.placement);

  final String label;
  final UnaNavigationActionPlacement? placement;
}

/// How the demo screen is shown on a wide window.
enum ViewMode {
  phone('Phone'),
  full('Full size');

  const ViewMode(this.label);

  final String label;
}

/// The app's Liquid Glass setting, `UnaThemeData.liquidGlass.mode`.
enum AppGlass {
  auto('Auto', LiquidGlassMode.auto),
  on('On', LiquidGlassMode.always),
  off('Off', LiquidGlassMode.never);

  const AppGlass(this.label, this.mode);

  final String label;
  final LiquidGlassMode mode;
}

/// Everything the controls change, in one immutable value.
///
/// It is also the query of the app's URL ([toQuery], [DemoConfig.fromQuery]),
/// beside the path that says which page is showing, so a shared link
/// reproduces both.
@immutable
class DemoConfig {
  const DemoConfig({
    this.topBar = TopBar.sliverAppBar,
    this.kind = BarKind.titled,
    this.largeTitle = true,
    this.scrolling = SliverScroll.pinned,
    this.under = BarBottom.none,
    this.picture = true,
    this.gradient = false,
    this.translucent = true,
    this.bottomMaterial = BarMaterial.app,
    this.webScrollEdge = true,
    this.whenScrolled = false,
    this.bottom = BottomKind.tabBar,
    this.floating = true,
    this.labels = false,
    this.action = ActionKind.none,
    this.fab = false,
    this.drawer = false,
    this.endDrawer = false,
    this.banner = false,
    this.bottomSheet = false,
    this.dark = false,
    this.glass = AppGlass.auto,
    this.viewport = ViewMode.phone,
  });

  /// The top bar of each destination's first page. A pushed page keeps a
  /// `UnaAppBar` when this is none: its bar carries the back button.
  final TopBar topBar;

  /// Which of the three kinds of top bar it is.
  final BarKind kind;

  /// `UnaSliverAppBar.large` rather than the plain `UnaSliverAppBar`: only a
  /// bar with a title has one.
  final bool largeTitle;

  /// How a `UnaSliverAppBar` moves with the page. A large title cannot float.
  final SliverScroll scrolling;

  /// The widget in the bar's `bottom`, on each destination's first page.
  final BarBottom under;

  /// A photograph at the top of each page: under a large title, the bar's
  /// `background`; otherwise the page's first item.
  final bool picture;

  /// Whether the large bar's picture has a gradient of the app's own over
  /// its lower end, for the white titles to be read on: the bar adds none.
  final bool gradient;

  /// The top bar's `translucent`: frosted where it is on, the bar colour,
  /// opaque, where it is off.
  final bool translucent;

  /// The bottom bar's own material, over the app's Liquid Glass setting:
  /// `UnaBottomNavigationBarTheme.liquidGlass`, which a `UnaToolbar` reads too.
  final BarMaterial bottomMaterial;

  /// `LiquidGlassTheme.webScrollEdge`: on here, so that in a browser a top
  /// bar that follows the app is glass where the app is.
  final bool webScrollEdge;

  /// `UnaAppBarSurfaceBehavior.whenScrolled` rather than `always`.
  final bool whenScrolled;

  /// Whether the top bar is a `UnaSliverAppBar.large`: a sliver bar with a
  /// title, asked for a large one.
  bool get isLarge =>
      topBar == TopBar.sliverAppBar && kind == BarKind.titled && largeTitle;

  /// The sliver bar's movement as it is drawn: a large title that was
  /// asked to float scrolls away.
  SliverScroll get effectiveScrolling =>
      isLarge && scrolling == SliverScroll.floating
      ? SliverScroll.unpinned
      : scrolling;

  final BottomKind bottom;

  /// Whether the tab bar or toolbar floats as a pill.
  final bool floating;

  /// Whether the tab bar shows its labels.
  final bool labels;

  final ActionKind action;

  final bool fab;
  final bool drawer;
  final bool endDrawer;
  final bool banner;
  final bool bottomSheet;

  final bool dark;
  final AppGlass glass;
  final ViewMode viewport;

  DemoConfig copyWith({
    TopBar? topBar,
    BarKind? kind,
    bool? largeTitle,
    SliverScroll? scrolling,
    BarBottom? under,
    bool? picture,
    bool? gradient,
    bool? translucent,
    BarMaterial? bottomMaterial,
    bool? webScrollEdge,
    bool? whenScrolled,
    BottomKind? bottom,
    bool? floating,
    bool? labels,
    ActionKind? action,
    bool? fab,
    bool? drawer,
    bool? endDrawer,
    bool? banner,
    bool? bottomSheet,
    bool? dark,
    AppGlass? glass,
    ViewMode? viewport,
  }) => DemoConfig(
    topBar: topBar ?? this.topBar,
    kind: kind ?? this.kind,
    largeTitle: largeTitle ?? this.largeTitle,
    scrolling: scrolling ?? this.scrolling,
    under: under ?? this.under,
    picture: picture ?? this.picture,
    gradient: gradient ?? this.gradient,
    translucent: translucent ?? this.translucent,
    bottomMaterial: bottomMaterial ?? this.bottomMaterial,
    webScrollEdge: webScrollEdge ?? this.webScrollEdge,
    whenScrolled: whenScrolled ?? this.whenScrolled,
    bottom: bottom ?? this.bottom,
    floating: floating ?? this.floating,
    labels: labels ?? this.labels,
    action: action ?? this.action,
    fab: fab ?? this.fab,
    drawer: drawer ?? this.drawer,
    endDrawer: endDrawer ?? this.endDrawer,
    banner: banner ?? this.banner,
    bottomSheet: bottomSheet ?? this.bottomSheet,
    dark: dark ?? this.dark,
    glass: glass ?? this.glass,
    viewport: viewport ?? this.viewport,
  );

  /// A configuration from a link's query: each control by its name, an
  /// option by its own name (`?top=appBar&picture=0&bottom=toolbar`), a
  /// switch as `1` or `0`. Anything missing or not understood keeps the
  /// default. The names links used before keep working: `top=large` (and
  /// `sliver`) is a `UnaSliverAppBar` with a large title, and `tabs=1` a
  /// `UnaTabBar` under it. The top bar's own material is gone: a link that
  /// asked for `material=liquid` or `filled` turns the app's Liquid Glass
  /// on or off (unless it says `glass` too), and `material=transparent` is
  /// a bar with a custom builder.
  factory DemoConfig.fromQuery(Map<String, String> query) {
    const d = DemoConfig();
    T pick<T extends Enum>(String key, List<T> values, T fallback) {
      final name = query[key];
      for (final value in values) {
        if (value.name == name) return value;
      }
      return fallback;
    }

    bool flag(String key, bool fallback) => switch (query[key]) {
      '1' || 'true' || 'on' || 'yes' => true,
      '0' || 'false' || 'off' || 'no' => false,
      _ => fallback,
    };

    final legacyLarge = query['top'] == 'large' || query['top'] == 'sliver';
    final legacyTabs = flag('tabs', false);
    final legacyMaterial = query['material'];
    final legacyGlass = switch (legacyMaterial) {
      'liquid' => AppGlass.on,
      'filled' || 'transparent' => AppGlass.off,
      _ => d.glass,
    };
    return DemoConfig(
      topBar: legacyLarge
          ? TopBar.sliverAppBar
          : pick('top', TopBar.values, d.topBar),
      kind: pick(
        'kind',
        BarKind.values,
        legacyMaterial == 'transparent' ? BarKind.custom : d.kind,
      ),
      largeTitle: legacyLarge || flag('large', d.largeTitle),
      scrolling: pick('scrolling', SliverScroll.values, d.scrolling),
      under: legacyTabs && !query.containsKey('under')
          ? BarBottom.tabBar
          : pick('under', BarBottom.values, d.under),
      picture: flag('picture', d.picture),
      gradient: flag('gradient', d.gradient),
      translucent: flag('translucent', d.translucent),
      bottomMaterial: pick(
        'bottomMaterial',
        BarMaterial.values,
        d.bottomMaterial,
      ),
      webScrollEdge: flag('edge', d.webScrollEdge),
      whenScrolled: flag('scrolled', d.whenScrolled),
      bottom: pick('bottom', BottomKind.values, d.bottom),
      floating: flag('floating', d.floating),
      labels: flag('labels', d.labels),
      action: pick('action', ActionKind.values, d.action),
      fab: flag('fab', d.fab),
      drawer: flag('drawer', d.drawer),
      endDrawer: flag('endDrawer', d.endDrawer),
      banner: flag('banner', d.banner),
      bottomSheet: flag('sheet', d.bottomSheet),
      dark: flag('dark', d.dark),
      glass: pick('glass', AppGlass.values, legacyGlass),
      viewport: pick('view', ViewMode.values, d.viewport),
    );
  }

  /// The query [DemoConfig.fromQuery] reads back: only what differs from
  /// the default, so a link stays short and the plain path is the default
  /// screen.
  Map<String, String> toQuery() {
    const d = DemoConfig();
    String b(bool on) => on ? '1' : '0';
    return {
      if (topBar != d.topBar) 'top': topBar.name,
      if (kind != d.kind) 'kind': kind.name,
      if (largeTitle != d.largeTitle) 'large': b(largeTitle),
      if (scrolling != d.scrolling) 'scrolling': scrolling.name,
      if (under != d.under) 'under': under.name,
      if (picture != d.picture) 'picture': b(picture),
      if (gradient != d.gradient) 'gradient': b(gradient),
      if (translucent != d.translucent) 'translucent': b(translucent),
      if (bottomMaterial != d.bottomMaterial)
        'bottomMaterial': bottomMaterial.name,
      if (webScrollEdge != d.webScrollEdge) 'edge': b(webScrollEdge),
      if (whenScrolled != d.whenScrolled) 'scrolled': b(whenScrolled),
      if (bottom != d.bottom) 'bottom': bottom.name,
      if (floating != d.floating) 'floating': b(floating),
      if (labels != d.labels) 'labels': b(labels),
      if (action != d.action) 'action': action.name,
      if (fab != d.fab) 'fab': b(fab),
      if (drawer != d.drawer) 'drawer': b(drawer),
      if (endDrawer != d.endDrawer) 'endDrawer': b(endDrawer),
      if (banner != d.banner) 'banner': b(banner),
      if (bottomSheet != d.bottomSheet) 'sheet': b(bottomSheet),
      if (dark != d.dark) 'dark': b(dark),
      if (glass != d.glass) 'glass': glass.name,
      if (viewport != d.viewport) 'view': viewport.name,
    };
  }

  /// The same screen with the look and the viewport kept: what "Start
  /// over" goes back to.
  DemoConfig reset() => DemoConfig(
    dark: dark,
    glass: glass,
    translucent: translucent,
    webScrollEdge: webScrollEdge,
    viewport: viewport,
  );

  List<Object?> get _fields => [
    topBar,
    kind,
    largeTitle,
    scrolling,
    under,
    picture,
    gradient,
    translucent,
    bottomMaterial,
    webScrollEdge,
    whenScrolled,
    bottom,
    floating,
    labels,
    action,
    fab,
    drawer,
    endDrawer,
    banner,
    bottomSheet,
    dark,
    glass,
    viewport,
  ];

  @override
  bool operator ==(Object other) =>
      other is DemoConfig && _listEquals(other._fields, _fields);

  @override
  int get hashCode => Object.hashAll(_fields);

  static bool _listEquals(List<Object?> a, List<Object?> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// The configuration every part of the app reads: the router (for the
/// URL), the chrome, the controls and every page of the demo.
class DemoScope extends InheritedNotifier<ValueNotifier<DemoConfig>> {
  const DemoScope({
    required ValueNotifier<DemoConfig> super.notifier,
    required super.child,
    super.key,
  });

  static ValueNotifier<DemoConfig> notifierOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DemoScope>()!.notifier!;

  /// The configuration, rebuilding [context] when it changes.
  static DemoConfig of(BuildContext context) => notifierOf(context).value;

  /// The notifier, without depending on it: for callbacks.
  static ValueNotifier<DemoConfig> read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DemoScope>()!.notifier!;
}
