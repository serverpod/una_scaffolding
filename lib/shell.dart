import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';
import 'package:una_scaffolding/controls.dart';
import 'package:una_scaffolding/demo/demo_stage.dart';
import 'package:una_scaffolding/main.dart';
import 'package:una_scaffolding/widgets/logo.dart';
import 'package:una_scaffolding/widgets/phone_frame.dart';

/// The chrome around the demo, the `ShellRoute`'s builder: on a wide window
/// the controls docked at the side and the demo app beside them, in a phone
/// frame or across the area; on a narrow one the demo full screen, with a
/// small button that brings the controls up in a sheet.
///
/// [child] is the router's navigator for the demo's pages. It is shown in
/// one place at a time, so when the layout changes it moves with its pages.
class Shell extends StatelessWidget {
  const Shell({required this.child, super.key});

  final Widget child;

  /// The narrowest window that docks the controls beside the screen.
  static const dockFrom = 860.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= dockFrom
          ? _Docked(child: child)
          : _FullScreen(child: child),
    );
  }
}

/// The controls docked beside the demo.
class _Docked extends StatelessWidget {
  const _Docked({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final config = DemoScope.of(context);
    final margin = chromeTheme.layoutTheme.gap(GapSize.md);
    final framed = config.viewport == ViewMode.phone;

    return ColoredBox(
      color: theme.colorScheme.muted,
      child: Padding(
        padding: EdgeInsets.all(margin),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(width: ControlsPanel.width, child: ControlsPanel()),
            SizedBox(width: margin),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                removeBottom: true,
                removeLeft: true,
                removeRight: true,
                child: framed ? _Framed(child: child) : _FullArea(child: child),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The demo in a phone frame, centred in the area.
class _Framed extends StatelessWidget {
  const _Framed({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: chromeTheme.layoutTheme.gap(GapSize.sm),
        ),
        child: _ThemedPhone(child: child),
      ),
    );
  }
}

/// The frame takes the demo's theme too, so its status bar reads on the
/// screen's colours.
class _ThemedPhone extends StatelessWidget {
  const _ThemedPhone({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final phone = UnaTheme.of(context).withFormFactor(FormFactor.mobile);
    return UnaThemeScope(
      data: phone,
      child: PhoneFrame(
        child: DemoStage(formFactor: FormFactor.mobile, child: child),
      ),
    );
  }
}

/// The demo across the whole area, at the form factor its width calls for.
class _FullArea extends StatelessWidget {
  const _FullArea({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final radius = chromeTheme.radii.xl;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final formFactor = size.width < theme.breakpoints.md.value
            ? FormFactor.mobile
            : FormFactor.desktop;
        return DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: theme.colorScheme.border),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(size: size),
              child: DemoStage(formFactor: formFactor, child: child),
            ),
          ),
        );
      },
    );
  }
}

/// The demo full screen, with the button that opens the controls.
class _FullScreen extends StatelessWidget {
  const _FullScreen({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final gap = UnaTheme.of(context).layoutTheme.gap(GapSize.sm);
    return Stack(
      children: [
        Positioned.fill(child: DemoStage(child: child)),
        // At the start edge, half way down: clear of the bars at the top
        // and bottom, the floating button in the bottom corner and the
        // bar's own buttons.
        PositionedDirectional(
          start: gap + media.padding.left,
          top: 0,
          bottom: 0,
          child: const Center(child: OptionsButton()),
        ),
      ],
    );
  }
}

/// The small floating button that brings the controls up in a sheet.
class OptionsButton extends StatelessWidget {
  const OptionsButton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return UnaGlass(
      level: UnaGlassLevel.strong,
      borderRadius: theme.radii.full,
      shadows: theme.style.floatingShadow,
      padding: const EdgeInsets.all(2),
      child: UnaButton.ghost(
        size: UnaButtonSize.sm,
        leading: const PhosphorIcon(PhosphorIconsRegular.slidersHorizontal),
        onPressed: () => showOptions(context),
        child: const Text('Options'),
      ),
    );
  }

  /// Brings the controls up over the demo, which stays in view above them
  /// and changes as they do.
  static Future<void> showOptions(BuildContext context) => showUnaSheet<void>(
    context: context,
    // A light scrim and no blur: the screen above is what the controls
    // change.
    barrierColor: const Color(0x14000000),
    barrierBlurSigma: 0,
    builder: (context) => UnaSheet(
      title: const Text('Options'),
      description: const Text('Every change shows on the screen above.'),
      detents: const [UnaSheetDetent.fraction(.55), UnaSheetDetent.large],
      child: Padding(
        padding: EdgeInsets.only(
          top: UnaTheme.of(context).layoutTheme.gap(GapSize.md),
        ),
        child: const Controls(),
      ),
    ),
  );
}

/// The docked panel: fixed dark chrome, whatever the demo is set to.
class ControlsPanel extends StatelessWidget {
  const ControlsPanel({super.key});

  static const width = 320.0;

  @override
  Widget build(BuildContext context) {
    return UnaThemeScope(
      data: chromeTheme,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.noScaling,
        ),
        child: Builder(
          builder: (context) {
            final theme = UnaTheme.of(context);
            final gap = theme.layoutTheme.gap;
            final radius = theme.radii.xl;
            return DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: theme.colorScheme.border),
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: ColoredBox(
                  color: theme.colorScheme.background,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          gap(GapSize.lg),
                          gap(GapSize.lg),
                          gap(GapSize.sm),
                          gap(GapSize.xs),
                        ),
                        child: Row(
                          children: [
                            const Expanded(child: AppLogo()),
                            UnaIconButton.ghost(
                              icon: const PhosphorIcon(
                                PhosphorIconsRegular.arrowCounterClockwise,
                              ),
                              tooltip: 'Start over',
                              semanticLabel: 'Start over',
                              onPressed: () {
                                final notifier = DemoScope.read(context);
                                notifier.value = notifier.value.reset();
                              },
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          gap(GapSize.lg),
                          0,
                          gap(GapSize.lg),
                          gap(GapSize.md),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: gap(GapSize.sm),
                          children: [
                            Text(
                              'Every way Una kit can frame a screen, with pages '
                              'to push and links to them. Change anything; '
                              'the screen follows.',
                              style: theme.textTheme.muted,
                            ),
                            const _Location(),
                          ],
                        ),
                      ),
                      const UnaDivider(margin: EdgeInsets.zero),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(
                            gap(GapSize.lg),
                            gap(GapSize.lg),
                            gap(GapSize.lg),
                            0,
                          ),
                          child: const Controls(showViewport: true),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Where the demo is: the path the router shows in the address bar, which a
/// phone frame has none of.
class _Location extends StatelessWidget {
  const _Location();

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final delegate = GoRouter.of(context).routerDelegate;
    return ListenableBuilder(
      listenable: delegate,
      builder: (context, _) {
        final path = delegate.currentConfiguration.uri.path;
        return Semantics(
          label: 'Location',
          value: path,
          child: ExcludeSemantics(
            child: Row(
              spacing: theme.layoutTheme.gap(GapSize.xs),
              children: [
                IconTheme.merge(
                  data: IconThemeData(
                    size: 14,
                    color: theme.colorScheme.mutedForeground,
                  ),
                  child: const PhosphorIcon(PhosphorIconsRegular.link),
                ),
                Expanded(
                  child: Text(
                    path,
                    style: theme.textTheme.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
