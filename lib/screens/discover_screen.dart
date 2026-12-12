import 'package:flutter/material.dart';

import '../models/kitap.dart';
import '../services/kitap_service.dart';
import 'kitap_detay_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  static const Color vanilya = Color(0xFFF8F3EA);
  static const Color adaCayi = Color(0xFFD9E2D3);
  static const Color seftali = Color(0xFFE9CBAE);
  static const Color kahve = Color(0xFF765F4D);
  static const Color kahveAcik = Color(0xFF8B7968);
  static const Color pembe = Color(0xFFF2D8CB);

  final KitapService _kitapService = KitapService();
  final TextEditingController _aramaController = TextEditingController();

  final List<String> turler = [
    'Tümü',
    'Roman',
    'Klasik',
    'Bilim Kurgu',
    'Polisiye',
    'Fantastik',
    'Kişisel Gelişim',
    'Tarih',
    'Şiir',
  ];

  String seciliTur = 'Tümü';
  String aramaMetni = '';
  List<Kitap> kitaplar = [];
  bool yukleniyor = true;
  String? hataMesaji;

  @override
  void initState() {
    super.initState();
    kitaplariYukle();
  }

  @override
  void dispose() {
    _aramaController.dispose();
    super.dispose();
  }

  Future<void> kitaplariYukle() async {
    setState(() {
      yukleniyor = true;
      hataMesaji = null;
    });

    try {
      final gelenKitaplar = await _kitapService.kitaplariGetir();
      if (!mounted) return;
      setState(() => kitaplar = gelenKitaplar);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        hataMesaji = 'Kitaplar yüklenemedi. İnternet bağlantını kontrol edip tekrar deneyebilirsin.';
      });
    } finally {
      if (mounted) setState(() => yukleniyor = false);
    }
  }

  List<Kitap> get filtrelenmisKitaplar {
    final arama = aramaMetni.trim().toLowerCase();
    return kitaplar.where((kitap) {
      final aramaUygun =
          arama.isEmpty ||
          kitap.kitapAdi.toLowerCase().contains(arama) ||
          kitap.yazar.toLowerCase().contains(arama);
      final turUygun = seciliTur == 'Tümü' || kitap.tur == seciliTur;
      return aramaUygun && turUygun;
    }).toList();
  }

  void kitapDetayiniAc(Kitap kitap) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => KitapDetayScreen(kitap: kitap)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gorunenKitaplar = filtrelenmisKitaplar;
    final oneCikan = gorunenKitaplar.isNotEmpty ? gorunenKitaplar.first : null;

    return Scaffold(
      backgroundColor: vanilya,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: kahveAcik,
          onRefresh: kitaplariYukle,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _ustBaslik()),
              SliverToBoxAdapter(child: _karsilamaKarti()),
              SliverToBoxAdapter(child: _hedefKarti()),
              SliverToBoxAdapter(child: _aramaVeFiltre()),
              SliverToBoxAdapter(child: _turSecimi()),
              if (yukleniyor)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(color: kahveAcik),
                  ),
                )
              else if (hataMesaji != null)
                SliverFillRemaining(hasScrollBody: false, child: _hataAlani())
              else if (gorunenKitaplar.isEmpty)
                SliverFillRemaining(hasScrollBody: false, child: _bosSonuc())
              else ...[
                if (aramaMetni.isEmpty &&
                    seciliTur == 'Tümü' &&
                    oneCikan != null)
                  SliverToBoxAdapter(child: _haftaninSecimi(oneCikan)),
                if (aramaMetni.isEmpty && seciliTur == 'Tümü')
                  SliverToBoxAdapter(child: _onerilenler(gorunenKitaplar)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            seciliTur == 'Tümü'
                                ? 'Kitaplığını Keşfet'
                                : seciliTur,
                            style: const TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              color: kahve,
                            ),
                          ),
                        ),
                        Text(
                          '${gorunenKitaplar.length} kitap',
                          style: const TextStyle(
                            color: kahveAcik,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final kitap = gorunenKitaplar[index];
                      return _kitapSatiri(kitap);
                    }, childCount: gorunenKitaplar.length),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _ustBaslik() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: adaCayi,
              shape: BoxShape.circle,
            ),
            child: CustomPaint(painter: _BookEmblemPainter()),
          ),
          const SizedBox(width: 9),
          const Expanded(
            child: Text(
              'Okuma Rafım',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontStyle: FontStyle.italic,
                fontSize: 25,
                color: kahve,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded, color: kahve),
          ),
          CircleAvatar(
            radius: 21,
            backgroundColor: adaCayi,
            child: const Icon(Icons.person_outline_rounded, color: kahve),
          ),
        ],
      ),
    );
  }

  Widget _karsilamaKarti() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      padding: const EdgeInsets.fromLTRB(20, 22, 16, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFFF6EBDD), Color(0xFFE8E2D0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hoş geldin! ',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 25,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.bold,
                    color: kahve,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Bugün hangi hikâyeye dalıyoruz?',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 16,
                    color: kahveAcik,
                  ),
                ),
              ],
            ),
          ),
          const Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.coffee_rounded, size: 48, color: kahveAcik),
                SizedBox(width: 8),
                Icon(Icons.favorite_border_rounded, size: 34, color: kahveAcik),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _hedefKarti() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
      decoration: BoxDecoration(
        color: pembe,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.track_changes_rounded,
            size: 48,
            color: Color(0xFFD18F79),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bu Ayki Okuma Hedefin',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 17,
                    color: kahve,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                const Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '0',
                        style: TextStyle(
                          fontSize: 31,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: ' / 3 kitap',
                        style: TextStyle(fontSize: 18),
                      ),
                    ],
                  ),
                  style: TextStyle(color: kahve),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: const LinearProgressIndicator(
                    value: 0,
                    minHeight: 9,
                    backgroundColor: Color(0xFFD4B9A8),
                    valueColor: AlwaysStoppedAnimation(kahveAcik),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.bookmark_rounded,
            size: 35,
            color: Color(0xFFD18F79),
          ),
        ],
      ),
    );
  }

  Widget _aramaVeFiltre() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _aramaController,
              onChanged: (value) => setState(() => aramaMetni = value),
              style: const TextStyle(color: kahve),
              decoration: InputDecoration(
                hintText: 'Kitap veya yazar ara...',
                hintStyle: const TextStyle(color: kahveAcik),
                prefixIcon: const Icon(Icons.search_rounded, color: kahve),
                suffixIcon: aramaMetni.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _aramaController.clear();
                          setState(() => aramaMetni = '');
                        },
                        icon: const Icon(Icons.close, color: kahveAcik),
                      ),
                filled: true,
                fillColor: const Color(0xFFFFF9F1),
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: Color(0xFFD5C5B4)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: Color(0xFFD5C5B4)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: kahveAcik, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            decoration: BoxDecoration(
              color: seftali,
              borderRadius: BorderRadius.circular(22),
            ),
            child: IconButton(
              tooltip: 'Filtreleri temizle',
              onPressed: () {
                _aramaController.clear();
                setState(() {
                  aramaMetni = '';
                  seciliTur = 'Tümü';
                });
              },
              icon: const Icon(Icons.tune_rounded, color: kahve),
            ),
          ),
        ],
      ),
    );
  }

  Widget _turSecimi() {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: turler.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final tur = turler[index];
          final secili = seciliTur == tur;
          return ChoiceChip(
            label: Text(tur),
            selected: secili,
            onSelected: (_) => setState(() => seciliTur = tur),
            selectedColor: adaCayi,
            checkmarkColor: kahve,
            backgroundColor: const Color(0xFFF4E6D7),
            side: BorderSide.none,
            labelStyle: TextStyle(
              color: kahve,
              fontWeight: secili ? FontWeight.bold : FontWeight.normal,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          );
        },
      ),
    );
  }

  Widget _haftaninSecimi(Kitap kitap) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF2DCCB), Color(0xFFF5E5D8)],
        ),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          _kapak(kitap, width: 92, height: 132),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: seftali,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '♕ Haftanın Seçkisi',
                    style: TextStyle(color: kahve, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  kitap.kitapAdi,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: kahve,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  kitap.yazar,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: kahveAcik),
                ),
                const SizedBox(height: 8),
                Text(
                  kitap.tur,
                  style: const TextStyle(color: kahveAcik, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.tonal(
                    onPressed: () => kitapDetayiniAc(kitap),
                    style: FilledButton.styleFrom(
                      backgroundColor: adaCayi,
                      foregroundColor: kahve,
                      visualDensity: VisualDensity.compact,
                    ),
                    child: const Text('Detayı Gör  →'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _onerilenler(List<Kitap> liste) {
    final oneriler = liste.take(10).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
          child: Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: Color(0xFFD6A46F)),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Senin İçin Seçtiklerimiz',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: kahve,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => seciliTur = 'Tümü'),
                child: const Text('', style: TextStyle(color: kahve)),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 188,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            scrollDirection: Axis.horizontal,
            itemCount: oneriler.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final kitap = oneriler[index];
              return GestureDetector(
                onTap: () => kitapDetayiniAc(kitap),
                child: SizedBox(
                  width: 112,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: _kapak(kitap, width: 112, height: 145),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        kitap.kitapAdi,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: kahve,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        kitap.yazar,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: kahveAcik, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _kitapSatiri(Kitap kitap) {
    return Card(
      color: const Color(0xFFF2E5D8),
      elevation: 0.5,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => kitapDetayiniAc(kitap),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _kapak(kitap, width: 76, height: 106),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kitap.kitapAdi,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: kahve,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      kitap.yazar,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: kahveAcik, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: [
                        _etiket(kitap.tur),
                        if (kitap.sayfaSayisi > 0)
                          _etiket('${kitap.sayfaSayisi} sayfa'),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: kahveAcik),
            ],
          ),
        ),
      ),
    );
  }

  Widget _etiket(String yazi) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: adaCayi,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(yazi, style: const TextStyle(fontSize: 10, color: kahve)),
    );
  }

  Widget _kapak(Kitap kitap, {required double width, required double height}) {
    if (kitap.kapakUrl.isEmpty) {
      return Container(
        width: width,
        height: height,
        color: adaCayi,
        child: const Icon(Icons.menu_book_rounded, color: kahveAcik, size: 36),
      );
    }
    return Image.network(
      kitap.kapakUrl,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        width: width,
        height: height,
        color: adaCayi,
        child: const Icon(Icons.menu_book_rounded, color: kahveAcik, size: 36),
      ),
    );
  }

  Widget _hataAlani() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 48, color: kahveAcik),
            const SizedBox(height: 12),
            Text(
              hataMesaji!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: kahve),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: kitaplariYukle,
              style: FilledButton.styleFrom(
                backgroundColor: adaCayi,
                foregroundColor: kahve,
              ),
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bosSonuc() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book_outlined, size: 48, color: kahveAcik),
            const SizedBox(height: 12),
            const Text(
              'Bu aramaya uygun kitap bulamadık.',
              textAlign: TextAlign.center,
              style: TextStyle(color: kahve),
            ),
            TextButton(
              onPressed: () {
                _aramaController.clear();
                setState(() {
                  aramaMetni = '';
                  seciliTur = 'Tümü';
                });
              },
              child: const Text('Filtreleri temizle'),
            ),
          ],
        ),
      ),
    );
  }
}

// Kayıt ekranındaki özgün Okuma Rafım kitap amblemi.
// Burada da aynı çizim kullanılır; farklı bir ikonla değiştirilmez.
class _BookEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const coffee = Color(0xFF8B7968);
    const pink = Color(0xFFEFD5D0);
    const peach = Color(0xFFE9CBAE);

    final scale = size.width / 170;
    canvas.save();
    canvas.scale(scale);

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

    canvas.restore();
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

  double _cos(double angle) => _sin(angle + 1.57079632679);

  double _sin(double x) {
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
