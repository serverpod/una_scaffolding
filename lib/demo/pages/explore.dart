import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/demo/app_shell.dart';
import 'package:una_scaffolding/demo/content.dart';
import 'package:una_scaffolding/demo/data.dart';
import 'package:una_scaffolding/demo/demo_page.dart';
import 'package:una_scaffolding/paths.dart';

/// Which places the picker under the Explore bar shows.
enum _Filter { all, nature, events }

/// `/explore`: a grid of places, filtered by the picker or the search field
/// under the bar. A card opens its place.
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  _Filter _filter = _Filter.all;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filter = DemoPage.choicesShownOf(context) ? _filter : _Filter.all;
    final query = DemoPage.searchShownOf(context)
        ? _query.trim().toLowerCase()
        : '';
    final shown = [
      for (final place in places)
        if (switch (filter) {
              _Filter.all => true,
              _Filter.nature => !isEvent(place),
              _Filter.events => isEvent(place),
            } &&
            ('${place.name} ${place.region}'.toLowerCase().contains(query)))
          place,
    ];
    return DemoPage(
      root: true,
      title: 'Explore',
      subtitle: 'Places people saved this month',
      photo: Photos.meadow,
      photoLabel: 'Wildflowers above a mountain lake',
      choices: DemoChoices<_Filter>(
        value: _filter,
        onChanged: (value) => setState(() => _filter = value),
        options: const [
          (_Filter.all, 'All'),
          (_Filter.nature, 'Outdoors'),
          (_Filter.events, 'Evenings'),
        ],
      ),
      search: DemoSearch(
        placeholder: 'Search places',
        onChanged: (query) => setState(() => _query = query),
      ),
      sliver: shown.isEmpty
          ? SliverToBoxAdapter(
              child: Text(
                'No places match “$_query”.',
                style: UnaTheme.of(context).textTheme.muted,
              ),
            )
          : PlaceGrid(
              places: shown,
              onTap: (place) => context.go(Paths.place(place)),
            ),
    );
  }
}

/// `/explore/:id`: one place, pushed over the grid.
class PlacePage extends StatelessWidget {
  const PlacePage({required this.place, super.key});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final text = theme.textTheme;
    final gap = theme.layoutTheme.gap;
    return DemoPage(
      title: place.name,
      subtitle: place.region,
      photo: place.photo,
      photoLabel: place.name,
      actions: [
        UnaIconButton(
          icon: const PhosphorIcon(PhosphorIconsRegular.heart),
          semanticLabel: 'Save',
          onPressed: () => showToast(context, 'Saved ${place.name}'),
        ),
      ],
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap(GapSize.lg),
          children: [
            Text(Article.lead, style: text.lead),
            for (final body in Article.paragraphs.take(2))
              Text(body, style: text.p),
            UnaButton(
              onPressed: () => showToast(context, 'Planning ${place.name}'),
              child: const Text('Plan a trip here'),
            ),
          ],
        ),
      ),
    );
  }
}
