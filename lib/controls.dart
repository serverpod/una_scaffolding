import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';

/// Every control, in sections: the style (Liquid Glass, and whether the
/// top bar is translucent), what is across the top, what is along the
/// bottom, what floats or slides in, and how it all looks. A control that
/// cannot change the screen as it is configured is disabled, and says
/// what it is for.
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
    // Whether the app's setting makes glass here, and whether the bottom
    // bar is glass under it and its own override.
    final appGlass = LiquidGlass.isActive(context, c.glass.mode);
    final bottomIsGlass = c.bottomMaterial.isGlass(appGlass: appGlass);
    final tabBar = c.bottom == BottomKind.tabBar;
    final bottomBar = tabBar || c.bottom == BottomKind.toolbar;
    final titled = c.kind == BarKind.titled;
    final custom = c.kind == BarKind.custom;
    // A bar of Liquid Glass with no title, translucent: only its buttons,
    // and the soft scroll edge once the page is under them.
    final softEdge = appGlass && c.translucent && c.kind == BarKind.untitled;
    // Una's own UnaSliverAppBar with no title: only its buttons, as discs,
    // and the bar's surface once the page is under them.
    final bareSliver = sliver && !appGlass && c.kind == BarKind.untitled;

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
          title: 'Style',
          hint:
              'Two settings decide what a top bar with or without a title '
              'stands on.',
          children: [
            _Choice<AppGlass>(
              label: 'Liquid Glass',
              hint:
                  'UnaThemeData.liquidGlass.mode. Auto is Liquid Glass on iOS '
                  'and macOS, natively and in a browser. A top bar is '
                  'glass at the phone and tablet form factors: at a '
                  'desktop\'s it is Una kit\'s own.',
              value: c.glass,
              values: AppGlass.values,
              labelOf: (v) => v.label,
              onChanged: (v) => set(c.copyWith(glass: v)),
            ),
            _Choice<bool>(
              label: 'Transparency',
              hint: custom
                  ? 'UnaAppBar.translucent, the top bar\'s only. A bar with a '
                        'custom builder has no surface of its own to be '
                        'translucent.'
                  : c.translucent
                  ? appGlass
                        ? 'UnaAppBar.translucent, the top bar\'s only. On '
                              'Liquid Glass: frosted glass under a title, '
                              'only the buttons without one.'
                        : 'UnaAppBar.translucent, the top bar\'s only. The '
                              'bar colour over the blurred page, with a '
                              'hairline.'
                  : appGlass
                  ? 'UnaAppBar.translucent, the top bar\'s only. Off: the bar '
                        'colour, opaque, with no hairline on Liquid Glass.'
                  : 'UnaAppBar.translucent, the top bar\'s only. Off: the bar '
                        'colour, opaque, with a hairline.',
              value: c.translucent,
              values: const [true, false],
              labelOf: (on) => on ? 'On' : 'Off',
              onChanged: custom ? null : (v) => set(c.copyWith(translucent: v)),
            ),
            _Pick<BarMaterial>(
              label: 'Bottom bar',
              hint: !bottomBar
                  ? 'For a UnaBottomNavigationBar or a UnaToolbar.'
                  : switch (c.bottomMaterial) {
                      BarMaterial.app =>
                        'No mode of its own: glass where the app is.',
                      BarMaterial.liquid =>
                        'UnaBottomNavigationBarTheme(liquidGlass: '
                            'LiquidGlassMode.always), in a UnaTheme around the '
                            'bar.',
                      BarMaterial.filled =>
                        'UnaBottomNavigationBarTheme(liquidGlass: '
                            'LiquidGlassMode.never), in a UnaTheme around the '
                            'bar.',
                    },
              value: c.bottomMaterial,
              options: {for (final v in BarMaterial.values) v: v.label},
              onChanged: bottomBar
                  ? (v) => set(c.copyWith(bottomMaterial: v))
                  : null,
            ),
            _Switches(
              children: [
                UnaSwitchListTile(
                  subtitleMaxLines: 4,
                  title: const Text('Soft edge on the web'),
                  subtitle: const Text(
                    'LiquidGlassTheme.webScrollEdge. Without it, in a '
                    'browser, a top bar that is glass by Auto is solid.',
                  ),
                  value: c.webScrollEdge,
                  onChanged: (v) => set(c.copyWith(webScrollEdge: v)),
                ),
              ],
            ),
          ],
        ),
        _Section(
          title: 'Top bar',
          hint:
              'Each page is its own UnaScaffold, with its own bar. A '
              'pushed page\'s bar shows the back button by itself.',
          children: [
            _Pick<TopBar>(
              label: 'Widget',
              hint: switch (c.topBar) {
                TopBar.none =>
                  'No bar on a destination\'s first page: it runs up under '
                      'the status bar. A pushed page keeps a UnaAppBar for '
                      'its back button.',
                TopBar.appBar =>
                  'UnaScaffold.appBar, laid over the page, which scrolls '
                      'beneath it.',
                TopBar.sliverAppBar =>
                  'The first sliver of the page\'s CustomScrollView: it '
                      'moves with the page.',
              },
              value: c.topBar,
              options: {for (final v in TopBar.values) v: v.label},
              onChanged: (v) => set(c.copyWith(topBar: v)),
            ),
            _Pick<BarKind>(
              label: 'Kind',
              hint: switch (c.kind) {
                BarKind.titled =>
                  'title: on the bar, which stands on a surface: frosted '
                      'or opaque, by the style.',
                BarKind.untitled =>
                  'No title: the buttons. On translucent Liquid Glass '
                      'that is all there is, with a soft blur of the page '
                      'once it scrolls under them. Una\'s own '
                      'UnaSliverAppBar shows them as discs, and its surface '
                      'once the page scrolls.',
                BarKind.custom =>
                  'surfaceBuilder: the app builds what is behind the title '
                      'and the buttons, from how far the page has '
                      'scrolled. Here, a gradient of the page colour that '
                      'comes in with the scroll.',
              },
              value: c.kind,
              options: {for (final v in BarKind.values) v: v.label},
              onChanged: (v) => set(c.copyWith(kind: v)),
            ),
            _Switches(
              children: [
                UnaSwitchListTile(
                  subtitleMaxLines: 4,
                  title: const Text('Large title'),
                  subtitle: Text(
                    !sliver
                        ? 'For a UnaSliverAppBar: UnaSliverAppBar.large.'
                        : !titled
                        ? 'For a bar with a title.'
                        : 'UnaSliverAppBar.large: a large title under the '
                              'toolbar that collapses into it. The bar is '
                              'bare until the title is in it.',
                  ),
                  enabled: sliver && titled,
                  value: c.isLarge,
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
                  : 'For a UnaSliverAppBar.',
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
                        'bottom: UnaSearchField. It filters the page'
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
                UnaSwitchListTile(
                  subtitleMaxLines: 3,
                  title: const Text('Picture at the top'),
                  subtitle: Text(
                    large
                        ? 'The large bar\'s background: it scrolls away '
                              'with the page and stretches when the page '
                              'is pulled down.'
                        : sliver
                        ? 'A photo as the page\'s first item, behind the '
                              'bar: UnaSliverAppBar.overlapsContent.'
                        : 'A photo as the page\'s first item, behind the '
                              'bar.',
                  ),
                  value: c.picture,
                  onChanged: (v) => set(c.copyWith(picture: v)),
                ),
                UnaSwitchListTile(
                  subtitleMaxLines: 4,
                  title: const Text('Gradient under the title'),
                  subtitle: Text(
                    large && c.picture
                        ? 'The bar adds nothing to its background. Here the '
                              'app lays a shade over the picture\'s lower '
                              'end, under the white title.'
                        : 'For a large title on a picture: a gradient of '
                              'the app\'s own in the bar\'s background.',
                  ),
                  enabled: large && c.picture,
                  value: c.gradient,
                  onChanged: (v) => set(c.copyWith(gradient: v)),
                ),
                UnaSwitchListTile(
                  subtitleMaxLines: 4,
                  title: const Text('Surface only when scrolled'),
                  subtitle: Text(
                    large
                        ? 'A large title\'s bar is bare until the title is '
                              'in it.'
                        : custom
                        ? 'A custom builder decides for itself: it is told '
                              'how far the page has scrolled.'
                        : softEdge
                        ? 'The soft edge of a Liquid Glass bar with no '
                              'title comes in once the page is under it.'
                        : bareSliver
                        ? 'A UnaSliverAppBar with no title is only its '
                              'buttons until the page is under it.'
                        : 'UnaAppBarSurfaceBehavior.whenScrolled: bare until '
                              'the page moves under it.',
                  ),
                  enabled: !large && !custom && !softEdge && !bareSliver,
                  value: ((softEdge || bareSliver) && !large) || c.whenScrolled,
                  onChanged: (v) => set(c.copyWith(whenScrolled: v)),
                ),
              ],
            ),
          ],
        ),
        _Section(
          title: 'Bottom',
          hint:
              'The app\'s UnaScaffold, the StatefulShellRoute\'s: it stays '
              'put while pages are pushed in its body.',
          children: [
            _Pick<BottomKind>(
              label: 'Along the bottom',
              hint: switch (c.bottom) {
                BottomKind.none => 'Nothing: the page runs to the bottom edge.',
                BottomKind.tabBar =>
                  'UnaBottomNavigationBar: one tab per StatefulShellBranch, '
                      'each with its own stack. Tap the selected tab to go '
                      'back to its first page.',
                BottomKind.toolbar => 'UnaToolbar: actions on what is showing.',
                BottomKind.footer =>
                  'UnaScaffold.footer: it rides above the keyboard.',
              },
              value: c.bottom,
              options: const {
                BottomKind.none: 'None',
                BottomKind.tabBar: 'UnaBottomNavigationBar',
                BottomKind.toolbar: 'UnaToolbar',
                BottomKind.footer: 'Footer with buttons',
              },
              onChanged: (v) => set(c.copyWith(bottom: v)),
            ),
            _Choice<ActionKind>(
              label: 'Primary action',
              hint: bottomIsGlass && c.floating
                  ? 'UnaNavigationAction. On the floating Liquid Glass bar it '
                        'is always beside the tabs.'
                  : 'UnaNavigationAction, between the tabs or on a disc of '
                        'its own.',
              value:
                  bottomIsGlass && c.floating && c.action == ActionKind.between
                  ? ActionKind.detached
                  : c.action,
              values: ActionKind.values,
              labelOf: (v) => v.label,
              enabledOf: (v) =>
                  v != ActionKind.between || !(bottomIsGlass && c.floating),
              onChanged: tabBar ? (v) => set(c.copyWith(action: v)) : null,
            ),
            _Switches(
              children: [
                UnaSwitchListTile(
                  subtitleMaxLines: 3,
                  title: const Text('Floating'),
                  subtitle: const Text('A pill over the page, or docked.'),
                  enabled: bottomBar,
                  value: c.floating,
                  onChanged: (v) => set(c.copyWith(floating: v)),
                ),
                UnaSwitchListTile(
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
              'UnaScaffold.',
          children: [
            _Switches(
              children: [
                UnaSwitchListTile(
                  subtitleMaxLines: 3,
                  title: const Text('Floating action button'),
                  subtitle: const Text('Kept clear of the bars below it.'),
                  value: c.fab,
                  onChanged: (v) => set(c.copyWith(fab: v)),
                ),
                UnaSwitchListTile(
                  subtitleMaxLines: 3,
                  title: const Text('Drawer'),
                  subtitle: const Text(
                    'The app\'s, with its destinations: a page\'s bar finds '
                    'it for its menu button.',
                  ),
                  value: c.drawer,
                  onChanged: (v) => set(c.copyWith(drawer: v)),
                ),
                UnaSwitchListTile(
                  subtitleMaxLines: 3,
                  title: const Text('End drawer'),
                  subtitle: const Text('From each page\'s filter button.'),
                  value: c.endDrawer,
                  onChanged: (v) => set(c.copyWith(endDrawer: v)),
                ),
                UnaSwitchListTile(
                  subtitleMaxLines: 3,
                  title: const Text('Banner'),
                  subtitle: const Text(
                    'UnaScaffold.banner: a UnaAlert under each page\'s bar.',
                  ),
                  value: c.banner,
                  onChanged: (v) => set(c.copyWith(banner: v)),
                ),
                UnaSwitchListTile(
                  subtitleMaxLines: 3,
                  title: const Text('Bottom sheet'),
                  subtitle: const Text(
                    'UnaGlass(level: UnaGlassLevel.bar): the bottom bar\'s '
                    'glass, Liquid or frosted.',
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
    final theme = UnaTheme.of(context);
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
    final theme = UnaTheme.of(context);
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
      control: UnaSegmentedControl<T>(
        expands: true,
        value: value,
        onChanged: onChanged,
        segments: [
          for (final v in values)
            UnaSegment(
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
      control: UnaSelect<T>(
        value: value,
        onChanged: onChanged == null
            ? null
            : (v) {
                if (v != null) onChanged!(v);
              },
        options: [
          for (final MapEntry(:key, :value) in options.entries)
            UnaSelectOption(value: key, label: value),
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
      UnaListSection(margin: EdgeInsets.zero, children: children);
}
