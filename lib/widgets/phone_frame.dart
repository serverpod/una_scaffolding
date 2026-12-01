import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// A phone drawn around [child]: a device of [screen]'s size, with a status
/// bar, a camera island and a home indicator over the screen, and the
/// safe area they take told to the screen through its `MediaQuery` — so a
/// bar at the top keeps clear of the status bar as it would on the device.
///
/// It shrinks to fit the space it is given, never grows.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({required this.child, super.key});

  final Widget child;

  /// The screen: an iPhone's, in logical pixels.
  static const screen = Size(393, 852);

  /// What the status bar and the home indicator take.
  static const safeArea = EdgeInsets.only(top: 59, bottom: 34);

  // The device's own drawing: off the theme's scales on purpose.
  static const _bezel = 12.0;
  static const _outerRadius = 58.0;
  static const _screenRadius = 47.0;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final media = MediaQuery.of(context);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: screen.width + 2 * _bezel,
        height: screen.height + 2 * _bezel,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF0B0C10),
            borderRadius: BorderRadius.circular(_outerRadius),
            // The frame's edge catching the light.
            border: Border.all(
              color: dark ? const Color(0xFF3A3D46) : const Color(0xFF2A2C33),
              width: 1.5,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(_bezel),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_screenRadius),
              child: MediaQuery(
                data: media.copyWith(
                  size: screen,
                  padding: safeArea,
                  viewPadding: safeArea,
                  viewInsets: EdgeInsets.zero,
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    child,
                    const IgnorePointer(child: _DeviceChrome()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The status bar, the camera island and the home indicator.
class _DeviceChrome extends StatelessWidget {
  const _DeviceChrome();

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final ink = theme.colorScheme.foreground;
    final time = theme.textTheme.small.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: ink,
      height: 1,
    );
    return ExcludeSemantics(
      child: Stack(
        children: [
          // The status bar, in line with the island.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: PhoneFrame.safeArea.top - 6,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 34),
              child: Row(
                children: [
                  Expanded(child: Text('9:41', style: time)),
                  const SizedBox(width: 126),
                  Expanded(
                    child: IconTheme.merge(
                      data: IconThemeData(color: ink, size: 17),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        spacing: 5,
                        children: [
                          Icon(PhosphorIconsFill.cellSignalFull),
                          Icon(PhosphorIconsBold.wifiHigh),
                          Icon(PhosphorIconsFill.batteryFull, size: 22),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // The camera island.
          Positioned(
            top: 11,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 124,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF000000),
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
          // The home indicator.
          Positioned(
            bottom: 8,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 134,
                height: 5,
                decoration: BoxDecoration(
                  color: ink,
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
