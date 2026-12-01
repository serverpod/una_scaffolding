import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';
import 'package:una_scaffolding/demo/app_shell.dart';
import 'package:una_scaffolding/demo/data.dart';
import 'package:una_scaffolding/demo/pages/explore.dart';
import 'package:una_scaffolding/demo/pages/journal.dart';
import 'package:una_scaffolding/demo/pages/profile.dart';
import 'package:una_scaffolding/demo/pages/trips.dart';
import 'package:una_scaffolding/paths.dart';
import 'package:una_scaffolding/shell.dart';

/// The app's routes:
///
/// ```text
/// ShellRoute                     the chrome: controls beside the stage
///   StatefulShellRoute           the app's UnaScaffold: bars, drawers, FAB
///     /trips                     Trips
///       :id                      a trip
///         days/:day              a day of it
///     /explore                   Explore
///       :id                      a place
///     /journal                   Journal
///       photos/:n                a photograph
///     /profile                   Profile
///       settings                 Settings
/// ```
///
/// Every page is a `UnaPage`, so a push slides in with una's transition and
/// can be swiped back; every branch keeps its own stack. The URL's query is
/// the [DemoConfig]: [config] is the truth, and every location the router
/// arrives at is given its query, so a link reproduces the screen and the
/// options and navigating never drops them.
GoRouter createRouter({
  required ValueNotifier<DemoConfig> config,
  String initialLocation = Paths.trips,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    redirect: (context, state) {
      final uri = state.uri;
      final path = uri.path.isEmpty || uri.path == '/' ? Paths.trips : uri.path;
      final query = config.value.toQuery();
      if (path == uri.path && mapEquals(uri.queryParameters, query)) {
        return null;
      }
      return locationOf(path, query);
    },
    // A path that names nothing: the first page.
    onException: (context, state, router) => router.go(Paths.trips),
    routes: [
      ShellRoute(
        pageBuilder: (context, state, child) => UnaPage<void>(
          key: state.pageKey,
          child: Shell(child: child),
        ),
        routes: [
          StatefulShellRoute(
            pageBuilder: (context, state, navigationShell) => UnaPage<void>(
              key: state.pageKey,
              child: AppShell(navigationShell: navigationShell),
            ),
            // Switching destinations slides the page in as una does.
            navigatorContainerBuilder: (context, navigationShell, children) =>
                DestinationStack(
                  index: navigationShell.currentIndex,
                  builders: [for (final child in children) (_) => child],
                ),
            branches: [
              StatefulShellBranch(
                routes: [
                  _page(
                    Paths.trips,
                    (state) => const TripsPage(),
                    routes: [
                      _page(
                        ':id',
                        (state) => TripPage(trip: _trip(state)!),
                        redirect: (context, state) =>
                            _trip(state) == null ? Paths.trips : null,
                        routes: [
                          _page(
                            'days/:day',
                            (state) =>
                                DayPage(trip: _trip(state)!, day: _day(state)!),
                            redirect: (context, state) => _day(state) == null
                                ? switch (_trip(state)) {
                                    final trip? => Paths.trip(trip),
                                    null => Paths.trips,
                                  }
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  _page(
                    Paths.explore,
                    (state) => const ExplorePage(),
                    routes: [
                      _page(
                        ':id',
                        (state) => PlacePage(place: _place(state)!),
                        redirect: (context, state) =>
                            _place(state) == null ? Paths.explore : null,
                      ),
                    ],
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  _page(
                    Paths.journal,
                    (state) => const JournalPage(),
                    routes: [
                      _page(
                        'photos/:n',
                        (state) => PhotoPage(index: _photo(state)!),
                        redirect: (context, state) =>
                            _photo(state) == null ? Paths.journal : null,
                      ),
                    ],
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  _page(
                    Paths.profile,
                    (state) => const ProfilePage(),
                    routes: [
                      _page('settings', (state) => const SettingsPage()),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// [path] with [query], or with none when it is empty.
String locationOf(String path, Map<String, String> query) =>
    Uri(path: path, queryParameters: query.isEmpty ? null : query).toString();

/// A route whose page is a `UnaPage`: go_router gives an app it does not
/// recognise as Material or Cupertino a page with no transition and no
/// back gesture.
GoRoute _page(
  String path,
  Widget Function(GoRouterState state) build, {
  GoRouterRedirect? redirect,
  List<RouteBase> routes = const [],
}) => GoRoute(
  path: path,
  redirect: redirect,
  routes: routes,
  pageBuilder: (context, state) => UnaPage<void>(
    key: state.pageKey,
    name: state.matchedLocation,
    child: build(state),
  ),
);

Trip? _trip(GoRouterState state) => tripById(state.pathParameters['id']!);

int? _day(GoRouterState state) {
  final trip = _trip(state);
  final day = int.tryParse(state.pathParameters['day'] ?? '');
  if (trip == null || day == null || day < 1 || day > trip.nights + 1) {
    return null;
  }
  return day;
}

Place? _place(GoRouterState state) => placeById(state.pathParameters['id']!);

int? _photo(GoRouterState state) {
  final n = int.tryParse(state.pathParameters['n'] ?? '');
  if (n == null || n < 1 || n > journalPhotos.length) return null;
  return n - 1;
}
