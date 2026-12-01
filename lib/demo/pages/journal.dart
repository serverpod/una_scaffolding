import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/demo/app_shell.dart';
import 'package:una_scaffolding/demo/content.dart';
import 'package:una_scaffolding/demo/data.dart';
import 'package:una_scaffolding/demo/demo_page.dart';
import 'package:una_scaffolding/paths.dart';

/// `/journal`: a long article; with a picker under the bar its
/// photographs too, and with a search field the photographs whose caption
/// matches. A photograph opens on its own page.
class JournalPage extends StatefulWidget {
  const JournalPage({super.key});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  bool _photos = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final searching =
        DemoPage.searchShownOf(context) && _query.trim().isNotEmpty;
    final photos = searching || DemoPage.choicesShownOf(context) && _photos;
    return DemoPage(
      root: true,
      title: 'Journal',
      subtitle: 'Notes from the high road',
      photo: Photos.summit,
      photoLabel: 'A stage under the mountains at dusk',
      choices: DemoChoices<bool>(
        value: _photos,
        onChanged: (value) => setState(() => _photos = value),
        options: const [(false, 'Story'), (true, 'Photos')],
      ),
      search: DemoSearch(
        placeholder: 'Search photos',
        onChanged: (query) => setState(() => _query = query),
      ),
      sliver: photos
          ? _Photos(query: searching ? _query : '')
          : const ArticleBody(),
    );
  }
}

/// The journal's photographs whose caption contains [query], one card
/// each.
class _Photos extends StatelessWidget {
  const _Photos({this.query = ''});

  final String query;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final gap = theme.layoutTheme.gap;
    final q = query.trim().toLowerCase();
    final shown = [
      for (final (index, entry) in journalPhotos.indexed)
        if (entry.caption.toLowerCase().contains(q)) index,
    ];
    if (shown.isEmpty) {
      return SliverToBoxAdapter(
        child: Text('No photos match “$query”.', style: theme.textTheme.muted),
      );
    }
    return SliverList.separated(
      itemCount: shown.length,
      separatorBuilder: (context, index) => SizedBox(height: gap(GapSize.lg)),
      itemBuilder: (context, i) {
        final index = shown[i];
        final (:photo, :caption) = journalPhotos[index];
        return UnaCard(
          onTap: () => context.go(Paths.photo(index)),
          semanticLabel: caption,
          style: UnaCardTheme(padding: EdgeInsets.all(gap(GapSize.sm))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: gap(GapSize.sm),
            children: [
              ClipRRect(
                borderRadius: theme.radii.lg,
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Image.asset(photo, fit: BoxFit.cover),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gap(GapSize.xs)),
                child: Text(caption, style: theme.textTheme.small),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// `/journal/photos/:n`: one photograph.
class PhotoPage extends StatelessWidget {
  const PhotoPage({required this.index, super.key});

  final int index;

  @override
  Widget build(BuildContext context) {
    final (:photo, :caption) = journalPhotos[index];
    final theme = UnaTheme.of(context);
    final text = theme.textTheme;
    final gap = theme.layoutTheme.gap;
    return DemoPage(
      title: 'Photo ${index + 1} of ${journalPhotos.length}',
      subtitle: caption,
      photo: photo,
      photoLabel: caption,
      actions: [
        UnaIconButton(
          icon: const PhosphorIcon(PhosphorIconsRegular.shareNetwork),
          semanticLabel: 'Share',
          onPressed: () => showToast(context, 'Shared the photo'),
        ),
      ],
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap(GapSize.md),
          children: [
            Text(caption, style: text.h4),
            Text(Article.byline, style: text.muted),
            Text(Article.paragraphs[index * 3], style: text.p),
          ],
        ),
      ),
    );
  }
}
