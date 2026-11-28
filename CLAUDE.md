# Working notes for `una_scaffolding`

**Una Scaffolding** shows every way [`una`](https://github.com/vlidholt/una)
can frame a screen — the `Scaffold` and what goes in its slots — with live
toggles. It deploys to <https://vlidholt.github.io/una_scaffolding/> on
every push to `main`, and nothing links to it: it is a page people reach by
URL.

`una`'s own `CLAUDE.md` is the reference for the package — theme
architecture, motion, glass, Liquid Glass, overlays, Flutter gotchas, test
habits — and `una_social` is the sibling app this setup is copied from.

## Depending on una

- `pubspec.yaml` takes `una` from git (`main`); `pubspec.lock` pins the
  commit. Move it with `flutter pub upgrade una` and commit the lock.
- A **gitignored** `pubspec_overrides.yaml` points it at a local checkout.
  With it in place the lock records a path: never commit that lock. To
  write a lock to commit, move the override aside, `flutter pub get`, and
  put it back.
- Only the public barrel (`package:una/una.dart`); no Material.

## The app

- `config.dart` is the whole state: `DemoConfig`, one immutable value with
  every control, in a `ValueNotifier` that `DemoScope` (an
  `InheritedNotifier`) puts above `UnaApp`, so the shell, the controls in
  the panel or the sheet, and the demo in its own navigator all read it.
  `DemoConfig.fromQuery` reads the same settings from the URL's query.
- `main.dart` builds the themes once per (brightness, Liquid Glass mode,
  `webScrollEdge`): `ColorScheme.fromSeed(brandSeed, neutral:
  brandNeutral)`, text in Geist through a static `GoogleFonts` tear-off.
  `chromeTheme` is the panel's fixed dark chrome (Graphite, Crisp, never
  Liquid Glass), as the una example's theme editor does it.
- `shell.dart` docks `ControlsPanel` beside the demo from 860 wide
  (`Shell.dockFrom`), the demo in a `PhoneFrame` or across the area
  (form factor from the area's width); below that the demo is full screen
  at the app's own form factor, with an `OptionsButton` that opens
  `Controls` in a `Sheet` (no barrier blur: the screen above is the point).
- `demo/demo_stage.dart` gives the demo its own `Navigator` (under
  `HeroControllerScope.none`) and `Toaster`, so drawers, toasts and menus
  stay inside the phone frame. Its first route is `DemoScreen`.
- `demo/demo_screen.dart` assembles one `Scaffold` from the config. The
  body is always a `CustomScrollView` so a `SliverAppBar` can be its first
  sliver; it insets itself by the `MediaQuery` padding the scaffold gives
  the body (a `CustomScrollView` does not, unlike a `ListView`) and caps
  the content at the theme's page width. The page is keyed by (top bar,
  content, picture), so a change of shape starts at the top.
- `demo/content.dart` and `demo/data.dart` are the page: rows
  (`SliverListSection`s), a `SliverGrid` of cards, an article. All
  fictional.
- `widgets/phone_frame.dart` draws a 393 × 852 device with a status bar,
  island and home indicator, and tells the screen about them through
  `MediaQuery` padding (59 top, 34 bottom), so bars lay out as on a phone.
  It scales down to fit, never up.

## What the controls map to

- Bar material: Filled is `liquidGlass: LiquidGlassMode.never` on the bar,
  Follow app is null (the theme's mode decides; on desktop form factor the
  bar is una's own, and in a browser a glass bar is solid unless
  `LiquidGlassTheme.webScrollEdge`), Liquid Glass is `always`.
  `webScrollEdge` only matters for Follow app: a bar that says `always`
  keeps the edge either way.
- Liquid Glass bars are always `whenScrolled`; a solid one always shows its
  surface. The "fill only when scrolled" switch is for the filled bar.
- The bottom bar has no `liquidGlass` of its own: the app's mode decides.
- Bar buttons are `IconButton`s with no variant: the bar picks ghost or a
  capsule. A `Toolbar` does not pick, so its buttons are `IconButton.ghost`.

## Tests

- `test/combinations_test.dart` builds every top bar × material × picture ×
  six bottoms at a phone's and a desktop's size (288 tests), rotating the
  content and the other options through them, scrolls down, far down and
  back past the top; an exception or an overflow fails it.
- `test/interactions_test.dart` opens the drawers, dismisses the banner,
  raises a toast, drives the docked panel and the phone's sheet, and
  parses a query. `test/drawer_test.dart` taps every bar's own menu button.
- Tests run as Android, so Auto is frosted; the combinations include
  Liquid Glass On and `always` bars, which the package draws at its
  standard tier headless.
- Never `pumpAndSettle` (Liquid Glass, springs): `settle` pumps fixed
  frames. Never call `LiquidGlass.initialize()` in a test.
- `UPDATE_APP_ICONS=1 flutter test test/app_icons_test.dart` rewrites the
  web icons from `ScaffoldingMarkPainter`.

## Looking at it

`flutter build web --release`, then serve `build/web` (`python3 -m
http.server`). A query sets the demo up (`?top=appBar&picture=1&dark=1`),
which is also how to screenshot a configuration with headless Chrome
(`--headless=new --screenshot --window-size=1440,900 <url>`). Headless
Chrome has a minimum window width of about 500, so phone-sized shots need
a device-emulating browser instead.
