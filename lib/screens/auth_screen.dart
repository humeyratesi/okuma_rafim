import 'package:flutter/material.dart';

import 'login_screen.dart';
import 'register_screen.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F3EA),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 170,
                  height: 170,
                  decoration: const BoxDecoration(
                    color: Color(0xFFD9E2D3),
                    shape: BoxShape.circle,
                  ),
                  child: CustomPaint(
                    painter: BookEmblemPainter(),
                    size: const Size(170, 170),
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Okuma Rafım',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF8B7968),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Sayfaların arasında kendini bul...',
                  style: TextStyle(
                    fontSize: 17,
                    fontStyle: FontStyle.italic,
                    color: Color(0xFF8B7968),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 45),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    foregroundColor: const Color(0xFF8B7968),
                    backgroundColor: const Color(0xFFE9CBAE),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Giriş Yap'),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RegisterScreen(),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    foregroundColor: const Color(0xFF8B7968),
                    side: const BorderSide(color: Color(0xFFE9CBAE), width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Kayıt Ol'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BookEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const coffee = Color(0xFF8B7968);
    const pink = Color(0xFFEFD5D0);
    const peach = Color(0xFFE9CBAE);

    final outline = Paint()
      ..color = coffee
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final leftPage = Path()
      ..moveTo(85, 67)
      ..cubicTo(68, 53, 43, 58, 29, 66)
      ..lineTo(29, 117)
      ..cubicTo(48, 108, 68, 112, 85, 124)
      ..close();

    final rightPage = Path()
      ..moveTo(85, 67)
      ..cubicTo(102, 53, 127, 58, 141, 66)
      ..lineTo(141, 117)
      ..cubicTo(122, 108, 102, 112, 85, 124)
      ..close();

    canvas.drawPath(leftPage, Paint()..color = pink);
    canvas.drawPath(leftPage, outline);

    canvas.drawPath(rightPage, Paint()..color = peach);
    canvas.drawPath(rightPage, outline);

    canvas.drawLine(const Offset(85, 67), const Offset(85, 124), outline);

    final pageLines = Paint()
      ..color = coffee
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(const Offset(42, 79), const Offset(70, 79), pageLines);
    canvas.drawLine(const Offset(42, 91), const Offset(70, 91), pageLines);
    canvas.drawLine(const Offset(100, 79), const Offset(128, 79), pageLines);
    canvas.drawLine(const Offset(100, 91), const Offset(128, 91), pageLines);

    final heart = Path()
      ..moveTo(85, 48)
      ..cubicTo(68, 34, 61, 48, 70, 57)
      ..cubicTo(75, 62, 85, 68, 85, 68)
      ..cubicTo(85, 68, 95, 62, 100, 57)
      ..cubicTo(109, 48, 102, 34, 85, 48)
      ..close();

    canvas.drawPath(heart, Paint()..color = pink);
    canvas.drawPath(heart, outline);

    _drawStar(canvas, const Offset(35, 42), 9, peach);
    _drawStar(canvas, const Offset(133, 39), 8, pink);
    _drawStar(canvas, const Offset(124, 137), 5, peach);
    _drawStar(canvas, const Offset(43, 139), 5, pink);
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Color color) {
    final path = Path();

    for (int i = 0; i < 8; i++) {
      final angle = i * 3.1415926535 / 4 - 3.1415926535 / 2;
      final r = i.isEven ? radius : radius * 0.35;

      final point = Offset(
        center.dx + r * _cos(angle),
        center.dy + r * _sin(angle),
      );

      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }

    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  double _cos(double angle) {
    return _trig(angle, true);
  }

  double _sin(double angle) {
    return _trig(angle, false);
  }

  double _trig(double angle, bool cosine) {
    return cosine ? _cosApprox(angle) : _sinApprox(angle);
  }

  double _cosApprox(double x) => _sinApprox(x + 1.57079632679);

  double _sinApprox(double x) {
    while (x > 3.1415926535) {
      x -= 6.283185307;
    }
    while (x < -3.1415926535) {
      x += 6.283185307;
    }
    return x * (1 - x * x / 6 + x * x * x * x / 120);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
