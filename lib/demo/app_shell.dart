import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';
import 'package:una_scaffolding/paths.dart';

/// The demo app's own `UnaScaffold`, the `StatefulShellRoute`'s builder: what
/// belongs to the app rather than to a page — the bottom bar, toolbar or
/// footer, the floating action button, both drawers and the bottom sheet.
/// Its body is the branches' navigators, one per destination, each with
/// its own stack of pages; each page brings its own `UnaScaffold` with its own
/// top bar and banner.
///
/// A page's bar finds this scaffold's drawer by itself: a destination's
/// first page shows the menu button, a pushed page the back button.
///
/// It is a plain `UnaScaffold` rather than a `UnaNavigationScaffold`, which
/// takes the same slots, because the controls set the
/// `UnaBottomNavigationBar`'s `floating`, `showLabels` and `actionPlacement`
/// and swap it for a `UnaToolbar`; an app with ordinary destinations uses
/// `UnaNavigationScaffold`.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const destinations = [
    UnaNavigationDestination(
      icon: PhosphorIcon(PhosphorIconsRegular.mapTrifold),
      selectedIcon: PhosphorIcon(PhosphorIconsFill.mapTrifold),
      label: 'Trips',
    ),
    UnaNavigationDestination(
      icon: PhosphorIcon(PhosphorIconsRegular.compass),
      selectedIcon: PhosphorIcon(PhosphorIconsFill.compass),
      label: 'Explore',
    ),
    UnaNavigationDestination(
      icon: PhosphorIcon(PhosphorIconsRegular.notebook),
      selectedIcon: PhosphorIcon(PhosphorIconsFill.notebook),
      label: 'Journal',
      badgeCount: 2,
    ),
    UnaNavigationDestination(
      icon: PhosphorIcon(PhosphorIconsRegular.user),
      selectedIcon: PhosphorIcon(PhosphorIconsFill.user),
      label: 'Profile',
    ),
  ];

  /// Shows [index]'s destination where its stack was left; the one already
  /// showing goes back to its first page, as a tab bar does.
  void _select(int index) => navigationShell.goBranch(
    index,
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final config = DemoScope.of(context);
    void say(String what) => showToast(context, what);

    final Widget? bar = switch (config.bottom) {
      BottomKind.tabBar => UnaBottomNavigationBar(
        destinations: destinations,
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _select,
        floating: config.floating,
        showLabels: config.labels,
        action: config.action == ActionKind.none
            ? null
            : UnaNavigationAction(
                icon: const PhosphorIcon(PhosphorIconsBold.plus),
                label: 'New trip',
                onPressed: () => say('New trip'),
              ),
        actionPlacement: config.action.placement,
      ),
      // A toolbar leaves a button that names no variant primary, as
      // anywhere else: its actions are ghosts, as in una's docs.
      BottomKind.toolbar => UnaToolbar(
        floating: config.floating,
        trailing: UnaButton(
          onPressed: () => say('Booked'),
          child: const Text('Book'),
        ),
        children: [
          UnaIconButton.ghost(
            icon: const PhosphorIcon(PhosphorIconsRegular.shareNetwork),
            semanticLabel: 'Share',
            onPressed: () => say('Shared'),
          ),
          UnaIconButton.ghost(
            icon: const PhosphorIcon(PhosphorIconsRegular.heart),
            semanticLabel: 'Save',
            onPressed: () => say('Saved'),
          ),
          UnaIconButton.ghost(
            icon: const PhosphorIcon(PhosphorIconsRegular.archive),
            semanticLabel: 'Archive',
            onPressed: () => say('Archived'),
          ),
        ],
      ),
      _ => null,
    };
    // The bottom bar's own Liquid Glass mode is its theme's, which a
    // `UnaToolbar` reads too: a bar that does not follow the app gets it in a
    // `UnaTheme` of its own.
    final mode = config.bottomMaterial.mode;
    final bottomBar = bar == null || mode == null
        ? bar
        : UnaTheme(
            data: _bottomBarThemeOf(UnaTheme.of(context), mode),
            child: bar,
          );

    return UnaScaffold(
      bottomNavigationBar: bottomBar,
      footer: config.bottom == BottomKind.footer
          ? _Footer(
              onSecondary: () => say('Saved for later'),
              onPrimary: () => say('On to the next step'),
            )
          : null,
      bottomSheet: config.bottomSheet ? const _NowPlaying() : null,
      floatingActionButton: config.fab
          ? UnaFloatingActionButton(
              icon: const PhosphorIcon(PhosphorIconsRegular.plus),
              label: const Text('New trip'),
              onPressed: () => say('New trip'),
            )
          : null,
      drawer: config.drawer
          ? _Menu(
              selected: navigationShell.currentIndex,
              onSelected: _select,
            )
          : null,
      endDrawer: config.endDrawer ? const _Filters() : null,
      body: navigationShell,
    );
  }
}

/// [theme] with the bottom bar's Liquid Glass [mode] set, derived once per
/// theme and mode: `copyWith` re-derives every component theme, and an
/// unequal theme per build is a theme change per build.
UnaThemeData _bottomBarThemeOf(UnaThemeData theme, LiquidGlassMode mode) =>
    (_bottomBarThemes[theme] ??= {})[mode] ??= theme.copyWith(
      bottomNavigationBarTheme: UnaBottomNavigationBarTheme(liquidGlass: mode),
    );

final _bottomBarThemes = Expando<Map<LiquidGlassMode, UnaThemeData>>();

/// A toast from anywhere in the demo: it rises from the stage's own
/// toaster, clear of the bars.
void showToast(BuildContext context, String what) {
  UnaToaster.of(context).show(UnaToast(title: Text(what)));
}

/// Opens the app's end drawer from a page. A page's `UnaScaffold.of` is its
/// own scaffold, which has none: the drawer is the shell's, around the
/// navigator the page is in, and `UnaScaffold.withDrawerOf` finds it.
void openEndDrawer(BuildContext context) =>
    UnaScaffold.withDrawerOf(context, end: true)?.openEndDrawer();

/// The footer: a bar of glass with a secondary and a primary button.
class _Footer extends StatelessWidget {
  const _Footer({required this.onSecondary, required this.onPrimary});

  final VoidCallback onSecondary;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final gap = theme.layoutTheme.gap;
    return UnaGlass(
      level: UnaGlassLevel.strong,
      borderRadius: BorderRadius.zero,
      border: Border(top: BorderSide(color: theme.colorScheme.border)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: gap(GapSize.lg),
            vertical: gap(GapSize.md),
          ),
          child: Row(
            spacing: gap(GapSize.sm),
            children: [
              Expanded(
                child: UnaButton.outline(
                  expands: true,
                  onPressed: onSecondary,
                  child: const Text('Save for later'),
                ),
              ),
              Expanded(
                child: UnaButton(
                  expands: true,
                  onPressed: onPrimary,
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The bottom sheet: a route in progress, over the page but not blocking
/// it. It is the bars' own glass (`UnaGlassLevel.bar`), in the floating bar's
/// shape, so it reads as one of them, Liquid Glass or frosted.
class _NowPlaying extends StatefulWidget {
  const _NowPlaying();

  @override
  State<_NowPlaying> createState() => _NowPlayingState();
}

class _NowPlayingState extends State<_NowPlaying> {
  bool _paused = false;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final gap = theme.layoutTheme.gap;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.all(gap(GapSize.sm)),
        child: UnaGlass(
          // The bar's glass, corner radius and shadow.
          level: UnaGlassLevel.bar,
          padding: EdgeInsets.fromLTRB(
            gap(GapSize.sm),
            gap(GapSize.sm),
            gap(GapSize.xs),
            gap(GapSize.sm),
          ),
          child: Row(
            spacing: gap(GapSize.md),
            children: [
              const UnaIconTile(
                icon: PhosphorIcon(PhosphorIconsRegular.navigationArrow),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Day 2 of 7 · Lofoten',
                      style: theme.textTheme.small,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      _paused ? 'Paused' : '14 km to Reine',
                      style: theme.textTheme.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              UnaIconButton.ghost(
                icon: PhosphorIcon(
                  _paused ? PhosphorIconsFill.play : PhosphorIconsFill.pause,
                ),
                semanticLabel: _paused ? 'Resume' : 'Pause',
                onPressed: () => setState(() => _paused = !_paused),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The drawer: the app's destinations, and its settings.
class _Menu extends StatelessWidget {
  const _Menu({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  static const _icons = [
    PhosphorIconsRegular.mapTrifold,
    PhosphorIconsRegular.compass,
    PhosphorIconsRegular.notebook,
    PhosphorIconsRegular.user,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final gap = theme.layoutTheme.gap;
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.all(gap(GapSize.sm)),
        children: [
          Padding(
            padding: EdgeInsets.all(gap(GapSize.md)),
            child: Row(
              spacing: gap(GapSize.md),
              children: [
                const UnaIconTile(
                  icon: PhosphorIcon(PhosphorIconsFill.mountains),
                ),
                Expanded(
                  child: Text(
                    'Waymark',
                    style: theme.textTheme.h4,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          for (final (index, destination) in AppShell.destinations.indexed)
            UnaListTile(
              leading: PhosphorIcon(_icons[index]),
              title: Text(destination.label),
              selected: index == selected,
              onTap: () {
                UnaScaffold.of(context).closeDrawer();
                onSelected(index);
              },
            ),
          UnaListTile(
            leading: const PhosphorIcon(PhosphorIconsRegular.gear),
            title: const Text('Settings'),
            onTap: () {
              UnaScaffold.of(context).closeDrawer();
              context.go(Paths.settings);
            },
          ),
        ],
      ),
    );
  }
}

/// The end drawer: filters for the list.
class _Filters extends StatefulWidget {
  const _Filters();

  @override
  State<_Filters> createState() => _FiltersState();
}

class _FiltersState extends State<_Filters> {
  final _on = <String>{'Huts', 'Day hikes'};

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final gap = theme.layoutTheme.gap;
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.all(gap(GapSize.sm)),
        children: [
          Padding(
            padding: EdgeInsets.all(gap(GapSize.md)),
            child: Text('Filters', style: theme.textTheme.h4),
          ),
          UnaListSection(
            header: Text(theme.style.overline.applyCase('Show')),
            children: [
              for (final filter in const [
                'Huts',
                'Campsites',
                'Day hikes',
                'Multi-day routes',
                'Ferries',
              ])
                UnaSwitchListTile(
                  title: Text(filter),
                  value: _on.contains(filter),
                  onChanged: (on) => setState(
                    () => on ? _on.add(filter) : _on.remove(filter),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
