import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/demo/data.dart';

/// Trips as rows, in a section each for those coming up and those behind
/// you; [show] leaves out the other, and [query] the trips it does not
/// match.
class TripRows extends StatelessWidget {
  const TripRows({required this.onTap, this.show, this.query = '', super.key});

  final ValueChanged<Trip> onTap;

  /// Only the trips coming up (false) or behind you (true); null for both.
  final bool? show;

  /// Only the trips whose place or company contains it.
  final String query;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final overline = theme.style.overline;

    Widget tile(Trip trip, {required bool past}) => UnaListTile(
      leading: UnaIconTile(
        icon: PhosphorIcon(
          past
              ? PhosphorIconsRegular.checkCircle
              : PhosphorIconsRegular.mountains,
        ),
      ),
      title: Text(trip.place),
      subtitle: Text('${trip.when} · ${trip.who}'),
      trailing: Text(
        '${trip.nights} nights',
        style: theme.textTheme.caption,
      ),
      onTap: () => onTap(trip),
    );

    final q = query.trim().toLowerCase();
    bool matches(Trip trip) =>
        trip.place.toLowerCase().contains(q) ||
        trip.who.toLowerCase().contains(q);
    final upcoming = [...upcomingTrips.where(matches)];
    final past = [...pastTrips.where(matches)];
    final showUpcoming = show != true && upcoming.isNotEmpty;
    final showPast = show != false && past.isNotEmpty;

    if (!showUpcoming && !showPast) {
      return SliverToBoxAdapter(
        child: Text('No trips match “$query”.', style: theme.textTheme.muted),
      );
    }
    return SliverMainAxisGroup(
      slivers: [
        if (showUpcoming)
          UnaSliverListSection(
            margin: EdgeInsets.zero,
            header: Text(overline.applyCase('Coming up')),
            children: [for (final trip in upcoming) tile(trip, past: false)],
          ),
        if (showUpcoming && showPast) const SliverToBoxAdapter(child: Gap.xl()),
        if (showPast)
          UnaSliverListSection(
            margin: EdgeInsets.zero,
            header: Text(overline.applyCase('Behind you')),
            footer: const Text(
              'Trips stay here for as long as you keep them.',
            ),
            children: [for (final trip in past) tile(trip, past: true)],
          ),
      ],
    );
  }
}

/// Places as a grid of cards, each with a photograph.
class PlaceGrid extends StatelessWidget {
  const PlaceGrid({required this.places, required this.onTap, super.key});

  final List<Place> places;
  final ValueChanged<Place> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final gap = theme.layoutTheme.gap(GapSize.lg);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return SliverGrid.builder(
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        mainAxisSpacing: gap,
        crossAxisSpacing: gap,
        // The photo takes what the two lines of text leave.
        mainAxisExtent: 196 + 40 * math.max(1, scale),
      ),
      itemCount: places.length,
      itemBuilder: (context, index) {
        final place = places[index];
        return _PlaceCard(place: place, onTap: () => onTap(place));
      },
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.place, required this.onTap});

  final Place place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final gap = theme.layoutTheme.gap;
    final radius = theme.radii.lg;
    return UnaCard(
      onTap: onTap,
      semanticLabel: '${place.name}, ${place.region}',
      style: UnaCardTheme(padding: EdgeInsets.all(gap(GapSize.sm))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: radius,
              child: Image.asset(place.photo, fit: BoxFit.cover),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              gap(GapSize.xs),
              gap(GapSize.sm),
              gap(GapSize.xs),
              gap(GapSize.xs),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  place.name,
                  style: theme.textTheme.small.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  place.region,
                  style: theme.textTheme.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The page as a long article, kept to a readable measure.
class ArticleBody extends StatelessWidget {
  const ArticleBody({super.key});

  /// The widest a line of the article grows.
  static const measure = 680.0;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final text = theme.textTheme;
    final gap = theme.layoutTheme.gap;

    Widget paragraph(String body) => Padding(
      padding: EdgeInsets.only(bottom: gap(GapSize.lg)),
      child: Text(body, style: text.p),
    );

    final paragraphs = Article.paragraphs;
    return SliverToBoxAdapter(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: measure),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(Article.title, style: text.h2),
              const Gap.sm(),
              Text(Article.byline, style: text.muted),
              const Gap.xl(),
              Padding(
                padding: EdgeInsets.only(bottom: gap(GapSize.lg)),
                child: Text(Article.lead, style: text.lead),
              ),
              for (final body in paragraphs.take(3)) paragraph(body),
              Padding(
                padding: EdgeInsets.only(bottom: gap(GapSize.lg)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gap(GapSize.sm),
                  children: [
                    ClipRRect(
                      borderRadius: theme.radii.xl,
                      child: AspectRatio(
                        aspectRatio: 4 / 3,
                        child: Image.asset(
                          Photos.meadow,
                          fit: BoxFit.cover,
                          semanticLabel: 'Wildflowers above a mountain lake',
                        ),
                      ),
                    ),
                    Text(
                      'Wildflowers above the lake, the first evening.',
                      style: text.caption,
                    ),
                  ],
                ),
              ),
              for (final body in paragraphs.skip(3).take(3)) paragraph(body),
              Padding(
                padding: EdgeInsets.only(bottom: gap(GapSize.lg)),
                child: Text(Article.quote, style: text.blockquote),
              ),
              for (final body in paragraphs.skip(6)) paragraph(body),
            ],
          ),
        ),
      ),
    );
  }
}
