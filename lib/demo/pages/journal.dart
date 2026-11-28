import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/demo/app_shell.dart';
import 'package:una_scaffolding/demo/content.dart';
import 'package:una_scaffolding/demo/data.dart';
import 'package:una_scaffolding/demo/page_frame.dart';
import 'package:una_scaffolding/paths.dart';

/// `/journal`: a long article, and with the tabs under the bar its
/// photographs. A photograph opens on its own page.
class JournalPage extends StatefulWidget {
  const JournalPage({super.key});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  bool _photos = false;

  @override
  Widget build(BuildContext context) {
    final photos = DemoPage.tabsShownOf(context) && _photos;
    return DemoPage(
      root: true,
      title: 'Journal',
      subtitle: 'Notes from the high road',
      photo: Photos.summit,
      photoLabel: 'A stage under the mountains at dusk',
      tabs: TabBar<bool>(
        value: _photos,
        onChanged: (value) => setState(() => _photos = value),
        showBorder: false,
        tabs: const [
          Tab(value: false, child: Text('Story')),
          Tab(value: true, child: Text('Photos')),
        ],
      ),
      sliver: photos ? const _Photos() : const ArticleBody(),
    );
  }
}

/// The journal's photographs, one card each.
class _Photos extends StatelessWidget {
  const _Photos();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gap = theme.layoutTheme.gap;
    return SliverList.separated(
      itemCount: journalPhotos.length,
      separatorBuilder: (context, index) => SizedBox(height: gap(GapSize.lg)),
      itemBuilder: (context, index) {
        final (:photo, :caption) = journalPhotos[index];
        return Card(
          onTap: () => context.go(Paths.photo(index)),
          semanticLabel: caption,
          style: CardTheme(padding: EdgeInsets.all(gap(GapSize.sm))),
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
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final gap = theme.layoutTheme.gap;
    return DemoPage(
      title: 'Photo ${index + 1} of ${journalPhotos.length}',
      subtitle: caption,
      photo: photo,
      photoLabel: caption,
      actions: [
        IconButton(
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
