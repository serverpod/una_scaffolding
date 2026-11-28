import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';
import 'package:una_scaffolding/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The demo has menus of its own; the browser's would open over them.
  if (kIsWeb) await BrowserContextMenu.disableContextMenu();
  // una bundles no fonts. Fetch the app's face before the first frame, so
  // it does not open in the fallback font and then reflow; and load Liquid
  // Glass's shaders, so the first glass surfaces are not a frame late.
  await Future.wait([
    loadAppFont(timeout: const Duration(seconds: 3)),
    LiquidGlass.initialize(),
  ]);
  // A link can open the demo set up: `?top=large&picture=1`.
  runApp(App(initialConfig: DemoConfig.fromQuery(Uri.base.queryParameters)));
}

/// The weights the text roles use, fetched up front so the text reflows
/// once rather than once per weight.
const _weights = [
  FontWeight.w400,
  FontWeight.w500,
  FontWeight.w600,
  FontWeight.w700,
];

/// Every text role in Geist, the face una's own docs are set in. One object
/// for the whole run; the method is a static tear-off, so the theme
/// compares equal however often it is built.
final appTextTheme = TextTheme.fromGoogleFont(GoogleFonts.geist);

/// Fetches the faces and completes once they are registered, or when
/// fetching fails or is disabled (offline, tests): the text then renders in
/// the fallback face.
Future<void> loadAppFont({
  Duration timeout = const Duration(seconds: 5),
}) async {
  try {
    for (final weight in _weights) {
      GoogleFonts.geist(fontWeight: weight);
    }
    appTextTheme;
    await GoogleFonts.pendingFonts().timeout(timeout);
  } on Object {
    // Keep the fallback.
  }
}

/// The brand colour: a clear sky blue, the colour of a blueprint.
const brandSeed = Color(0xFF0284C7);

/// Cool slate greys beside it.
const brandNeutral = Color(0xFF64748B);

final _lightScheme = ColorScheme.fromSeed(brandSeed, neutral: brandNeutral);
final _darkScheme = ColorScheme.fromSeed(
  brandSeed,
  neutral: brandNeutral,
  brightness: Brightness.dark,
);

/// The app's theme for one setting of the look, built once: an unequal
/// theme per build would be a theme change on every rebuild.
ThemeData themeFor(
  Brightness brightness, {
  required LiquidGlassMode glass,
  required bool webScrollEdge,
}) => _themes[(brightness, glass, webScrollEdge)] ??= ThemeData(
  colorScheme: brightness == Brightness.dark ? _darkScheme : _lightScheme,
  textTheme: appTextTheme,
  liquidGlass: LiquidGlassTheme(mode: glass, webScrollEdge: webScrollEdge),
);

final _themes = <(Brightness, LiquidGlassMode, bool), ThemeData>{};

/// The controls' own look: fixed dark chrome at the compact Crisp metrics,
/// whatever the demo screen beside it is set to, so it stays readable while
/// the screen is restyled.
final chromeTheme = ThemeData(
  brightness: Brightness.dark,
  colorScheme: const GraphiteColorScheme.dark(),
  style: StyleTokens.crisp,
  textTheme: appTextTheme,
  liquidGlass: const LiquidGlassTheme(mode: LiquidGlassMode.never),
);

/// Una Scaffolding: every way una frames a screen, with live toggles.
class App extends StatefulWidget {
  const App({this.initialConfig = const DemoConfig(), super.key});

  /// What the controls start at (tests start elsewhere).
  final DemoConfig initialConfig;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final _config = ValueNotifier(widget.initialConfig);

  @override
  void dispose() {
    _config.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DemoScope(
      notifier: _config,
      child: ValueListenableBuilder(
        valueListenable: _config,
        builder: (context, config, _) {
          final mode = config.glass.mode;
          return UnaApp(
            title: 'Una Scaffolding',
            debugShowCheckedModeBanner: false,
            themeMode: config.dark ? ThemeMode.dark : ThemeMode.light,
            theme: themeFor(
              Brightness.light,
              glass: mode,
              webScrollEdge: config.webScrollEdge,
            ),
            darkTheme: themeFor(
              Brightness.dark,
              glass: mode,
              webScrollEdge: config.webScrollEdge,
            ),
            home: const Shell(),
          );
        },
      ),
    );
  }
}
