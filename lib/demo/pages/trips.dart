import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/demo/app_shell.dart';
import 'package:una_scaffolding/demo/content.dart';
import 'package:una_scaffolding/demo/data.dart';
import 'package:una_scaffolding/demo/page_frame.dart';
import 'package:una_scaffolding/paths.dart';

/// `/trips`: every trip, or with the tabs under the bar those coming up or
/// those behind you. A row opens its trip.
class TripsPage extends StatefulWidget {
  const TripsPage({super.key});

  @override
  State<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<TripsPage> {
  bool _past = false;

  @override
  Widget build(BuildContext context) {
    // With the tabs, the trips they pick; without, both sections.
    final tabbed = DemoPage.tabsShownOf(context);
    return DemoPage(
      root: true,
      title: 'Trips',
      subtitle: '8 coming up, 12 behind you',
      photo: Photos.lake,
      photoLabel: 'A lake under mountains',
      tabs: TabBar<bool>(
        value: _past,
        onChanged: (past) => setState(() => _past = past),
        // The bar draws the hairline under both rows.
        showBorder: false,
        tabs: const [
          Tab(value: false, child: Text('Upcoming')),
          Tab(value: true, child: Text('Past')),
        ],
      ),
      sliver: TripRows(
        show: tabbed ? _past : null,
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
    final theme = Theme.of(context);
    final overline = theme.style.overline;
    final past = isPast(trip);
    return DemoPage(
      title: trip.place,
      subtitle: trip.when,
      photo: photoOf(trip),
      photoLabel: trip.place,
      actions: [
        IconButton(
          icon: const PhosphorIcon(PhosphorIconsRegular.shareNetwork),
          semanticLabel: 'Share',
          onPressed: () => showToast(context, 'Shared ${trip.place}'),
        ),
      ],
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverListSection(
            margin: EdgeInsets.zero,
            children: [
              ListTile(
                leading: const PhosphorIcon(PhosphorIconsRegular.calendarBlank),
                title: const Text('When'),
                trailing: Text(trip.when, style: theme.textTheme.muted),
              ),
              ListTile(
                leading: const PhosphorIcon(PhosphorIconsRegular.users),
                title: const Text('Who'),
                trailing: Text(trip.who, style: theme.textTheme.muted),
              ),
              ListTile(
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
          SliverListSection(
            margin: EdgeInsets.zero,
            header: Text(overline.applyCase(past ? 'How it went' : 'The plan')),
            children: [
              for (var day = 1; day <= trip.nights + 1; day++)
                ListTile(
                  leading: IconTile(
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
    final theme = Theme.of(context);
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
