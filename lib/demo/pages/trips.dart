import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/demo/app_shell.dart';
import 'package:una_scaffolding/demo/content.dart';
import 'package:una_scaffolding/demo/data.dart';
import 'package:una_scaffolding/demo/demo_page.dart';
import 'package:una_scaffolding/paths.dart';

/// `/trips`: every trip; with a picker under the bar those coming up or
/// those behind you, and with a search field those that match. A row
/// opens its trip.
class TripsPage extends StatefulWidget {
  const TripsPage({super.key});

  @override
  State<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<TripsPage> {
  bool _past = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    // With a picker, the trips it picks; without, both sections.
    final picked = DemoPage.choicesShownOf(context);
    final searched = DemoPage.searchShownOf(context);
    return DemoPage(
      root: true,
      title: 'Trips',
      subtitle: '8 coming up, 12 behind you',
      photo: Photos.lake,
      photoLabel: 'A lake under mountains',
      choices: DemoChoices<bool>(
        value: _past,
        onChanged: (past) => setState(() => _past = past),
        options: const [(false, 'Upcoming'), (true, 'Past')],
      ),
      search: DemoSearch(
        placeholder: 'Search trips',
        onChanged: (query) => setState(() => _query = query),
      ),
      sliver: TripRows(
        show: picked ? _past : null,
        query: searched ? _query : '',
        onTap: (trip) => context.go(Paths.trip(trip)),
      ),
    );
  }
}

/// `/trips/:id`: one trip, pushed over the list. Its bar shows the back
/// button by itself.
class TripPage extends StatelessWidget {
  const TripPage({required this.trip, super.key});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final overline = theme.style.overline;
    final past = isPast(trip);
    return DemoPage(
      title: trip.place,
      subtitle: trip.when,
      photo: photoOf(trip),
      photoLabel: trip.place,
      actions: [
        UnaIconButton(
          icon: const PhosphorIcon(PhosphorIconsRegular.shareNetwork),
          semanticLabel: 'Share',
          onPressed: () => showToast(context, 'Shared ${trip.place}'),
        ),
      ],
      sliver: SliverMainAxisGroup(
        slivers: [
          UnaSliverListSection(
            margin: EdgeInsets.zero,
            children: [
              UnaListTile(
                leading: const PhosphorIcon(PhosphorIconsRegular.calendarBlank),
                title: const Text('When'),
                trailing: Text(trip.when, style: theme.textTheme.muted),
              ),
              UnaListTile(
                leading: const PhosphorIcon(PhosphorIconsRegular.users),
                title: const Text('Who'),
                trailing: Text(trip.who, style: theme.textTheme.muted),
              ),
              UnaListTile(
                leading: const PhosphorIcon(PhosphorIconsRegular.moon),
                title: const Text('Nights'),
                trailing: Text(
                  '${trip.nights}',
                  style: theme.textTheme.muted,
                ),
              ),
            ],
          ),
          const SliverToBoxAdapter(child: Gap.xl()),
          UnaSliverListSection(
            margin: EdgeInsets.zero,
            header: Text(overline.applyCase(past ? 'How it went' : 'The plan')),
            children: [
              for (var day = 1; day <= trip.nights + 1; day++)
                UnaListTile(
                  leading: UnaIconTile(
                    icon: Text('$day', style: theme.textTheme.small),
                  ),
                  title: Text('Day $day'),
                  subtitle: Text(dayPlan(day)),
                  showChevron: true,
                  onTap: () => context.go(Paths.day(trip, day)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// `/trips/:id/days/:day`: a day of a trip, a level further down. Back
/// goes to the trip, and back again to the list.
class DayPage extends StatelessWidget {
  const DayPage({required this.trip, required this.day, super.key});

  final Trip trip;
  final int day;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final text = theme.textTheme;
    final gap = theme.layoutTheme.gap;
    return DemoPage(
      title: 'Day $day',
      subtitle: trip.place,
      photo: Photos.all[(day + 1) % Photos.all.length],
      photoLabel: 'Day $day of ${trip.place}',
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap(GapSize.lg),
          children: [
            Text(dayPlan(day), style: text.lead),
            for (final body in Article.paragraphs.skip(day % 4).take(4))
              Text(body, style: text.p),
          ],
        ),
      ),
    );
  }
}
