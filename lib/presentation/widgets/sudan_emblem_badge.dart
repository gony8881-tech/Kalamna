import 'package:material_ui/material_ui.dart';

import '../themes/kalamna_theme.dart';

/// مكان مخصص لشعار كلامنا المستوحى من ألوان علم السودان (أحمر، أبيض، أسود، ومثلث أخضر)
class SudanEmblemBadge extends StatelessWidget {
  final double size;
  final String semanticsLabel;

  const SudanEmblemBadge({
    super.key,
    this.size = 38,
    this.semanticsLabel = 'شعار كلامنا المستوحى من علم السودان',
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: size,
          height: size * 0.72,
          child: CustomPaint(
            painter: _SudanFlagPainter(),
          ),
        ),
      ),
    );
  }
}

class _SudanFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stripeHeight = size.height / 3;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, stripeHeight),
      Paint()..color = KalamnaTheme.sudanRed,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, stripeHeight, size.width, stripeHeight),
      Paint()..color = KalamnaTheme.sudanWhite,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, stripeHeight * 2, size.width, stripeHeight),
      Paint()..color = KalamnaTheme.sudanBlack,
    );

    final triangle = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.42, size.height / 2)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(triangle, Paint()..color = KalamnaTheme.sudanGreen);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
