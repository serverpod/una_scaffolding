import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_scaffolding/demo/demo_screen.dart';

/// The demo screen in a world of its own: its own navigator, so a drawer or
/// a menu opens inside the frame rather than over the whole window, and its
/// own toaster, so a toast rises from the frame's bottom edge.
///
/// [formFactor] pins the form factor the screen is laid out for (a phone
/// frame on a wide window); null keeps the app's, which `UnaApp` picks
/// from the window.
class DemoStage extends StatelessWidget {
  const DemoStage({this.formFactor, super.key});

  final FormFactor? formFactor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // `withFormFactor` caches its result per theme, so this is the same
    // object on every build.
    final data = formFactor == null ? theme : theme.withFormFactor(formFactor!);
    return ThemeScope(
      data: data,
      child: Toaster(
        // A navigator inside the app's: the app's hero controller is not
        // for sharing.
        child: HeroControllerScope.none(
          child: Navigator(
            onGenerateInitialRoutes: (navigator, initialRoute) => [
              UnaPageRoute<void>(builder: (context) => const DemoScreen()),
            ],
          ),
        ),
      ),
    );
  }
}
