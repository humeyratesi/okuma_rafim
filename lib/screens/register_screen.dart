import 'package:flutter/material.dart';

import 'home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _readingGoal;
  bool _acceptedTerms = false;
  bool _obscurePassword = true;

  // Renk paletimiz
  final Color vanilla = const Color(0xFFF8F3EA);
  final Color oatmeal = const Color(0xFFE9DCCB);
  final Color sage = const Color(0xFFD9E2D3);
  final Color powderPink = const Color(0xFFEFD5D0);
  final Color peach = const Color(0xFFE9CBAE);
  final Color coffee = const Color(0xFF8B7968);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _register() {
    // Önce form alanlarını kontrol ediyoruz.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Kullanım koşulları kabul edilmeden kayıt tamamlanamaz.
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Devam etmek için koşulları kabul etmelisin.'),
        ),
      );
      return;
    }

    // Form geçerli olduğunda ana sayfaya geçiyoruz.
    // Not: Bu aşamada bilgiler henüz kalıcı olarak kaydedilmiyor.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: coffee),
      filled: true,
      fillColor: vanilla,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: oatmeal),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: sage, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: vanilla,
      appBar: AppBar(
        backgroundColor: vanilla,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: coffee),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Karşılama ekranındaki kitap amblemi
                Center(
                  child: Container(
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
                ),

                const SizedBox(height: 18),

                // Başlık
                Text(
                  'Aramıza Hoş Geldin!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: coffee,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Kendi okuma yolculuğunu başlat...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: coffee,
                    fontStyle: FontStyle.italic,
                  ),
                ),

                const SizedBox(height: 28),

                // Form kartı
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: oatmeal.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Hesabını Oluştur',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: coffee,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Ad Soyad
                      TextFormField(
                        controller: _nameController,
                        decoration: _inputDecoration(
                          'Ad Soyad',
                          Icons.person_outline,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Ad soyad alanı boş bırakılamaz.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // E-posta
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _inputDecoration(
                          'E-posta',
                          Icons.email_outlined,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'E-posta adresini gir.';
                          }
                          if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                              .hasMatch(value.trim())) {
                            return 'Geçerli bir e-posta adresi gir.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Şifre
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration:
                            _inputDecoration(
                              'Şifre',
                              Icons.lock_outline,
                            ).copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: coffee,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Şifre alanı boş bırakılamaz.';
                          }
                          if (value.length < 8) {
                            return 'Şifre en az 8 karakter olmalı.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // Aylık okuma hedefi
                      Text(
                        'Aylık Okuma Hedefin',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: coffee,
                        ),
                      ),

                      const SizedBox(height: 10),

                      DropdownButtonFormField<String>(
                        initialValue: _readingGoal,
                        decoration: _inputDecoration(
                          'Kitap sayısı seç',
                          Icons.menu_book_outlined,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Ayda 1 kitap',
                            child: Text('Ayda 1 kitap'),
                          ),
                          DropdownMenuItem(
                            value: 'Ayda 2 kitap',
                            child: Text('Ayda 2 kitap'),
                          ),
                          DropdownMenuItem(
                            value: 'Ayda 4+ kitap',
                            child: Text('Ayda 4+ kitap'),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _readingGoal = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Bir okuma hedefi seçmelisin.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 14),

                      // Kullanım koşulları
                      CheckboxListTile(
                        value: _acceptedTerms,
                        onChanged: (value) {
                          setState(() {
                            _acceptedTerms = value ?? false;
                          });
                        },
                        activeColor: coffee,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          'Kullanım koşullarını kabul ediyorum.',
                          style: TextStyle(fontSize: 13, color: coffee),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Kayıt butonu
                      SizedBox(
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: peach,
                            foregroundColor: coffee,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Hesap Oluştur',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Karşılama ekranındaki orijinal kitap amblemi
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
