# Working notes for `una_scaffolding`

**Una Scaffolding** shows every way [`una`](https://github.com/serverpod/una)
can frame a screen — the `Scaffold` and what goes in its slots — with live
toggles. It deploys to <https://scaffolding.unakit.dev/> on
every push to `main`, and nothing links to it: it is a page people reach by
URL.

`una`'s own `CLAUDE.md` is the reference for the package — theme
architecture, motion, glass, Liquid Glass, overlays, Flutter gotchas, test
habits. Una Social, Una Cowork, Una Banking and Una Dating are sibling apps
set up the same way.

## Depending on una

- `pubspec.yaml` takes `una` from git (`main`); `pubspec.lock` pins the
  commit. Move it with `flutter pub upgrade una` and commit the lock.
- A **gitignored** `pubspec_overrides.yaml` points it at a local checkout.
  With it in place the lock records a path: never commit that lock. To
  write a lock to commit, move the override aside, `flutter pub get`, and
  put it back.
- Only the public barrel (`package:una/una.dart`); no Material in the
  app's code (go_router pulls `material_ui` and `cupertino_ui` in for its
  default pages, which no route here uses).

## The app

- `config.dart` is the options: `DemoConfig`, one immutable value with
  every control, in a `ValueNotifier` that `DemoScope` (an
  `InheritedNotifier`) puts above `UnaApp.router`, so the router, the
  chrome, the controls and every page read it. It is also the URL's
  query: `toQuery()` writes only what differs from the default,
  `DemoConfig.fromQuery` reads it back.
- `router.dart` makes the one `GoRouter` (in `_AppState`, never per
  build: the app is rebuilt when the look changes, the router is not).
  The route table is in its doc comment: a `ShellRoute` whose builder is
  the chrome (`Shell`), inside it a `StatefulShellRoute` whose builder is
  the demo app's own `Scaffold` (`AppShell`), one `StatefulShellBranch`
  per destination (`/trips`, `/explore`, `/journal`, `/profile`), each
  with pages pushed under it (`/trips/:id/days/:day`, `/explore/:id`,
  `/journal/photos/:n`, `/profile/settings`). `paths.dart` names them.
  Every route's page is a `UnaPage` (`_page`): go_router gives an app that
  is neither Material nor Cupertino a page with no transition and no back
  gesture. The branch container is una's `DestinationStack`.
- **The options and the URL.** The config is the truth. The top-level
  `redirect` gives every location the config's query (and `/` the first
  page), so navigating never drops the options; a change of option `go`es
  to the same path with the new query inside `Router.neglect`, which
  replaces the browser's history entry instead of adding one. Pages are
  reached with `context.go` (declarative sub-routes), so a `go` that only
  changes the query keeps every page — the page keys are the route
  patterns — and nothing animates. `main()` reads the starting config from
  `Uri.base`; the app uses path URLs (`usePathUrlStrategy`), and the Pages
  deploy copies `index.html` to `404.html` so a deep link opens the app.
- **Shell and page.** `demo/app_shell.dart` is the app's `Scaffold`: the
  bottom bar (re-tapping the selected tab is
  `goBranch(i, initialLocation: true)`), toolbar or footer, FAB, both
  drawers and the bottom sheet (`Glass(level: GlassLevel.bar)` in the
  floating bar's shape). It is a plain `Scaffold`, not a
  `NavigationScaffold`, because the controls set the bar's `floating`,
  `showLabels` and `actionPlacement` and swap it for a `Toolbar`; an app
  with ordinary destinations uses `NavigationScaffold`, which takes the
  same slots. `demo/demo_page.dart`'s `DemoPage` is each
  page's own `Scaffold`: top bar (none, `AppBar`, `SliverAppBar` plain or
  `.large`, pinned, floating or unpinned), on a destination's first page a
  `bottom:` built from the page's `DemoChoices` (`TabBar`,
  `SegmentedControl`, `ChipGroup`) or `DemoSearch` (`SearchField`) —
  pages read `DemoPage.choicesShownOf` / `searchShownOf` so their content
  follows only what is shown — banner, content in a
  `CustomScrollView` inset by the `MediaQuery` padding the scaffolds hand
  down. No bar sets `leading`: una's bar finds the shell's drawer for its
  menu button, or shows the back button on a pushed page. A pushed page
  keeps an `AppBar` when the top bar is none. A page opens the shell's end
  drawer with `Scaffold.withDrawerOf(context, end: true)`, which finds it
  past the page's own scaffold.
- On iOS a pushed page's edge swipe goes back and a root page's opens the
  shell's drawer, with nothing in the app: the page route claims the edge
  from the scaffold around its navigator.
- `main.dart` builds the themes once per (brightness, Liquid Glass mode,
  `webScrollEdge`, which is on by default here): `ColorScheme.fromSeed(brandSeed, neutral:
  brandNeutral)`, text in Geist through a static `GoogleFonts` tear-off.
  `chromeTheme` is the panel's fixed dark chrome (Graphite, Crisp, never
  Liquid Glass), as the una example's theme editor does it.
- `shell.dart` docks `ControlsPanel` beside the demo from 860 wide
  (`Shell.dockFrom`), the demo in a `PhoneFrame` or across the area
  (form factor from the area's width); below that the demo is full screen
  at the app's own form factor, with an `OptionsButton` that opens
  `Controls` in a `Sheet` on the root navigator. The panel shows the
  router's path (a phone frame has no address bar).
- **A control that cannot change the screen as it is set up is
  disabled**, and its hint says what it is for (`_Choice.enabledOf`
  greys a single segment, a null `onChanged` the whole control). The
  config keeps the value anyway, so turning the control's condition back
  on restores it; what a value means in a combination that cannot draw it
  is resolved in one place (`DemoConfig.effectiveScrolling`: a large
  title asked to float is unpinned). Labels are the widget and parameter
  names (`AppBar`, `SliverAppBar`, `SegmentedControl`), never a nickname,
  and a choice whose names do not fit across the panel is a `_Pick`
  (a `Select`), not a segmented control that truncates them.
- `demo/demo_stage.dart` hosts the `ShellRoute`'s navigator under a theme
  pinned to the stage's form factor and a `Toaster` of its own, so
  drawers, pushed pages, toasts and menus stay inside the phone frame. The
  navigator moves (it has a global key) when the layout changes.
- `demo/pages/*.dart`, `demo/content.dart` and `demo/data.dart` are the
  pages: trips (rows, a trip, a day), places (a grid, a place), a journal
  (an article, photographs), a profile and settings. All fictional.
- `widgets/phone_frame.dart` draws a 393 × 852 device with a status bar,
  island and home indicator, and tells the screen about them through
  `MediaQuery` padding (59 top, 34 bottom), so bars lay out as on a phone.
  It scales down to fit, never up.

## Tests

- `test/navigation_test.dart`: a deep link opens a page with a back
  button that pops to the list; a row pushes and the URL changes, three
  levels down and back; each branch keeps its stack and the selected tab
  pops it; options are the query and survive navigation; a link sets page
  and options; a bad path goes to the first page; a first page's bar finds
  the shell's drawer; each picker under either bar and the search field;
  the sliver bar's three ways of scrolling; on iOS the edge swipe takes a
  pushed page back and opens the drawer on a first page; the picture
  starts at the top of the screen behind a small bar that lets it show
  and below a filled one, in every material; both drawers are swiped shut
  by a finger and a mouse.
- `test/combinations_test.dart` builds every top bar × material × picture
  × six bottoms at a phone's and a desktop's size: 3 × 4 × 2 × 6 × 2 =
  288 tests. An exception or an overflow fails it.
  - Each opens at a rotating page: every first page and a pushed page of
    each.
  - What is under the bar, the large title, the scrolling and the other
    options rotate too.
  - Each scrolls down, far down, and back past the top.
- `test/interactions_test.dart` opens the drawers, dismisses the banner,
  raises a toast, drives the docked panel and the phone's sheet, checks
  that options which cannot apply are disabled (the scrim without a
  transparent bar, the surface switch on bare glass or on a transparent
  bar with no scrim, a bottom material with no bottom bar), that each
  bar's own material reaches its bar, and parses and writes a query (old
  links: `top=large`/`sliver`, `tabs=1`, `scrim=dark`).
- `test/drawer_test.dart` taps every first page's menu button under both
  bars and every material.
- `test/mac_swipe_test.dart`: on macOS a mouse drag from the start edge
  takes a pushed page back, inside the phone frame.
- `test/app_icons_test.dart` paints the mark;
  `UPDATE_APP_ICONS=1 flutter test test/app_icons_test.dart` rewrites the
  web icons from `ScaffoldingMarkPainter`.
- `test/support.dart` has the shared helpers: window sizes, `pumpApp`,
  `settle`, finders for the page on top.
- `pumpApp` keys the `App` anew each time, so a second pump in one test
  starts over rather than keeping the last one's state.
- Tests run as Android, so Auto is frosted; the combinations include
  Liquid Glass On and `always` bars, which the package draws at its
  standard tier headless.
- Never `pumpAndSettle` (Liquid Glass, springs): `settle` pumps fixed
  frames. Never call `LiquidGlass.initialize()` in a test.

## What the controls map to

- **Top bar.** Widget: none, `Scaffold.appBar: AppBar`, or a
  `SliverAppBar` as the first sliver. Large title: `SliverAppBar.large`.
  Scrolling: `pinned` and `floating` (`SliverScroll`; a large title asked
  to float is unpinned, `DemoConfig.effectiveScrolling`). Under the
  toolbar: the bar's `bottom:`, on a destination's first page only and
  off when there is no bar — a `TabBar<T>`, `SegmentedControl<T>` or
  `ChipGroup<T>` (value + `onChanged`, page state) or a `SearchField`.
- **Picture at the top.** On a large bar its `background`, as it is:
  the bar adds no ground for the titles, and **Gradient under the title**
  (`gradient`, off by default) is the app's own, a `Stack` of the picture
  and a gradient of the page colour. With a small bar it is the page's
  first item: from the top of the screen, behind the bar, where the bar
  lets it show (Liquid Glass, by `AppBar.usesLiquidGlass`; transparent;
  or a filled bar that is bare until scrolled), under an `AppBar` (the
  scaffold lays bars over the body) or a `SliverAppBar` with
  `overlapsContent: true`; and *below* a filled bar that shows its
  surface, which would cover the picture's top. A bar over the picture is
  given `surfaceBehavior: AppBarSurfaceBehavior.always`, which on Liquid
  Glass is what keeps the scroll edge, and the title readable, at rest;
  otherwise the bar is given none and its own default stands (always for
  a filled bar, once scrolled for glass).
- **Surface only when scrolled** passes `whenScrolled`; it is disabled
  where it cannot change anything (a large title, a Liquid Glass bar with
  nothing under it, a transparent bar with no scrim).
- **Liquid Glass**, the first section: the app's setting (Auto, On or
  Off: `ThemeData.liquidGlass.mode`), then each bar's own over it, one
  `BarMaterial` each. Follow app is no mode of the bar's own (the default
  for both): the bar is glass where the app is, at the phone and tablet
  form factors for the top bar. Filled is `LiquidGlassMode.never`, Liquid
  Glass is `always`. The top bar takes them as `liquidGlass:` and, for
  Transparent, `variant: AppBarVariant.transparent` with `never`. The
  bottom bar (a `BottomNavigationBar` or a `Toolbar`) has no parameter:
  its mode is `BottomNavigationBarTheme.liquidGlass`, set in a `Theme`
  around the bar (`_bottomBarThemeOf`, derived once per theme and mode in
  an `Expando`); it has no transparent.
- **Scrim**, a transparent top bar's: una draws nothing behind such a
  bar. On, the demo passes `scrim:` a gradient of the page colour
  (`_Scrim`).
- **Soft edge on the web** is `LiquidGlassTheme.webScrollEdge`, on by
  default in this app: without it, in a browser, a top bar that is glass
  only by Auto is solid, and "Follow app" looked like a filled bar beside
  a glass bottom bar. A bar or an app that says `always` keeps the edge
  either way.
- **Along the bottom**, on the app's `Scaffold`: none,
  `bottomNavigationBar: BottomNavigationBar`, `bottomNavigationBar:
  Toolbar`, or `footer:`. Floating is the bar's or the toolbar's
  `floating`; Labels is `showLabels`; Primary action is `action:` (a
  `NavigationAction`) with `actionPlacement:` (on the floating Liquid
  Glass bar it always stands beside the tabs, so Between is disabled
  there, by the bottom bar's own material).
- **Extras**: `floatingActionButton`, `drawer`, `endDrawer` and
  `bottomSheet` on the app's `Scaffold`; `banner` on each page's.
- **Look**: `themeMode`. **View** (docked panel only): the screen
  in a `PhoneFrame` or across the area.
- Bar buttons are `IconButton`s with no variant: the bar picks ghost or a
  capsule. A `Toolbar` does not pick, so its buttons are `IconButton.ghost`.

## Looking at it

`flutter build web --release --base-href /`, copy `build/web/index.html`
to `404.html`, and serve `build/web` with something that answers an
unknown path with the app (plain `python3 -m http.server` 404s a deep
link such as `/trips/lofoten`; open `/` and navigate, or use a server with
an SPA fallback). A URL sets the demo up
(`/trips/lofoten?top=appBar&picture=0&dark=1`), which is also how to
screenshot a configuration with headless Chrome (`--headless=new
--screenshot --window-size=1440,900 <url>`). Headless Chrome has a
minimum window width of about 500, so phone-sized shots need a
device-emulating browser instead.

In-app back (the bar's button) pushes a new browser history entry for the
page it returns to, as with Material and go_router: the browser's back
button after it goes forward again.
