import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';

/// Every control, in sections: what is across the top, how it is drawn,
/// what is along the bottom, what floats or slides in, and how it all
/// looks. A control that cannot change the screen as it is configured is
/// disabled, and says what it is for.
///
/// It reads and writes the [DemoScope]'s configuration, so it can live in
/// the docked panel or in a sheet over the demo alike. [showViewport] adds
/// the choice between a phone frame and the full area, which only a wide
/// window has.
class Controls extends StatelessWidget {
  const Controls({this.showViewport = false, super.key});

  final bool showViewport;

  @override
  Widget build(BuildContext context) {
    final notifier = DemoScope.notifierOf(context);
    final c = notifier.value;
    void set(DemoConfig next) => notifier.value = next;

    final sliver = c.topBar == TopBar.sliverAppBar;
    final large = c.isLarge;
    // Whether the bar asks for Liquid Glass outright, and whether the
    // picture is behind it: under a small bar it is the page's first item.
    final barIsGlass = c.material == BarMaterial.liquid;
    final behindBar = c.picture && !large && c.topBar != TopBar.none;
    final tabBar = c.bottom == BottomKind.tabBar;
    // Where the app's bars are Liquid Glass: on Apple platforms by
    // default, everywhere when the app asks for it.
    final appGlass = switch (c.glass) {
      AppGlass.on => true,
      AppGlass.off => false,
      AppGlass.auto =>
        defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showViewport)
          _Section(
            title: 'View',
            children: [
              _Choice<ViewMode>(
                label: 'Show the screen',
                value: c.viewport,
                values: ViewMode.values,
                labelOf: (v) => v.label,
                onChanged: (v) => set(c.copyWith(viewport: v)),
              ),
            ],
          ),
        _Section(
          title: 'Top bar',
          hint:
              'Each page is its own Scaffold, with its own bar. A pushed '
              'page\'s bar shows the back button by itself.',
          children: [
            _Pick<TopBar>(
              label: 'Widget',
              hint: switch (c.topBar) {
                TopBar.none =>
                  'No bar on a destination\'s first page: it runs up under '
                      'the status bar. A pushed page keeps an AppBar for '
                      'its back button.',
                TopBar.appBar =>
                  'Scaffold.appBar, laid over the page, which scrolls '
                      'beneath it.',
                TopBar.sliverAppBar =>
                  'The first sliver of the page\'s CustomScrollView: it '
                      'moves with the page.',
              },
              value: c.topBar,
              options: {for (final v in TopBar.values) v: v.label},
              onChanged: (v) => set(c.copyWith(topBar: v)),
            ),
            _Switches(
              children: [
                SwitchListTile(
                  subtitleMaxLines: 3,
                  title: const Text('Large title'),
                  subtitle: const Text(
                    'SliverAppBar.large: a large title under the toolbar '
                    'that collapses into it.',
                  ),
                  enabled: sliver,
                  value: c.largeTitle,
                  onChanged: (v) => set(c.copyWith(largeTitle: v)),
                ),
              ],
            ),
            _Choice<SliverScroll>(
              label: 'Scrolling',
              hint: sliver
                  ? switch (c.effectiveScrolling) {
                      SliverScroll.pinned =>
                        'pinned: the toolbar stays at the top.',
                      SliverScroll.floating =>
                        'floating: it scrolls away and comes back as soon '
                            'as the page is scrolled back.',
                      SliverScroll.unpinned =>
                        'pinned: false: it scrolls away with the page.',
                    }
                  : 'For a SliverAppBar.',
              value: c.effectiveScrolling,
              values: SliverScroll.values,
              labelOf: (v) => v.label,
              // A large title cannot float.
              enabledOf: (v) => v != SliverScroll.floating || !large,
              onChanged: sliver ? (v) => set(c.copyWith(scrolling: v)) : null,
            ),
            _Pick<BarBottom>(
              label: 'Under the toolbar',
              hint: c.topBar == TopBar.none
                  ? 'For a bar: the bar\'s bottom takes any widget.'
                  : switch (c.under) {
                      BarBottom.none =>
                        'The bar\'s bottom takes any widget, on each '
                            'destination\'s first page.',
                      BarBottom.searchField =>
                        'bottom: SearchField. It filters the page'
                            '${large ? ', and stays as the title collapses' : ''}.',
                      _ =>
                        'bottom: ${c.under.label}. It picks what the page '
                            'shows${large ? ', and stays as the title collapses' : ''}.',
                    },
              value: c.under,
              options: {for (final v in BarBottom.values) v: v.label},
              onChanged: c.topBar == TopBar.none
                  ? null
                  : (v) => set(c.copyWith(under: v)),
            ),
            _Switches(
              children: [
                SwitchListTile(
                  subtitleMaxLines: 3,
                  title: const Text('Picture at the top'),
                  subtitle: Text(
                    large
                        ? 'The large bar\'s background.'
                        : sliver
                        ? 'A photo as the page\'s first item, behind the '
                              'bar: SliverAppBar.overlapsContent.'
                        : 'A photo as the page\'s first item, behind the '
                              'bar.',
                  ),
                  value: c.picture,
                  onChanged: (v) => set(c.copyWith(picture: v)),
                ),
                SwitchListTile(
                  subtitleMaxLines: 4,
                  title: const Text('Surface only when scrolled'),
                  subtitle: Text(
                    large
                        ? 'A large title is bare until it collapses.'
                        : barIsGlass && !behindBar
                        ? 'A Liquid Glass bar is bare until the page moves '
                              'under it, unless the page starts under it: '
                              'turn the picture on.'
                        : barIsGlass
                        ? 'AppBarSurfaceBehavior.whenScrolled. Off, the '
                              'bar says always: over the picture, the '
                              'scroll edge shows at rest too.'
                        : 'AppBarSurfaceBehavior.whenScrolled: bare until '
                              'the page moves under it.',
                  ),
                  enabled: !large && (!barIsGlass || behindBar),
                  value: (barIsGlass && !behindBar && !large) || c.whenScrolled,
                  onChanged: (v) => set(c.copyWith(whenScrolled: v)),
                ),
              ],
            ),
          ],
        ),
        _Section(
          title: 'Top bar material',
          children: [
            _Pick<BarMaterial>(
              label: 'Material',
              hint: switch (c.material) {
                BarMaterial.filled =>
                  'Una kit\'s own bar: LiquidGlassMode.never.',
                BarMaterial.transparent =>
                  'AppBarVariant.transparent: no fill and no blur, the '
                      'page under a scrim. Liquid Glass\'s scroll edge '
                      'without the glass.',
                BarMaterial.app =>
                  'The app\'s Liquid Glass setting decides, on a phone or '
                      'tablet. In a browser the glass bar is solid unless '
                      'LiquidGlassTheme.webScrollEdge is on.',
                BarMaterial.liquid =>
                  'LiquidGlassMode.always: no fill, buttons on capsules of '
                      'glass, on any platform.',
              },
              value: c.material,
              options: {for (final v in BarMaterial.values) v: v.label},
              onChanged: (v) => set(c.copyWith(material: v)),
            ),
            _Choice<BarScrim>(
              label: 'Scrim',
              hint: c.material == BarMaterial.transparent
                  ? switch (c.scrim) {
                      BarScrim.page =>
                        'The default: the page colour, fading out a little '
                            'below the bar.',
                      BarScrim.dark =>
                        'AppBarTheme.scrim: a gradient of your own, here '
                            'dark under a light title.',
                    }
                  : 'For a transparent bar: AppBarTheme.scrim.',
              value: c.scrim,
              values: BarScrim.values,
              labelOf: (v) => v.label,
              onChanged: c.material == BarMaterial.transparent
                  ? (v) => set(c.copyWith(scrim: v))
                  : null,
            ),
            _Switches(
              children: [
                SwitchListTile(
                  subtitleMaxLines: 3,
                  title: const Text('Soft edge on the web'),
                  subtitle: Text(
                    c.material == BarMaterial.app
                        ? 'LiquidGlassTheme.webScrollEdge: in a browser, a '
                              'glass bar that follows the app is solid '
                              'without it.'
                        : 'For a bar that follows the app: a Liquid Glass '
                              'bar has the edge anyway, a filled or '
                              'transparent one never.',
                  ),
                  enabled: c.material == BarMaterial.app,
                  value: c.webScrollEdge,
                  onChanged: (v) => set(c.copyWith(webScrollEdge: v)),
                ),
              ],
            ),
          ],
        ),
        _Section(
          title: 'Bottom',
          hint:
              'The app\'s Scaffold, the StatefulShellRoute\'s: it stays put '
              'while pages are pushed in its body.',
          children: [
            _Pick<BottomKind>(
              label: 'Along the bottom',
              hint: switch (c.bottom) {
                BottomKind.none => 'Nothing: the page runs to the bottom edge.',
                BottomKind.tabBar =>
                  'BottomNavigationBar: one tab per StatefulShellBranch, '
                      'each with its own stack. Tap the selected tab to go '
                      'back to its first page.',
                BottomKind.toolbar => 'Toolbar: actions on what is showing.',
                BottomKind.footer =>
                  'Scaffold.footer: it rides above the keyboard.',
              },
              value: c.bottom,
              options: const {
                BottomKind.none: 'None',
                BottomKind.tabBar: 'BottomNavigationBar',
                BottomKind.toolbar: 'Toolbar',
                BottomKind.footer: 'Footer with buttons',
              },
              onChanged: (v) => set(c.copyWith(bottom: v)),
            ),
            _Choice<ActionKind>(
              label: 'Primary action',
              hint: appGlass && c.floating
                  ? 'NavigationAction. On the floating Liquid Glass bar it '
                        'is always beside the tabs.'
                  : 'NavigationAction, between the tabs or on a disc of '
                        'its own.',
              value: appGlass && c.floating && c.action == ActionKind.between
                  ? ActionKind.detached
                  : c.action,
              values: ActionKind.values,
              labelOf: (v) => v.label,
              enabledOf: (v) =>
                  v != ActionKind.between || !(appGlass && c.floating),
              onChanged: tabBar ? (v) => set(c.copyWith(action: v)) : null,
            ),
            _Switches(
              children: [
                SwitchListTile(
                  subtitleMaxLines: 3,
                  title: const Text('Floating'),
                  subtitle: const Text('A pill over the page, or docked.'),
                  enabled: tabBar || c.bottom == BottomKind.toolbar,
                  value: c.floating,
                  onChanged: (v) => set(c.copyWith(floating: v)),
                ),
                SwitchListTile(
                  subtitleMaxLines: 3,
                  title: const Text('Labels'),
                  subtitle: const Text('Each tab\'s name under its icon.'),
                  enabled: tabBar,
                  value: c.labels,
                  onChanged: (v) => set(c.copyWith(labels: v)),
                ),
              ],
            ),
          ],
        ),
        _Section(
          title: 'Extras',
          hint:
              'The banner is each page\'s; the rest belongs to the app\'s '
              'Scaffold.',
          children: [
            _Switches(
              children: [
                SwitchListTile(
                  subtitleMaxLines: 3,
                  title: const Text('Floating action button'),
                  subtitle: const Text('Kept clear of the bars below it.'),
                  value: c.fab,
                  onChanged: (v) => set(c.copyWith(fab: v)),
                ),
                SwitchListTile(
                  subtitleMaxLines: 3,
                  title: const Text('Drawer'),
                  subtitle: const Text(
                    'The app\'s, with its destinations: a page\'s bar finds '
                    'it for its menu button.',
                  ),
                  value: c.drawer,
                  onChanged: (v) => set(c.copyWith(drawer: v)),
                ),
                SwitchListTile(
                  subtitleMaxLines: 3,
                  title: const Text('End drawer'),
                  subtitle: const Text('From each page\'s filter button.'),
                  value: c.endDrawer,
                  onChanged: (v) => set(c.copyWith(endDrawer: v)),
                ),
                SwitchListTile(
                  subtitleMaxLines: 3,
                  title: const Text('Banner'),
                  subtitle: const Text(
                    'Scaffold.banner: an Alert under each page\'s bar.',
                  ),
                  value: c.banner,
                  onChanged: (v) => set(c.copyWith(banner: v)),
                ),
                SwitchListTile(
                  subtitleMaxLines: 3,
                  title: const Text('Bottom sheet'),
                  subtitle: const Text(
                    'Glass(level: GlassLevel.bar): the bottom bar\'s glass, '
                    'Liquid or frosted.',
                  ),
                  value: c.bottomSheet,
                  onChanged: (v) => set(c.copyWith(bottomSheet: v)),
                ),
              ],
            ),
          ],
        ),
        _Section(
          title: 'Look',
          children: [
            _Choice<bool>(
              label: 'Appearance',
              value: c.dark,
              values: const [false, true],
              labelOf: (dark) => dark ? 'Dark' : 'Light',
              onChanged: (v) => set(c.copyWith(dark: v)),
            ),
            _Choice<AppGlass>(
              label: 'Liquid Glass',
              hint:
                  'ThemeData.liquidGlass.mode. Auto is Liquid Glass on iOS '
                  'and macOS only.',
              value: c.glass,
              values: AppGlass.values,
              labelOf: (v) => v.label,
              onChanged: (v) => set(c.copyWith(glass: v)),
            ),
          ],
        ),
      ],
    );
  }
}

/// A heading, an optional line under it, and the controls below them.
class _Section extends StatelessWidget {
  const _Section({required this.title, this.hint, required this.children});

  final String title;
  final String? hint;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gap = theme.layoutTheme.gap;
    return Padding(
      padding: EdgeInsets.only(bottom: gap(GapSize.xl)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap(GapSize.md),
        children: [
          Text(
            theme.style.overline.applyCase(title),
            style: theme.textTheme.caption.copyWith(
              fontWeight: FontWeight.w600,
              letterSpacing: .06 * 12,
            ),
          ),
          if (hint != null) Text(hint!, style: theme.textTheme.caption),
          ...children,
        ],
      ),
    );
  }
}

/// A label, an optional line under it, and [control] below them.
class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, this.hint, required this.control});

  final String label;
  final String? hint;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gap = theme.layoutTheme.gap;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: theme.textTheme.small.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
        SizedBox(height: gap(GapSize.sm)),
        Semantics(label: label, child: control),
        if (hint != null) ...[
          SizedBox(height: gap(GapSize.xs)),
          Text(hint!, style: theme.textTheme.caption),
        ],
      ],
    );
  }
}

/// A choice of a few, as a segmented control across the width.
class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.label,
    this.hint,
    required this.value,
    required this.values,
    required this.labelOf,
    this.enabledOf,
    required this.onChanged,
  });

  final String label;
  final String? hint;
  final T value;
  final List<T> values;
  final String Function(T) labelOf;

  /// Whether a segment can be chosen as the screen is; null for all.
  final bool Function(T)? enabledOf;

  /// Null when the choice does not apply to the screen as it is.
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    return _Labelled(
      label: label,
      hint: hint,
      control: SegmentedControl<T>(
        expand: true,
        value: value,
        onChanged: onChanged,
        segments: [
          for (final v in values)
            Segment(
              value: v,
              label: Text(labelOf(v)),
              enabled: enabledOf?.call(v) ?? true,
            ),
        ],
      ),
    );
  }
}

/// A choice of several with longer names, as a select.
class _Pick<T> extends StatelessWidget {
  const _Pick({
    required this.label,
    this.hint,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String? hint;
  final T value;
  final Map<T, String> options;

  /// Null when the choice does not apply to the screen as it is.
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    return _Labelled(
      label: label,
      hint: hint,
      control: Select<T>(
        value: value,
        onChanged: onChanged == null
            ? null
            : (v) {
                if (v != null) onChanged!(v);
              },
        options: [
          for (final MapEntry(:key, :value) in options.entries)
            SelectOption(value: key, label: value),
        ],
      ),
    );
  }
}

/// Switches, as rows of one section card.
class _Switches extends StatelessWidget {
  const _Switches({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      ListSection(margin: EdgeInsets.zero, children: children);
}
