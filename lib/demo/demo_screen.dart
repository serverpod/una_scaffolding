import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';
import 'package:una_scaffolding/demo/content.dart';
import 'package:una_scaffolding/demo/data.dart';

/// The screen the controls frame: one `Scaffold`, put together from the
/// [DemoConfig] — its top bar, what is along the bottom, what floats and
/// slides in — over a page of trips, places or an article.
///
/// It is the first route of the demo's own navigator, so its drawers,
/// toasts and menus stay inside the frame it is shown in.
class DemoScreen extends StatefulWidget {
  const DemoScreen({super.key});

  @override
  State<DemoScreen> createState() => _DemoScreenState();
}

class _DemoScreenState extends State<DemoScreen> {
  final _scaffold = GlobalKey<ScaffoldState>();
  int _tab = 0;

  void _say(String what) {
    Toaster.of(context).show(Toast(title: Text(what)));
  }

  @override
  Widget build(BuildContext context) {
    final config = DemoScope.of(context);
    final theme = Theme.of(context);
    final gap = theme.layoutTheme.gap;

    final (title, subtitle) = switch (config.content) {
      ContentKind.rows => ('Trips', '8 coming up, 12 behind you'),
      ContentKind.cards => ('Explore', 'Places people saved this month'),
      ContentKind.article => ('Journal', 'Notes from the high road'),
    };

    final actions = <Widget>[
      IconButton(
        icon: const PhosphorIcon(PhosphorIconsRegular.magnifyingGlass),
        semanticLabel: 'Search',
        onPressed: () => _say('Search'),
      ),
      if (config.endDrawer)
        IconButton(
          icon: const PhosphorIcon(PhosphorIconsRegular.funnelSimple),
          semanticLabel: 'Filters',
          onPressed: () => _scaffold.currentState?.openEndDrawer(),
        )
      else
        IconButton(
          icon: const PhosphorIcon(PhosphorIconsRegular.dotsThree),
          semanticLabel: 'More',
          onPressed: () => _say('More'),
        ),
    ];

    final surface = config.whenScrolled
        ? AppBarSurfaceBehavior.whenScrolled
        : AppBarSurfaceBehavior.always;

    final appBar = config.topBar == TopBar.appBar
        ? AppBar(
            title: Text(title),
            actions: actions,
            surfaceBehavior: surface,
            liquidGlass: config.material.mode,
          )
        : null;

    Widget? sliverBar;
    if (config.topBar == TopBar.sliver) {
      sliverBar = SliverAppBar(
        title: Text(title),
        actions: actions,
        surfaceBehavior: surface,
        liquidGlass: config.material.mode,
      );
    } else if (config.topBar == TopBar.large) {
      sliverBar = SliverAppBar.large(
        title: Text(title),
        subtitle: Text(subtitle),
        actions: actions,
        background: config.picture
            ? Image.asset(Photos.lake, fit: BoxFit.cover)
            : null,
        pinBackground: config.pinPicture,
        expandedHeight: config.picture ? 240 : null,
        liquidGlass: config.material.mode,
      );
    }

    final destinations = [
      const NavigationDestination(
        icon: PhosphorIcon(PhosphorIconsRegular.mapTrifold),
        selectedIcon: PhosphorIcon(PhosphorIconsFill.mapTrifold),
        label: 'Trips',
      ),
      const NavigationDestination(
        icon: PhosphorIcon(PhosphorIconsRegular.compass),
        selectedIcon: PhosphorIcon(PhosphorIconsFill.compass),
        label: 'Explore',
      ),
      const NavigationDestination(
        icon: PhosphorIcon(PhosphorIconsRegular.bookmarkSimple),
        selectedIcon: PhosphorIcon(PhosphorIconsFill.bookmarkSimple),
        label: 'Saved',
        badgeCount: 2,
      ),
      const NavigationDestination(
        icon: PhosphorIcon(PhosphorIconsRegular.user),
        selectedIcon: PhosphorIcon(PhosphorIconsFill.user),
        label: 'Profile',
      ),
    ];

    final bottomBar = switch (config.bottom) {
      BottomKind.tabBar => BottomNavigationBar(
        destinations: destinations,
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        floating: config.floating,
        showLabels: config.labels,
        action: config.action == ActionKind.none
            ? null
            : NavigationAction(
                icon: const PhosphorIcon(PhosphorIconsBold.plus),
                label: 'New trip',
                onPressed: () => _say('New trip'),
              ),
        actionPlacement: config.action.placement,
      ),
      // A toolbar leaves a button that names no variant primary, as
      // anywhere else: its actions are ghosts, as in una's docs.
      BottomKind.toolbar => Toolbar(
        floating: config.floating,
        trailing: Button(
          onPressed: () => _say('Booked'),
          child: const Text('Book'),
        ),
        children: [
          IconButton.ghost(
            icon: const PhosphorIcon(PhosphorIconsRegular.shareNetwork),
            semanticLabel: 'Share',
            onPressed: () => _say('Shared'),
          ),
          IconButton.ghost(
            icon: const PhosphorIcon(PhosphorIconsRegular.heart),
            semanticLabel: 'Save',
            onPressed: () => _say('Saved'),
          ),
          IconButton.ghost(
            icon: const PhosphorIcon(PhosphorIconsRegular.archive),
            semanticLabel: 'Archive',
            onPressed: () => _say('Archived'),
          ),
        ],
      ),
      _ => null,
    };

    final footer = config.bottom == BottomKind.footer
        ? _Footer(
            onSecondary: () => _say('Saved for later'),
            onPrimary: () => _say('On to the next step'),
          )
        : null;

    return Scaffold(
      key: _scaffold,
      appBar: appBar,
      banner: config.banner
          ? Padding(
              padding: EdgeInsets.all(gap(GapSize.sm)),
              child: Alert(
                icon: const PhosphorIcon(PhosphorIconsRegular.cloudSlash),
                title: const Text('You are offline'),
                description: const Text(
                  'Changes are kept on this device until you reconnect.',
                ),
                onDismissed: () {
                  final notifier = DemoScope.read(context);
                  notifier.value = notifier.value.copyWith(banner: false);
                },
              ),
            )
          : null,
      bottomNavigationBar: bottomBar,
      footer: footer,
      bottomSheet: config.bottomSheet
          ? _NowPlaying(onPressed: () => _say('Paused the route'))
          : null,
      floatingActionButton: config.fab
          ? FloatingActionButton(
              icon: const PhosphorIcon(PhosphorIconsRegular.plus),
              label: const Text('New trip'),
              onPressed: () => _say('New trip'),
            )
          : null,
      drawer: config.drawer ? const _Menu() : null,
      endDrawer: config.endDrawer ? const _Filters() : null,
      body: _Page(
        // A new page, scrolled to its top, whenever its shape changes.
        key: ValueKey((config.topBar, config.content, config.picture)),
        config: config,
        sliverBar: sliverBar,
        onTap: _say,
      ),
    );
  }
}

/// The page: one `CustomScrollView`, so a sliver bar can be its first
/// sliver, inset by the padding the scaffold gives its body.
class _Page extends StatelessWidget {
  const _Page({
    required this.config,
    required this.sliverBar,
    required this.onTap,
    super.key,
  });

  final DemoConfig config;
  final Widget? sliverBar;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final layout = theme.layoutTheme;
    final media = MediaQuery.paddingOf(context);
    final margins = (layout.pagePadding ?? const EdgeInsets.all(24)).resolve(
      Directionality.of(context),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final maxWidth = layout.pageMaxWidth ?? double.infinity;
        // As a `PageContainer` does: the content at most the page's width,
        // centred, inside the page margins.
        final side = math.max(0.0, (width - maxWidth) / 2);
        // The photo under an app bar or no bar starts at the top of the
        // screen, behind the bar; under a sliver bar it is the page's
        // first item, below the bar.
        final photoUnderBar = config.picture && !config.topBar.isSliver;
        final photoBelowBar = config.picture && config.topBar == TopBar.sliver;
        final photoHeight = math.min(280.0, width * .62);
        final topInset = config.topBar.isSliver || photoUnderBar
            ? 0.0
            : media.top;

        return CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            ?sliverBar,
            if (photoUnderBar || photoBelowBar)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: (photoUnderBar ? media.top : 0) + photoHeight,
                  child: Image.asset(
                    Photos.lake,
                    fit: BoxFit.cover,
                    semanticLabel: 'A lake under mountains',
                  ),
                ),
              ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                side + margins.left + media.left,
                topInset + layout.gap(GapSize.lg),
                side + margins.right + media.right,
                media.bottom + layout.gap(GapSize.xl),
              ),
              sliver: switch (config.content) {
                ContentKind.rows => TripRows(onTap: onTap),
                ContentKind.cards => PlaceGrid(onTap: onTap),
                ContentKind.article => const ArticleBody(),
              },
            ),
          ],
        );
      },
    );
  }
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
/// it.
class _NowPlaying extends StatefulWidget {
  const _NowPlaying({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_NowPlaying> createState() => _NowPlayingState();
}

class _NowPlayingState extends State<_NowPlaying> {
  bool _paused = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gap = theme.layoutTheme.gap;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.all(gap(GapSize.sm)),
        child: Glass(
          level: GlassLevel.strong,
          borderRadius: theme.radii.xl,
          shadows: theme.style.floatingShadow,
          padding: EdgeInsets.all(gap(GapSize.sm)),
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

/// The drawer: the app's sections.
class _Menu extends StatefulWidget {
  const _Menu();

  @override
  State<_Menu> createState() => _MenuState();
}

class _MenuState extends State<_Menu> {
  static const _items = [
    (PhosphorIconsRegular.mapTrifold, 'Trips'),
    (PhosphorIconsRegular.compass, 'Explore'),
    (PhosphorIconsRegular.bookmarkSimple, 'Saved'),
    (PhosphorIconsRegular.calendarBlank, 'Calendar'),
    (PhosphorIconsRegular.gear, 'Settings'),
  ];

  int _selected = 0;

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
          for (final (index, (icon, label)) in _items.indexed)
            ListTile(
              leading: PhosphorIcon(icon),
              title: Text(label),
              selected: index == _selected,
              onTap: () {
                setState(() => _selected = index);
                Scaffold.of(context).closeDrawer();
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
