# Una Scaffolding

This is the test bed for una's `UnaScaffold` and bars, used while
developing the package; for example apps, see the four demo apps,
[Una Social](https://social.unakit.dev/),
[Una Cowork](https://cowork.unakit.dev/),
[Una Banking](https://banking.unakit.dev/) and
[Una Dating](https://dating.unakit.dev/).

Every way [una](https://github.com/serverpod/una), a Flutter UI package, can
frame a screen — app bars and sliver bars, any widget under them, Liquid
Glass, bottom bars, toolbars, footers, drawers, banners and sheets — with
live toggles, in a small app whose pages push and pop with una's
transitions and back gestures, each tab keeping its own stack, every page
at a URL of its own (`go_router`).

**Try it:** <https://scaffolding.unakit.dev/>

On a wide window the controls are docked at the side and the screen they
build is shown in a phone frame or across the whole area; on a phone the
screen is full screen and a small **Options** button brings the controls
up in a sheet.

## What it toggles

- **Top bar** — none, a `UnaAppBar` or a `UnaSliverAppBar`, on each page's own
  `UnaScaffold`. A `UnaSliverAppBar` can have a large title (`.large`) and be
  pinned, floating or unpinned. Under the toolbar (`bottom:`, which takes
  any widget): a `UnaTabBar`, a `UnaSegmentedControl` or a `UnaChipGroup`
  picking what the page shows, or a `UnaSearchField` filtering it. A
  photograph at the top (the large bar's `background`, or the page's first
  item behind a small bar: a `UnaSliverAppBar` lies over it with
  `overlapsContent`); a surface always or only when scrolled. A pushed
  page's bar shows the back button by itself. Options that cannot change
  the screen as it is set up are disabled.
- **Top bar material** — a bar with a title, one with only its buttons, or
  one over a surface of the app's own (`surfaceBuilder`); `translucent` on
  or off; the app's Liquid Glass setting, or Liquid Glass everywhere
  (`liquidGlass: LiquidGlassMode.always`); and
  `LiquidGlassTheme.webScrollEdge`, the soft scroll edge in a browser.
- **Bottom** — on the app's own `UnaScaffold`, around the pages: none, a
  `UnaBottomNavigationBar` (one tab per `StatefulShellBranch`, floating or
  docked, labels, a `UnaNavigationAction` between the tabs or detached), a
  `UnaToolbar` (floating or docked), or a `UnaScaffold.footer` with buttons. It
  is a plain `UnaScaffold` so that the controls can reach into the bar; an
  app with ordinary destinations uses `UnaNavigationScaffold`, which takes
  the same slots.
- **Extras** — a floating action button, a drawer (whose menu button each
  first page's bar finds by itself) and an end drawer, a banner and a
  bottom sheet in the bars' glass (`UnaGlassLevel.bar`).
- **Look** — light or dark, and Liquid Glass Auto, On or Off for the whole
  app. The form factor follows the window.
- **View** — on a wide window, the screen in a phone frame or across the
  whole area.

## Pages and links

Trips, Explore, Journal and Profile each keep a stack: `/trips` →
`/trips/lofoten` → `/trips/lofoten/days/2`, `/explore/seceda`,
`/journal/photos/1`, `/profile/settings`. Tap the selected tab to go back
to its first page. The options are the URL's query, beside the path, so a
link reproduces both the page and the setup
(`/trips/lofoten?top=appBar&picture=0&dark=1`): a switch is `1` or `0`, an
option is named as in the code. See `DemoConfig.fromQuery` in
`lib/config.dart` for the names. Changing an option rewrites the query
without adding to the browser's history.

The trips, places and people in the demo are fictional. The photographs
are credited in [assets/images/README.md](assets/images/README.md). The
icons are rendered from the mark in `lib/widgets/logo.dart`
(`UPDATE_APP_ICONS=1 flutter test test/app_icons_test.dart`).

## Running it

```bash
flutter pub get
flutter run -d chrome
```

una comes from git on purpose. `pubspec.yaml` follows its `main` branch,
since this app is a test bed for changes to una that are not released yet,
and `pubspec.lock` pins the commit. To work against a local checkout of una,
add a `pubspec_overrides.yaml` (it is gitignored):

```yaml
dependency_overrides:
  una:
    path: ../una
```

`flutter analyze`, `flutter test` and
`dart format --output=none --set-exit-if-changed lib test` are what CI
runs.

## Licence

MIT; see [LICENSE](LICENSE).
