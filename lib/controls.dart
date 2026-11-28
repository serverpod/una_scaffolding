import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';

/// Every control, in sections: what is across the top, how it is drawn,
/// what is along the bottom, what floats or slides in, what the page shows
/// and how it all looks.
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

    final barShown = c.topBar != TopBar.none;
    final tabBar = c.bottom == BottomKind.tabBar;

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
          children: [
            _Pick<TopBar>(
              label: 'Bar',
              hint: switch (c.topBar) {
                TopBar.none => 'No bar: the page runs up under the status bar.',
                TopBar.appBar =>
                  'Scaffold.appBar, laid over the page, which scrolls '
                      'beneath it.',
                TopBar.sliver =>
                  'A pinned SliverAppBar, the first sliver of the page.',
                TopBar.large =>
                  'SliverAppBar.large: a large title that collapses into '
                      'the toolbar.',
              },
              value: c.topBar,
              options: const {
                TopBar.none: 'None',
                TopBar.appBar: 'AppBar',
                TopBar.sliver: 'SliverAppBar',
                TopBar.large: 'SliverAppBar.large',
              },
              onChanged: (v) => set(c.copyWith(topBar: v)),
            ),
            _Switches(
              children: [
                SwitchListTile(
                  title: const Text('Picture at the top'),
                  subtitle: Text(
                    c.topBar == TopBar.large
                        ? 'The large bar\'s background.'
                        : 'A photo as the page\'s first item'
                              '${c.topBar == TopBar.sliver ? '.' : ', under the bar.'}',
                  ),
                  value: c.picture,
                  onChanged: (v) => set(c.copyWith(picture: v)),
                ),
                SwitchListTile(
                  title: const Text('Pin the picture'),
                  subtitle: const Text(
                    'pinBackground: it stays behind the collapsed bar.',
                  ),
                  enabled: c.topBar == TopBar.large && c.picture,
                  value: c.pinPicture,
                  onChanged: (v) => set(c.copyWith(pinPicture: v)),
                ),
                SwitchListTile(
                  title: const Text('Fill only when scrolled'),
                  subtitle: const Text(
                    'whenScrolled: bare until the page moves under it.',
                  ),
                  enabled:
                      c.topBar == TopBar.appBar || c.topBar == TopBar.sliver,
                  value: c.whenScrolled,
                  onChanged: (v) => set(c.copyWith(whenScrolled: v)),
                ),
              ],
            ),
          ],
        ),
        _Section(
          title: 'Bar material',
          children: [
            _Choice<BarMaterial>(
              label: 'Material',
              hint: switch (c.material) {
                BarMaterial.filled => 'una\'s own bar: LiquidGlassMode.never.',
                BarMaterial.app =>
                  'The app\'s Liquid Glass setting decides, on a phone or '
                      'tablet. In a browser the glass bar is solid unless '
                      'LiquidGlassTheme.webScrollEdge is on.',
                BarMaterial.liquid =>
                  'LiquidGlassMode.always: no fill, buttons on capsules of '
                      'glass, on any platform.',
              },
              value: c.material,
              values: BarMaterial.values,
              labelOf: (v) => v.label,
              onChanged: barShown ? (v) => set(c.copyWith(material: v)) : null,
            ),
            _Switches(
              children: [
                SwitchListTile(
                  title: const Text('Soft edge on the web'),
                  subtitle: const Text(
                    'In a browser, a glass bar that follows the app is solid '
                    'without it.',
                  ),
                  value: c.webScrollEdge,
                  onChanged: (v) => set(c.copyWith(webScrollEdge: v)),
                ),
              ],
            ),
          ],
        ),
        _Section(
          title: 'Bottom',
          children: [
            _Pick<BottomKind>(
              label: 'Along the bottom',
              hint: switch (c.bottom) {
                BottomKind.none => 'Nothing: the page runs to the bottom edge.',
                BottomKind.tabBar =>
                  'BottomNavigationBar, the page scrolling beneath it.',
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
              hint:
                  'NavigationAction, between the tabs or on a disc of its '
                  'own. On Liquid Glass it is always detached.',
              value: c.action,
              values: ActionKind.values,
              labelOf: (v) => v.label,
              onChanged: tabBar ? (v) => set(c.copyWith(action: v)) : null,
            ),
            _Switches(
              children: [
                SwitchListTile(
                  title: const Text('Floating'),
                  subtitle: const Text('A pill over the page, or docked.'),
                  enabled: tabBar || c.bottom == BottomKind.toolbar,
                  value: c.floating,
                  onChanged: (v) => set(c.copyWith(floating: v)),
                ),
                SwitchListTile(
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
          children: [
            _Switches(
              children: [
                SwitchListTile(
                  title: const Text('Floating action button'),
                  subtitle: const Text('Kept clear of the bars below it.'),
                  value: c.fab,
                  onChanged: (v) => set(c.copyWith(fab: v)),
                ),
                SwitchListTile(
                  title: const Text('Drawer'),
                  subtitle: const Text(
                    'From the bar\'s menu button, or a swipe from the edge.',
                  ),
                  value: c.drawer,
                  onChanged: (v) => set(c.copyWith(drawer: v)),
                ),
                SwitchListTile(
                  title: const Text('End drawer'),
                  subtitle: const Text('From the filter button.'),
                  value: c.endDrawer,
                  onChanged: (v) => set(c.copyWith(endDrawer: v)),
                ),
                SwitchListTile(
                  title: const Text('Banner'),
                  subtitle: const Text('An Alert under the top bar.'),
                  value: c.banner,
                  onChanged: (v) => set(c.copyWith(banner: v)),
                ),
                SwitchListTile(
                  title: const Text('Bottom sheet'),
                  subtitle: const Text('A panel over the page\'s bottom.'),
                  value: c.bottomSheet,
                  onChanged: (v) => set(c.copyWith(bottomSheet: v)),
                ),
              ],
            ),
          ],
        ),
        _Section(
          title: 'Page',
          children: [
            _Choice<ContentKind>(
              label: 'Content',
              value: c.content,
              values: ContentKind.values,
              labelOf: (v) => v.label,
              onChanged: (v) => set(c.copyWith(content: v)),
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

/// A heading and the controls under it.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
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
    required this.onChanged,
  });

  final String label;
  final String? hint;
  final T value;
  final List<T> values;
  final String Function(T) labelOf;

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
          for (final v in values) Segment(value: v, label: Text(labelOf(v))),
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
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return _Labelled(
      label: label,
      hint: hint,
      control: Select<T>(
        value: value,
        onChanged: (v) {
          if (v != null) onChanged(v);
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
