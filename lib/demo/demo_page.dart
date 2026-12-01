import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';
import 'package:una_scaffolding/demo/app_shell.dart';

/// One page of the demo: its own `UnaScaffold`, inside the branch navigator
/// the router put it in, with what belongs to the page — its top bar (from
/// the [DemoConfig]), the banner and the content. What belongs to the app
/// (the bottom bar, the drawers, the FAB) is the shell's.
///
/// The bar has no `leading`: una's bar shows the button the page's place
/// calls for, the shell's menu button on a destination's first page and
/// the back button on a page pushed over it.
///
/// The body is always a `CustomScrollView`, so a `UnaSliverAppBar` can be its
/// first sliver; it insets itself by the padding the scaffold gives the
/// body (a `CustomScrollView` does not, unlike a `ListView`) and caps the
/// content at the theme's page width.
class DemoPage extends StatelessWidget {
  const DemoPage({
    required this.title,
    this.subtitle,
    this.photo,
    this.photoLabel,
    this.choices,
    this.search,
    this.root = false,
    this.actions,
    required this.sliver,
    super.key,
  });

  final String title;

  /// The large bar's line under the title.
  final String? subtitle;

  /// The page's photograph, shown when the picture option is on.
  final String? photo;
  final String? photoLabel;

  /// The page's views, for the widget under the bar that picks one: a
  /// `UnaTabBar`, a `UnaSegmentedControl` or a `UnaChipGroup`.
  final DemoChoices<Object?>? choices;

  /// What a `UnaSearchField` under the bar searches.
  final DemoSearch? search;

  /// Whether this is a destination's first page. A pushed page keeps a bar
  /// when the top bar option is none: the bar carries its way back.
  final bool root;

  /// The bar's actions; defaults to search and filters (or more).
  final List<Widget>? actions;

  /// The page's content.
  final Widget sliver;

  @override
  Widget build(BuildContext context) {
    final config = DemoScope.of(context);
    final theme = UnaTheme.of(context);
    final gap = theme.layoutTheme.gap;

    final top = !root && config.topBar == TopBar.none
        ? TopBar.appBar
        : config.topBar;
    final kind = config.kind;
    final large =
        top == TopBar.sliverAppBar &&
        kind == BarKind.titled &&
        config.largeTitle;
    final photo = config.picture ? this.photo : null;
    final bottom = top == TopBar.none ? null : _bottom(context, config.under);
    final actions = this.actions ?? defaultActions(context, config);
    // With a small bar the picture is the page's first item. It starts at
    // the top of the screen, behind the bar, where the bar lets it show:
    // a translucent bar (frosted, or only buttons on Liquid Glass), one
    // with a background of the app's own, or one that is bare until the
    // page scrolls (as a `UnaSliverAppBar` with no title is, off Liquid
    // Glass). An opaque bar would cover the picture's top, so there
    // the picture starts below the bar.
    //
    // In a browser a bar that would be Liquid Glass, with no soft edge
    // asked for, is una's own bar, opaque, whatever it is told.
    final solid =
        theme.formFactor != FormFactor.desktop &&
        LiquidGlass.isActive(context, null) &&
        !UnaAppBar.usesLiquidGlass(context);
    // Una's own `UnaSliverAppBar` with no title is only its buttons until the
    // page scrolls under it, the solid one a browser draws too.
    final bareSliver =
        top == TopBar.sliverAppBar &&
        kind == BarKind.untitled &&
        !UnaAppBar.usesLiquidGlass(context);
    final behindBar =
        !large &&
        photo != null &&
        (top == TopBar.none ||
            (config.translucent && !solid) ||
            kind == BarKind.custom ||
            bareSliver ||
            config.whenScrolled);
    final behavior = config.whenScrolled
        ? UnaAppBarSurfaceBehavior.whenScrolled
        : null;
    final scrolling = config.effectiveScrolling;
    // The three kinds: a title, only the buttons, or a background of the
    // app's own under both.
    final barTitle = kind == BarKind.untitled ? null : Text(title);
    final surfaceBuilder = kind == BarKind.custom ? _buildSurface : null;

    final appBar = top == TopBar.appBar
        ? UnaAppBar(
            title: barTitle,
            actions: actions,
            bottom: bottom,
            surfaceBehavior: behavior,
            translucent: config.translucent,
            surfaceBuilder: surfaceBuilder,
          )
        : null;

    final sliverBar = switch (top) {
      TopBar.sliverAppBar when large => UnaSliverAppBar.large(
        title: Text(title),
        // Shown once, so it is styled where it is: light on the picture.
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle!,
                style: photo == null
                    ? null
                    : const TextStyle(color: Color(0xd9ffffff)),
              ),
        // The large title is white on the picture; the small one, in the
        // collapsed bar, keeps the bar's colour.
        largeTitleStyle: photo == null
            ? null
            : const TextStyle(color: Color(0xffffffff)),
        actions: actions,
        bottom: bottom,
        // Any widget: the picture, and over it whatever the app wants the
        // titles to be read on. The bar adds nothing.
        background: photo == null
            ? null
            : config.gradient
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(photo, fit: BoxFit.cover),
                  const _TitleGround(),
                ],
              )
            : Image.asset(photo, fit: BoxFit.cover),
        expandedHeight: photo == null ? null : 240,
        pinned: scrolling.isPinned,
        translucent: config.translucent,
      ),
      TopBar.sliverAppBar => UnaSliverAppBar(
        title: barTitle,
        actions: actions,
        bottom: bottom,
        pinned: scrolling.isPinned,
        floating: scrolling.isFloating,
        surfaceBehavior: behavior,
        translucent: config.translucent,
        surfaceBuilder: surfaceBuilder,
        // Over the picture, which then starts at the top of the screen as
        // it does behind a `UnaAppBar`, rather than under a band of bar.
        overlapsContent: behindBar,
      ),
      _ => null,
    };
    return UnaScaffold(
      appBar: appBar,
      banner: config.banner
          ? Padding(
              padding: EdgeInsets.all(gap(GapSize.sm)),
              child: UnaAlert(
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
      body: _Body(
        // A new page, scrolled to its top, whenever its shape changes.
        key: ValueKey((top, large, photo != null, behindBar, config.under)),
        sliverBar: sliverBar,
        photo: large ? null : photo,
        photoBehindBar: behindBar,
        photoLabel: photoLabel,
        sliver: sliver,
      ),
    );
  }

  /// The widget under the bar on this page, if it has one there: only a
  /// destination's first page does.
  Widget? _bottom(BuildContext context, BarBottom kind) {
    if (!root) return null;
    final theme = UnaTheme.of(context);
    final gap = theme.layoutTheme.gap;
    final margins = (theme.layoutTheme.pagePadding ?? const EdgeInsets.all(24))
        .resolve(Directionality.of(context));
    // At the page's margins, as the large title is, with room below.
    Widget inset(Widget child) => Padding(
      padding: EdgeInsets.fromLTRB(
        margins.left,
        0,
        margins.right,
        gap(GapSize.sm),
      ),
      child: child,
    );
    final choices = this.choices;
    final search = this.search;
    return switch (kind) {
      BarBottom.none => null,
      BarBottom.tabBar when choices != null => choices.tabBar(),
      BarBottom.segmentedControl when choices != null => inset(
        choices.segmentedControl(),
      ),
      // The chips scroll to the screen's edge and start at the margin.
      BarBottom.chipGroup when choices != null => Padding(
        padding: EdgeInsets.only(bottom: gap(GapSize.sm)),
        child: choices.chipGroup(
          EdgeInsets.only(left: margins.left, right: margins.right),
        ),
      ),
      BarBottom.searchField when search != null => inset(
        UnaSearchField(
          placeholder: Text(search.placeholder),
          onChanged: search.onChanged,
        ),
      ),
      _ => null,
    };
  }

  /// Whether a destination's first page shows a widget under its bar that
  /// picks one of its views, so that its content follows it.
  static bool choicesShownOf(BuildContext context) {
    final config = DemoScope.of(context);
    return config.under.chooses && config.topBar != TopBar.none;
  }

  /// Whether a destination's first page shows a search field under its
  /// bar, so that its content follows the query.
  static bool searchShownOf(BuildContext context) {
    final config = DemoScope.of(context);
    return config.under == BarBottom.searchField &&
        config.topBar != TopBar.none;
  }

  /// Search, and the filters when there is an end drawer (or more).
  static List<Widget> defaultActions(BuildContext context, DemoConfig config) {
    return [
      UnaIconButton(
        icon: const PhosphorIcon(PhosphorIconsRegular.magnifyingGlass),
        semanticLabel: 'Search',
        onPressed: () => showToast(context, 'Search'),
      ),
      if (config.endDrawer)
        UnaIconButton(
          icon: const PhosphorIcon(PhosphorIconsRegular.funnelSimple),
          semanticLabel: 'Filters',
          onPressed: () => openEndDrawer(context),
        )
      else
        UnaIconButton(
          icon: const PhosphorIcon(PhosphorIconsRegular.dotsThree),
          semanticLabel: 'More',
          onPressed: () => showToast(context, 'More'),
        ),
    ];
  }
}

/// The demo's `surfaceBuilder`: what a bar of the custom kind stands on.
/// The page colour, fading out down the bar, coming in as the page scrolls
/// under it: nothing at rest, all of it 32 points on.
Widget? _buildSurface(BuildContext context, UnaAppBarSurfaceState state) {
  if (state.scrolledUnder <= 0) return null;
  final page = UnaTheme.of(context).colorScheme.background;
  return Opacity(
    opacity: state.scrolledUnder,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [page, page, page.withValues(alpha: 0)],
          stops: const [0, .7, 1],
        ),
      ),
    ),
  );
}

/// What the demo lays over a large bar's picture, when asked, for the
/// white titles to be read on: a shade over the picture's lower half.
class _TitleGround extends StatelessWidget {
  const _TitleGround();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x00000000), Color(0x99000000)],
        stops: [.45, 1],
      ),
    ),
  );
}

/// A page's views, as one of the widgets that pick one under its bar.
@immutable
class DemoChoices<T> {
  const DemoChoices({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T value;

  /// Each view and its name.
  final List<(T, String)> options;

  final ValueChanged<T> onChanged;

  Widget tabBar() => UnaTabBar<T>(
    value: value,
    onChanged: onChanged,
    // The bar draws the hairline under both rows.
    showBorder: false,
    tabs: [
      for (final (v, label) in options) UnaTab(value: v, child: Text(label)),
    ],
  );

  Widget segmentedControl() => UnaSegmentedControl<T>(
    expands: true,
    value: value,
    onChanged: onChanged,
    segments: [
      for (final (v, label) in options)
        UnaSegment(value: v, label: Text(label)),
    ],
  );

  Widget chipGroup(EdgeInsetsGeometry padding) => UnaChipGroup<T>(
    value: value,
    onChanged: (v) {
      if (v is T) onChanged(v);
    },
    allowDeselection: false,
    wrap: false,
    padding: padding,
    items: [
      for (final (v, label) in options)
        UnaChipGroupItem(value: v, label: Text(label)),
    ],
  );
}

/// What a search field under a page's bar searches.
@immutable
class DemoSearch {
  const DemoSearch({required this.placeholder, required this.onChanged});

  final String placeholder;
  final ValueChanged<String> onChanged;
}

/// The page's scroll view, inset by the padding the scaffold gives its
/// body.
class _Body extends StatelessWidget {
  const _Body({
    required this.sliverBar,
    required this.photo,
    required this.photoBehindBar,
    required this.photoLabel,
    required this.sliver,
    super.key,
  });

  final Widget? sliverBar;

  /// A photograph as the page's first item.
  final String? photo;

  /// Whether [photo] starts at the top of the screen, behind the bar,
  /// rather than below the bar.
  final bool photoBehindBar;
  final String? photoLabel;
  final Widget sliver;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final layout = theme.layoutTheme;
    final media = MediaQuery.paddingOf(context);
    final margins = (layout.pagePadding ?? const EdgeInsets.all(24)).resolve(
      Directionality.of(context),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final maxWidth = layout.pageMaxWidth ?? double.infinity;
        // As a `UnaPageContainer` does: the content at most the page's width,
        // centred, inside the page margins.
        final side = math.max(0.0, (width - maxWidth) / 2);
        final photoHeight = math.min(280.0, width * .62);
        final topInset = sliverBar != null || photo != null ? 0.0 : media.top;
        // What the bars cover of the top of the body: the picture reaches
        // up under it, or starts below it. A sliver bar that does not
        // overlap takes its own room.
        final covered = media.top;
        final photoTop = photoBehindBar || sliverBar != null ? 0.0 : covered;

        return CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            ?sliverBar,
            if (photo != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: photoTop),
                  child: SizedBox(
                    height: (photoBehindBar ? covered : 0) + photoHeight,
                    child: Image.asset(
                      photo!,
                      fit: BoxFit.cover,
                      semanticLabel: photoLabel,
                    ),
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
              sliver: sliver,
            ),
          ],
        );
      },
    );
  }
}
