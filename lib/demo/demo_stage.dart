import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Where the demo app is shown: the router's navigator for the app's own
/// pages ([child], the `ShellRoute`'s), under a theme pinned to the stage's
/// form factor and a toaster of its own. Everything the demo opens — a
/// drawer, a menu, a pushed page, a toast — stays inside the frame it is
/// shown in rather than covering the controls.
///
/// [formFactor] pins the form factor the screen is laid out for (a phone
/// frame on a wide window); null keeps the app's, which `UnaApp` picks
/// from the window.
class DemoStage extends StatelessWidget {
  const DemoStage({required this.child, this.formFactor, super.key});

  final Widget child;
  final FormFactor? formFactor;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    // `withFormFactor` caches its result per theme, so this is the same
    // object on every build.
    final data = formFactor == null ? theme : theme.withFormFactor(formFactor!);
    return UnaThemeScope(
      data: data,
      child: UnaToaster(child: child),
    );
  }
}
