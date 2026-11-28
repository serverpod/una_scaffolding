# Una Scaffolding

Every way [una](https://github.com/vlidholt/una), a Flutter UI package, can
frame a screen — app bars and sliver bars, Liquid Glass, bottom bars,
toolbars, footers, drawers, banners and sheets — on one screen, with live
toggles.

**Try it:** <https://vlidholt.github.io/una_scaffolding/>

<p>
  <img src="docs/desktop.png" alt="Una Scaffolding on a desktop: the controls docked beside a phone frame showing a large title over a photograph" width="72%">
  <img src="docs/phone.jpg" alt="Una Scaffolding on a phone: the demo screen full screen with the Options button" width="24%">
</p>

On a wide window the controls are docked at the side and the screen they
build is shown in a phone frame or across the whole area; on a phone the
screen is full screen and a small **Options** button brings the controls
up in a sheet.

## What it toggles

- **Top bar** — none, `AppBar`, a pinned `SliverAppBar` or
  `SliverAppBar.large`; a photograph at the top (under the bar, or the large
  bar's `background`, pinned or not); a fill always or only when scrolled.
- **Bar material** — una's own bar, the app's Liquid Glass setting, or
  Liquid Glass everywhere (`liquidGlass: LiquidGlassMode.always`); and
  `LiquidGlassTheme.webScrollEdge`, the soft scroll edge in a browser.
- **Bottom** — none, a `BottomNavigationBar` (floating or docked, labels,
  a `NavigationAction` between the tabs or detached), a `Toolbar`, or a
  `Scaffold.footer` with buttons.
- **Extras** — a floating action button, a drawer and an end drawer, a
  banner and a bottom sheet.
- **Page** — rows, a grid of cards or a long article.
- **Look** — light or dark, and Liquid Glass Auto, On or Off for the whole
  app. The form factor follows the window.

A link can open it set up: every control has a query parameter, an option
is named as in the code, a switch is `1` or `0`
(`?top=appBar&picture=1&material=liquid&bottom=toolbar&dark=1`). See
`DemoConfig.fromQuery` in `lib/config.dart` for the names.

The trips, places and people in the demo are fictional. The photographs
are credited in [assets/images/README.md](assets/images/README.md). The
icons are rendered from the mark in `lib/widgets/logo.dart`
(`UPDATE_APP_ICONS=1 flutter test test/app_icons_test.dart`).

## Running it

```bash
flutter pub get
flutter run -d chrome
```

una is not on pub.dev: `pubspec.yaml` takes it from git and
`pubspec.lock` pins the commit. To work against a local checkout of una,
add a `pubspec_overrides.yaml` (it is gitignored):

```yaml
dependency_overrides:
  una:
    path: ../una
```

## License

MIT; see [LICENSE](LICENSE).
