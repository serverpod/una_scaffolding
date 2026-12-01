import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/demo/app_shell.dart';
import 'package:una_scaffolding/demo/data.dart';
import 'package:una_scaffolding/demo/demo_page.dart';
import 'package:una_scaffolding/paths.dart';

/// `/profile`: who you are, what you have done, and the way to the
/// settings. A search field under the bar searches what you have done.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _activity = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final searching =
        DemoPage.searchShownOf(context) && _query.trim().isNotEmpty;
    final activity = searching || DemoPage.choicesShownOf(context) && _activity;
    return DemoPage(
      root: true,
      title: 'Profile',
      subtitle: Profile.handle,
      photo: Photos.summit,
      photoLabel: 'A stage under the mountains at dusk',
      choices: DemoChoices<bool>(
        value: _activity,
        onChanged: (value) => setState(() => _activity = value),
        options: const [(false, 'Overview'), (true, 'Activity')],
      ),
      search: DemoSearch(
        placeholder: 'Search activity',
        onChanged: (query) => setState(() => _query = query),
      ),
      sliver: activity
          ? _Activity(query: searching ? _query : '')
          : const _Overview(),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview();

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final text = theme.textTheme;
    final gap = theme.layoutTheme.gap;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Row(
            spacing: gap(GapSize.md),
            children: [
              const UnaAvatar(
                null,
                size: Size.square(56),
                fallback: Text(Profile.initials),
                semanticLabel: Profile.name,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Profile.name,
                      style: text.h4,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      Profile.handle,
                      style: text.muted,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: gap(GapSize.lg))),
        SliverToBoxAdapter(
          child: Row(
            spacing: gap(GapSize.sm),
            children: [
              for (final (value, label) in Profile.stats)
                Expanded(
                  child: UnaCard(
                    style: UnaCardTheme(
                      padding: EdgeInsets.all(gap(GapSize.md)),
                    ),
                    child: Column(
                      children: [
                        Text(value, style: text.h4),
                        Text(label, style: text.caption),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: gap(GapSize.xl))),
        UnaSliverListSection(
          margin: EdgeInsets.zero,
          children: [
            UnaListTile(
              leading: const PhosphorIcon(PhosphorIconsRegular.gear),
              title: const Text('Settings'),
              showChevron: true,
              onTap: () => context.go(Paths.settings),
            ),
            UnaListTile(
              leading: const PhosphorIcon(PhosphorIconsRegular.compass),
              title: const Text('Saved places'),
              subtitle: const Text('On the Explore tab'),
              showChevron: true,
              onTap: () => context.go(Paths.explore),
            ),
            UnaListTile(
              leading: const PhosphorIcon(PhosphorIconsRegular.question),
              title: const Text('Help and feedback'),
              onTap: () => showToast(context, 'Help and feedback'),
            ),
          ],
        ),
      ],
    );
  }
}

/// What you have done, the entries that contain [query].
class _Activity extends StatelessWidget {
  const _Activity({this.query = ''});

  final String query;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final q = query.trim().toLowerCase();
    final shown = [
      for (final entry in Profile.activity)
        if (entry.$2.toLowerCase().contains(q)) entry,
    ];
    if (shown.isEmpty) {
      return SliverToBoxAdapter(
        child: Text('Nothing matches “$query”.', style: theme.textTheme.muted),
      );
    }
    return UnaSliverListSection(
      margin: EdgeInsets.zero,
      children: [
        for (final (kind, what, ago) in shown)
          UnaListTile(
            leading: UnaIconTile(
              icon: PhosphorIcon(switch (kind) {
                ActivityKind.note => PhosphorIconsRegular.notePencil,
                ActivityKind.bookmark => PhosphorIconsRegular.bookmarkSimple,
                ActivityKind.users => PhosphorIconsRegular.users,
                ActivityKind.check => PhosphorIconsRegular.checkCircle,
              }),
            ),
            title: Text(what),
            trailing: Text(ago, style: theme.textTheme.caption),
          ),
      ],
    );
  }
}

/// `/profile/settings`: switches, pushed over the profile.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _on = <String>{'Trip reminders', 'Offline maps'};

  static const _settings = [
    ('Trip reminders', 'A note the evening before you leave.'),
    ('Weather alerts', 'When the forecast turns on a route.'),
    ('Offline maps', 'Kept for every trip coming up.'),
    ('Share my location', 'With the people on a trip, while it lasts.'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return DemoPage(
      title: 'Settings',
      subtitle: Profile.name,
      actions: const [],
      sliver: UnaSliverListSection(
        margin: EdgeInsets.zero,
        header: Text(theme.style.overline.applyCase('Notifications')),
        children: [
          for (final (title, subtitle) in _settings)
            UnaSwitchListTile(
              title: Text(title),
              subtitle: Text(subtitle),
              value: _on.contains(title),
              onChanged: (on) => setState(
                () => on ? _on.add(title) : _on.remove(title),
              ),
            ),
        ],
      ),
    );
  }
}
