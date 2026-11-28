import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';
import 'package:una_scaffolding/paths.dart';

/// The demo app's own `Scaffold`, the `StatefulShellRoute`'s builder: what
/// belongs to the app rather than to a page — the bottom bar, toolbar or
/// footer, the floating action button, both drawers and the bottom sheet.
/// Its body is the branches' navigators, one per destination, each with
/// its own stack of pages; each page brings its own `Scaffold` with its own
/// top bar and banner.
///
/// A page's bar finds this scaffold's drawer by itself: a destination's
/// first page shows the menu button, a pushed page the back button.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const destinations = [
    NavigationDestination(
      icon: PhosphorIcon(PhosphorIconsRegular.mapTrifold),
      selectedIcon: PhosphorIcon(PhosphorIconsFill.mapTrifold),
      label: 'Trips',
    ),
    NavigationDestination(
      icon: PhosphorIcon(PhosphorIconsRegular.compass),
      selectedIcon: PhosphorIcon(PhosphorIconsFill.compass),
      label: 'Explore',
    ),
    NavigationDestination(
      icon: PhosphorIcon(PhosphorIconsRegular.notebook),
      selectedIcon: PhosphorIcon(PhosphorIconsFill.notebook),
      label: 'Journal',
      badgeCount: 2,
    ),
    NavigationDestination(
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

    // una's `Scaffold` leaves its edge to a page's back swipe only when its
    // own route can pop. Here the pages are in the branch's navigator,
    // below this scaffold, whose route never can: without this the swipe
    // that should take a pushed page back pulls the drawer out instead.
    final pushed = !Paths.destinations.contains(
      GoRouter.of(context).state.uri.path,
    );

    final bottomBar = switch (config.bottom) {
      BottomKind.tabBar => BottomNavigationBar(
        destinations: destinations,
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _select,
        floating: config.floating,
        showLabels: config.labels,
        action: config.action == ActionKind.none
            ? null
            : NavigationAction(
                icon: const PhosphorIcon(PhosphorIconsBold.plus),
                label: 'New trip',
                onPressed: () => say('New trip'),
              ),
        actionPlacement: config.action.placement,
      ),
      // A toolbar leaves a button that names no variant primary, as
      // anywhere else: its actions are ghosts, as in una's docs.
      BottomKind.toolbar => Toolbar(
        floating: config.floating,
        trailing: Button(
          onPressed: () => say('Booked'),
          child: const Text('Book'),
        ),
        children: [
          IconButton.ghost(
            icon: const PhosphorIcon(PhosphorIconsRegular.shareNetwork),
            semanticLabel: 'Share',
            onPressed: () => say('Shared'),
          ),
          IconButton.ghost(
            icon: const PhosphorIcon(PhosphorIconsRegular.heart),
            semanticLabel: 'Save',
            onPressed: () => say('Saved'),
          ),
          IconButton.ghost(
            icon: const PhosphorIcon(PhosphorIconsRegular.archive),
            semanticLabel: 'Archive',
            onPressed: () => say('Archived'),
          ),
        ],
      ),
      _ => null,
    };

    return Scaffold(
      bottomNavigationBar: bottomBar,
      footer: config.bottom == BottomKind.footer
          ? _Footer(
              onSecondary: () => say('Saved for later'),
              onPrimary: () => say('On to the next step'),
            )
          : null,
      bottomSheet: config.bottomSheet ? const _NowPlaying() : null,
      floatingActionButton: config.fab
          ? FloatingActionButton(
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
      drawerEdgeDragEnabled: !pushed,
      body: navigationShell,
    );
  }
}

/// A toast from anywhere in the demo: it rises from the stage's own
/// toaster, clear of the bars.
void showToast(BuildContext context, String what) {
  Toaster.of(context).show(Toast(title: Text(what)));
}

/// Opens the app's end drawer from a page. A page's `Scaffold.of` is its
/// own scaffold, which has none: the drawer is the shell's, around the
/// navigator the page is in.
void openEndDrawer(BuildContext context) {
  var scaffold = Scaffold.maybeOf(context);
  while (scaffold != null && !scaffold.hasEndDrawer) {
    scaffold = scaffold.context.findAncestorStateOfType<ScaffoldState>();
  }
  scaffold?.openEndDrawer();
}

/// The footer: a bar of glass with a secondary and a primary button.
class _Footer extends StatelessWidget {
  const _Footer({required this.onSecondary, required this.onPrimary});

  final VoidCallback onSecondary;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gap = theme.layoutTheme.gap;
    return Glass(
      level: GlassLevel.strong,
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
                child: Button.outline(
                  expands: true,
                  onPressed: onSecondary,
                  child: const Text('Save for later'),
                ),
              ),
              Expanded(
                child: Button(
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
/// it. It is the bars' own glass (`GlassLevel.bar`), in the floating bar's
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
    final theme = Theme.of(context);
    final bar = theme.bottomNavigationBarTheme;
    final gap = theme.layoutTheme.gap;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.all(gap(GapSize.sm)),
        child: Glass(
          level: GlassLevel.bar,
          borderRadius: bar.borderRadius ?? theme.radii.full,
          shadows: bar.shadows ?? theme.style.floatingShadow,
          padding: EdgeInsets.fromLTRB(
            gap(GapSize.sm),
            gap(GapSize.sm),
            gap(GapSize.xs),
            gap(GapSize.sm),
          ),
          child: Row(
            spacing: gap(GapSize.md),
            children: [
              const IconTile(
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
              IconButton.ghost(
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
    final theme = Theme.of(context);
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
                const IconTile(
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
            ListTile(
              leading: PhosphorIcon(_icons[index]),
              title: Text(destination.label),
              selected: index == selected,
              onTap: () {
                Scaffold.of(context).closeDrawer();
                onSelected(index);
              },
            ),
          ListTile(
            leading: const PhosphorIcon(PhosphorIconsRegular.gear),
            title: const Text('Settings'),
            onTap: () {
              Scaffold.of(context).closeDrawer();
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
    final theme = Theme.of(context);
    final gap = theme.layoutTheme.gap;
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.all(gap(GapSize.sm)),
        children: [
          Padding(
            padding: EdgeInsets.all(gap(GapSize.md)),
            child: Text('Filters', style: theme.textTheme.h4),
          ),
          ListSection(
            header: Text(theme.style.overline.applyCase('Show')),
            children: [
              for (final filter in const [
                'Huts',
                'Campsites',
                'Day hikes',
                'Multi-day routes',
                'Ferries',
              ])
                SwitchListTile(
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
