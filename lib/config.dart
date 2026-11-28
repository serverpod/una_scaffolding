import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// What sits across the top of the demo screen.
enum TopBar {
  none('None'),
  appBar('App bar'),
  sliver('Sliver'),
  large('Large');

  const TopBar(this.label);

  final String label;

  /// Whether the bar is a `SliverAppBar` in the page's scroll view rather
  /// than the scaffold's `appBar`.
  bool get isSliver => this == sliver || this == large;
}

/// How the top bar is drawn: its own `liquidGlass` mode.
enum BarMaterial {
  /// una's own bar (`LiquidGlassMode.never`).
  filled('Filled', LiquidGlassMode.never),

  /// No mode of its own: the app's Liquid Glass setting decides.
  app('Follow app', null),

  /// Liquid Glass everywhere (`LiquidGlassMode.always`).
  liquid('Liquid Glass', LiquidGlassMode.always);

  const BarMaterial(this.label, this.mode);

  final String label;
  final LiquidGlassMode? mode;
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
  between('Between', NavigationActionPlacement.between),
  detached('Detached', NavigationActionPlacement.detached);

  const ActionKind(this.label, this.placement);

  final String label;
  final NavigationActionPlacement? placement;
}

/// What the page shows.
enum ContentKind {
  rows('Rows'),
  cards('Cards'),
  article('Article');

  const ContentKind(this.label);

  final String label;
}

/// How the demo screen is shown on a wide window.
enum ViewMode {
  phone('Phone'),
  full('Full size');

  const ViewMode(this.label);

  final String label;
}

/// The app's Liquid Glass setting, `ThemeData.liquidGlass.mode`.
enum AppGlass {
  auto('Auto', LiquidGlassMode.auto),
  on('On', LiquidGlassMode.always),
  off('Off', LiquidGlassMode.never);

  const AppGlass(this.label, this.mode);

  final String label;
  final LiquidGlassMode mode;
}

/// Everything the controls change, in one immutable value.
@immutable
class DemoConfig {
  const DemoConfig({
    this.topBar = TopBar.large,
    this.picture = true,
    this.pinPicture = true,
    this.material = BarMaterial.liquid,
    this.webScrollEdge = false,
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
    this.content = ContentKind.rows,
    this.dark = false,
    this.glass = AppGlass.auto,
    this.viewport = ViewMode.phone,
  });

  final TopBar topBar;

  /// A photograph at the top of the page: under an `AppBar` or no bar, the
  /// page's first item; under a large bar, its `background`.
  final bool picture;

  /// Whether a large bar's picture stays behind the collapsed toolbar.
  final bool pinPicture;

  final BarMaterial material;

  /// `LiquidGlassTheme.webScrollEdge`.
  final bool webScrollEdge;

  /// `AppBarSurfaceBehavior.whenScrolled` rather than `always`.
  final bool whenScrolled;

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

  final ContentKind content;

  final bool dark;
  final AppGlass glass;
  final ViewMode viewport;

  DemoConfig copyWith({
    TopBar? topBar,
    bool? picture,
    bool? pinPicture,
    BarMaterial? material,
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
    ContentKind? content,
    bool? dark,
    AppGlass? glass,
    ViewMode? viewport,
  }) => DemoConfig(
    topBar: topBar ?? this.topBar,
    picture: picture ?? this.picture,
    pinPicture: pinPicture ?? this.pinPicture,
    material: material ?? this.material,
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
    content: content ?? this.content,
    dark: dark ?? this.dark,
    glass: glass ?? this.glass,
    viewport: viewport ?? this.viewport,
  );

  /// A configuration from a link's query: each control by its name, an
  /// option by its own name (`?top=large&picture=1&bottom=toolbar`).
  /// Anything missing or not understood keeps the default.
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

    return DemoConfig(
      topBar: pick('top', TopBar.values, d.topBar),
      picture: flag('picture', d.picture),
      pinPicture: flag('pin', d.pinPicture),
      material: pick('material', BarMaterial.values, d.material),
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
      content: pick('content', ContentKind.values, d.content),
      dark: flag('dark', d.dark),
      glass: pick('glass', AppGlass.values, d.glass),
      viewport: pick('view', ViewMode.values, d.viewport),
    );
  }

  /// The same screen with the look and the viewport kept: what "Reset"
  /// goes back to.
  DemoConfig reset() =>
      DemoConfig(dark: dark, glass: glass, viewport: viewport);

  List<Object?> get _fields => [
    topBar,
    picture,
    pinPicture,
    material,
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
    content,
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

/// The configuration every part of the app reads: the shell, the controls
/// and the demo screen inside its own navigator.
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
