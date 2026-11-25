import 'package:flutter/material.dart';

const authNavy = Color(0xFF0B2545);
const authGreen = Color(0xFF0B7A55);
const authBackground = Color(0xFFF2F4F2);

class MtongaMartLogo extends StatelessWidget {
  const MtongaMartLogo({super.key, this.iconSize = 42, this.fontSize = 24});

  final double iconSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        width: iconSize,
        height: iconSize,
        child: CustomPaint(
          painter: _LogoMarkPainter(),
          child: Center(
            child: Text(
              'M',
              style: TextStyle(
                color: Colors.white,
                fontSize: iconSize * .62,
                height: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
      SizedBox(width: iconSize * .22),
      Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: 'Mtonga',
              style: const TextStyle(color: authNavy),
            ),
            TextSpan(
              text: 'Mart',
              style: const TextStyle(color: authGreen),
            ),
          ],
        ),
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          letterSpacing: -.5,
        ),
      ),
    ],
  );
}

class _LogoMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size.width * .28)),
      Paint()..color = authNavy,
    );
    canvas.drawCircle(
      Offset(size.width * .78, size.height * .22),
      size.width * .085,
      Paint()..color = const Color(0xFF28C99A),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
