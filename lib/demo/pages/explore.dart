import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/demo/app_shell.dart';
import 'package:una_scaffolding/demo/content.dart';
import 'package:una_scaffolding/demo/data.dart';
import 'package:una_scaffolding/demo/page_frame.dart';
import 'package:una_scaffolding/paths.dart';

/// Which places the Explore tabs show.
enum _Filter { all, nature, events }

/// `/explore`: a grid of places, filtered by the tabs under the bar. A card
/// opens its place.
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final filter = DemoPage.tabsShownOf(context) ? _filter : _Filter.all;
    final shown = [
      for (final place in places)
        if (switch (filter) {
          _Filter.all => true,
          _Filter.nature => !isEvent(place),
          _Filter.events => isEvent(place),
        })
          place,
    ];
    return DemoPage(
      root: true,
      title: 'Explore',
      subtitle: 'Places people saved this month',
      photo: Photos.meadow,
      photoLabel: 'Wildflowers above a mountain lake',
      tabs: TabBar<_Filter>(
        value: _filter,
        onChanged: (value) => setState(() => _filter = value),
        showBorder: false,
        tabs: const [
          Tab(value: _Filter.all, child: Text('All')),
          Tab(value: _Filter.nature, child: Text('Outdoors')),
          Tab(value: _Filter.events, child: Text('Evenings')),
        ],
      ),
      sliver: PlaceGrid(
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
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final gap = theme.layoutTheme.gap;
    return DemoPage(
      title: place.name,
      subtitle: place.region,
      photo: place.photo,
      photoLabel: place.name,
      actions: [
        IconButton(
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
            Button(
              onPressed: () => showToast(context, 'Planning ${place.name}'),
              child: const Text('Plan a trip here'),
            ),
          ],
        ),
      ),
    );
  }
}
