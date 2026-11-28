import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/config.dart';
import 'package:una_scaffolding/controls.dart';
import 'package:una_scaffolding/demo/demo_stage.dart';
import 'package:una_scaffolding/main.dart';
import 'package:una_scaffolding/widgets/logo.dart';
import 'package:una_scaffolding/widgets/phone_frame.dart';

/// The app: on a wide window the controls docked at the side and the demo
/// screen beside them, in a phone frame or across the area; on a narrow one
/// the demo screen full screen, with a small button that brings the
/// controls up in a sheet.
class Shell extends StatelessWidget {
  const Shell({super.key});

  /// The narrowest window that docks the controls beside the screen.
  static const dockFrom = 860.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= dockFrom
          ? const _Docked()
          : const _FullScreen(),
    );
  }
}

/// The controls docked beside the demo.
class _Docked extends StatelessWidget {
  const _Docked();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                child: framed ? const _Framed() : const _FullArea(),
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
  const _Framed();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: _ThemedPhone(),
      ),
    );
  }
}

/// The frame takes the demo's theme too, so its status bar reads on the
/// screen's colours.
class _ThemedPhone extends StatelessWidget {
  const _ThemedPhone();

  @override
  Widget build(BuildContext context) {
    final phone = Theme.of(context).withFormFactor(FormFactor.mobile);
    return ThemeScope(
      data: phone,
      child: const PhoneFrame(child: DemoStage(formFactor: FormFactor.mobile)),
    );
  }
}

/// The demo across the whole area, at the form factor its width calls for.
class _FullArea extends StatelessWidget {
  const _FullArea();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
              child: DemoStage(formFactor: formFactor),
            ),
          ),
        );
      },
    );
  }
}

/// The demo full screen, with the button that opens the controls.
class _FullScreen extends StatelessWidget {
  const _FullScreen();

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Stack(
      children: [
        const Positioned.fill(child: DemoStage()),
        // At the start edge, half way down: clear of the bars at the top
        // and bottom, the floating button in the bottom corner and the
        // bar's own buttons.
        PositionedDirectional(
          start: 8 + media.padding.left,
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
    final theme = Theme.of(context);
    return Glass(
      level: GlassLevel.strong,
      borderRadius: theme.radii.full,
      shadows: theme.style.floatingShadow,
      padding: const EdgeInsets.all(2),
      child: Button.ghost(
        size: ButtonSize.sm,
        leading: const PhosphorIcon(PhosphorIconsRegular.slidersHorizontal),
        onPressed: () => showOptions(context),
        child: const Text('Options'),
      ),
    );
  }

  /// Brings the controls up over the demo, which stays in view above them
  /// and changes as they do.
  static Future<void> showOptions(BuildContext context) => showSheet<void>(
    context: context,
    // A light scrim and no blur: the screen above is what the controls
    // change.
    barrierColor: const Color(0x14000000),
    barrierBlurSigma: 0,
    builder: (context) => Sheet(
      title: const Text('Options'),
      description: const Text('Every change shows on the screen above.'),
      detents: const [SheetDetent.fraction(.55), SheetDetent.large],
      showCloseButton: true,
      child: Padding(
        padding: EdgeInsets.only(
          top: Theme.of(context).layoutTheme.gap(GapSize.md),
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
    return ThemeScope(
      data: chromeTheme,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.noScaling,
        ),
        child: Builder(
          builder: (context) {
            final theme = Theme.of(context);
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
                            IconButton.ghost(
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
                        child: Text(
                          'Every way una can frame a screen. Change '
                          'anything; the screen follows.',
                          style: theme.textTheme.muted,
                        ),
                      ),
                      const Divider(margin: EdgeInsets.zero),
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
