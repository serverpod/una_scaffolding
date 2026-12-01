import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// The Una Scaffolding mark — the outline of a screen with a bar across its
/// top and bottom, on a tile in the brand's cyan to blue gradient — and the
/// name beside it.
///
/// The same painter draws the web app's icons (see
/// `test/app_icons_test.dart`).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  // A brand asset: off the theme's scales on purpose.
  static const _tile = 30.0;
  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final style = theme.textTheme.large.copyWith(
      fontSize: 16,
      height: 1.1,
      fontWeight: FontWeight.w600,
      letterSpacing: -.01 * 16,
      color: theme.colorScheme.foreground,
    );
    return Semantics(
      label: 'Una Scaffolding',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox.square(
              dimension: _tile,
              child: CustomPaint(painter: ScaffoldingMarkPainter()),
            ),
            const SizedBox(width: _gap),
            Flexible(
              child: Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'una '),
                    TextSpan(
                      text: 'scaffolding',
                      style: style.copyWith(
                        color: theme.colorScheme.mutedForeground,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints the mark into its whole box. [radius] is the tile's corner as a
/// share of its side: 0 for a square that a platform masks itself.
class ScaffoldingMarkPainter extends CustomPainter {
  const ScaffoldingMarkPainter({this.radius = .3, this.inset = 0});

  final double radius;

  /// How far in from the edges the screen sits, as a share of the side, on
  /// top of its own margin: maskable icons keep their art in the middle.
  final double inset;

  static const cyan = Color(0xFF22D3EE);
  static const sky = Color(0xFF0284C7);
  static const blue = Color(0xFF1E40AF);

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final box = Offset.zero & Size.square(side);
    final tile = RSuperellipse.fromRectAndRadius(
      box,
      Radius.circular(side * radius),
    );
    canvas.drawRSuperellipse(
      tile,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cyan, sky, blue],
          stops: [0, .5, 1],
        ).createShader(box),
    );
    // A soft sheen across the top, as glass catches it.
    canvas
      ..save()
      ..clipRSuperellipse(tile)
      ..drawRect(
        Rect.fromLTWH(0, 0, side, side * .5),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFFFFFFF).withValues(alpha: .18),
              const Color(0xFFFFFFFF).withValues(alpha: 0),
            ],
          ).createShader(Rect.fromLTWH(0, 0, side, side * .5)),
      )
      ..restore();

    // The screen on a 24-unit grid, scaled into the tile.
    final art = side * (1 - inset * 2);
    final unit = art / 24;
    canvas
      ..save()
      ..translate(side * inset, side * inset)
      ..scale(unit);

    const white = Color(0xFFFFFFFF);
    final fill = Paint()..color = white;
    // The screen's outline.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(6.4, 2.8, 17.6, 21.2),
        const Radius.circular(3.2),
      ),
      Paint()
        ..color = white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    // The bar across the top, and a floating one along the bottom.
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTRB(8.6, 5, 15.4, 7.4),
          const Radius.circular(1.2),
        ),
        fill,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTRB(9.2, 16.4, 14.8, 18.8),
          const Radius.circular(1.2),
        ),
        fill,
      );
    // The page between them: two lines of content.
    final line = Paint()
      ..color = white.withValues(alpha: .55)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(const Offset(9.2, 10.4), const Offset(14.8, 10.4), line)
      ..drawLine(const Offset(9.2, 13), const Offset(13, 13), line);
    canvas.restore();
  }

  @override
  bool shouldRepaint(ScaffoldingMarkPainter oldDelegate) =>
      radius != oldDelegate.radius || inset != oldDelegate.inset;
}
