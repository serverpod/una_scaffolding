import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';
import 'package:una_scaffolding/demo/app_shell.dart';

/// One page of the demo: its own `Scaffold`, inside the branch navigator
/// the router put it in, with what belongs to the page — its top bar (from
/// the [DemoConfig]), the banner and the content. What belongs to the app
/// (the bottom bar, the drawers, the FAB) is the shell's.
///
/// The bar has no `leading`: una's bar shows the button the page's place
/// calls for, the shell's menu button on a destination's first page and
/// the back button on a page pushed over it.
///
/// The body is always a `CustomScrollView`, so a `SliverAppBar` can be its
/// first sliver; it insets itself by the padding the scaffold gives the
/// body (a `CustomScrollView` does not, unlike a `ListView`) and caps the
/// content at the theme's page width.
class DemoPage extends StatelessWidget {
  const DemoPage({
    required this.title,
    this.subtitle,
    this.photo,
    this.photoLabel,
    this.tabs,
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

  /// A `TabBar` for the bar's `bottom`, shown when the tabs option is on
  /// and the page has a bar.
  final Widget? tabs;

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
    final theme = Theme.of(context);
    final gap = theme.layoutTheme.gap;

    final top = !root && config.topBar == TopBar.none
        ? TopBar.appBar
        : config.topBar;
    final photo = config.picture ? this.photo : null;
    final bottom = config.tabs && top != TopBar.none ? tabs : null;
    final actions = this.actions ?? defaultActions(context, config);

    final appBar = top == TopBar.appBar
        ? AppBar(
            title: Text(title),
            actions: actions,
            bottom: bottom,
            surfaceBehavior: config.whenScrolled
                ? AppBarSurfaceBehavior.whenScrolled
                : AppBarSurfaceBehavior.always,
            liquidGlass: config.material.mode,
          )
        : null;

    final sliverBar = top == TopBar.large
        ? SliverAppBar.large(
            title: Text(title),
            subtitle: subtitle == null ? null : Text(subtitle!),
            actions: actions,
            bottom: bottom,
            background: photo == null
                ? null
                : Image.asset(photo, fit: BoxFit.cover),
            expandedHeight: photo == null ? null : 240,
            liquidGlass: config.material.mode,
          )
        : null;

    return Scaffold(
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
      body: _Body(
        // A new page, scrolled to its top, whenever its shape changes.
        key: ValueKey((top, photo != null, bottom != null)),
        sliverBar: sliverBar,
        photo: top == TopBar.large ? null : photo,
        photoLabel: photoLabel,
        sliver: sliver,
      ),
    );
  }

  /// Whether a destination's first page shows its tabs under the bar, so
  /// that its content follows them.
  static bool tabsShownOf(BuildContext context) {
    final config = DemoScope.of(context);
    return config.tabs && config.topBar != TopBar.none;
  }

  /// Search, and the filters when there is an end drawer (or more).
  static List<Widget> defaultActions(BuildContext context, DemoConfig config) {
    return [
      IconButton(
        icon: const PhosphorIcon(PhosphorIconsRegular.magnifyingGlass),
        semanticLabel: 'Search',
        onPressed: () => showToast(context, 'Search'),
      ),
      if (config.endDrawer)
        IconButton(
          icon: const PhosphorIcon(PhosphorIconsRegular.funnelSimple),
          semanticLabel: 'Filters',
          onPressed: () => openEndDrawer(context),
        )
      else
        IconButton(
          icon: const PhosphorIcon(PhosphorIconsRegular.dotsThree),
          semanticLabel: 'More',
          onPressed: () => showToast(context, 'More'),
        ),
    ];
  }
}

/// The page's scroll view, inset by the padding the scaffold gives its
/// body.
class _Body extends StatelessWidget {
  const _Body({
    required this.sliverBar,
    required this.photo,
    required this.photoLabel,
    required this.sliver,
    super.key,
  });

  final Widget? sliverBar;

  /// A photograph as the page's first item, from the top of the screen,
  /// behind the bar if there is one.
  final String? photo;
  final String? photoLabel;
  final Widget sliver;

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
        final photoHeight = math.min(280.0, width * .62);
        final topInset = sliverBar != null || photo != null ? 0.0 : media.top;

        return CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            ?sliverBar,
            if (photo != null)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: media.top + photoHeight,
                  child: Image.asset(
                    photo!,
                    fit: BoxFit.cover,
                    semanticLabel: photoLabel,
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
