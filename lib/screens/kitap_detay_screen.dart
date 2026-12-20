import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/kitap.dart';
import '../services/raf_service.dart';

class KitapDetayScreen extends StatefulWidget {
  const KitapDetayScreen({super.key, required this.kitap});

  final Kitap kitap;

  @override
  State<KitapDetayScreen> createState() => _KitapDetayScreenState();
}

class _KitapDetayScreenState extends State<KitapDetayScreen> {
  static const Color vanilya = Color(0xFFF8F3EA);
  static const Color yulaf = Color(0xFFE9DCCB);
  static const Color adaCayi = Color(0xFFD9E2D3);
  static const Color seftali = Color(0xFFE9CBAE);
  static const Color kahve = Color(0xFF765F4D);
  static const Color kahveAcik = Color(0xFF8B7968);

  static const Color koyuArkaPlan = Color(0xFF292B27);
  static const Color koyuKart = Color(0xFF3A3D36);
  static const Color koyuYesil = Color(0xFF465347);
  static const Color acikYazi = Color(0xFFF8F3EA);
  static const Color koyuIkincilYazi = Color(0xFFD0C7BA);

  late final Future<String?> _aciklamaFuture;

  @override
  void initState() {
    super.initState();
    _aciklamaFuture = _kitapAciklamasiniGetir();
  }

  Future<String?> _kitapAciklamasiniGetir() async {
    final id = widget.kitap.id;
    if (!id.startsWith('/works/')) return null;

    try {
      final uri = Uri.https('openlibrary.org', '$id.json');
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) return null;

      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! Map<String, dynamic>) return null;

      final dynamic description = data['description'];
      if (description is String && description.trim().isNotEmpty) {
        return description.trim();
      }
      if (description is Map<String, dynamic>) {
        final value = description['value']?.toString().trim();
        if (value != null && value.isNotEmpty) return value;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  void _rafimaEkle() {
    final eklendi = RafService.instance.ekle(widget.kitap);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          eklendi
              ? '“${widget.kitap.kitapAdi}” rafına eklendi!'
              : 'Bu kitap zaten rafında bulunuyor.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kitap = widget.kitap;
    final zatenEklendi = RafService.instance.iceriyorMu(kitap);
    final koyuTema = Theme.of(context).brightness == Brightness.dark;

    final arkaPlan = koyuTema ? koyuArkaPlan : vanilya;
    final appBarRengi = koyuTema ? koyuYesil : adaCayi;
    final kartRengi = koyuTema ? koyuKart : yulaf;
    final aciklamaKartRengi = koyuTema
        ? const Color(0xFF343831)
        : const Color(0xFFF3E9DE);
    final baslikRengi = koyuTema ? acikYazi : kahve;
    final yaziRengi = koyuTema ? koyuIkincilYazi : kahveAcik;

    return Scaffold(
      backgroundColor: arkaPlan,
      appBar: AppBar(
        title: const Text(
          'Kitap Detayı',
          style: TextStyle(fontFamily: 'Georgia', fontWeight: FontWeight.w600),
        ),
        backgroundColor: appBarRengi,
        foregroundColor: koyuTema ? acikYazi : kahve,
        surfaceTintColor: appBarRengi,
        scrolledUnderElevation: 0,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: kitap.kapakUrl.isNotEmpty
                      ? Image.network(
                          kitap.kapakUrl,
                          width: 175,
                          height: 250,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _kapakYedegi(koyuTema),
                        )
                      : _kapakYedegi(koyuTema),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                kitap.kitapAdi,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: baslikRengi,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                kitap.yazar,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: yaziRengi),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: kartRengi,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _BilgiKutusu(
                      baslik: 'Tür',
                      deger: kitap.tur,
                      koyuTema: koyuTema,
                    ),
                    _BilgiKutusu(
                      baslik: 'Sayfa',
                      deger: kitap.sayfaSayisi > 0
                          ? '${kitap.sayfaSayisi}'
                          : 'Bilinmiyor',
                      koyuTema: koyuTema,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Kitabın Hikâyesi',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: baslikRengi,
                ),
              ),
              const SizedBox(height: 10),
              FutureBuilder<String?>(
                future: _aciklamaFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: aciklamaKartRengi,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: koyuTema ? adaCayi : kahveAcik,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Kitabın kısa tanıtımı yükleniyor...',
                              style: TextStyle(color: yaziRengi),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final apiAciklama = snapshot.data;
                  final aciklama =
                      (apiAciklama != null && apiAciklama.isNotEmpty)
                      ? apiAciklama
                      : (kitap.aciklama.isNotEmpty &&
                                !kitap.aciklama.startsWith('İlk basım yılı:')
                            ? kitap.aciklama
                            : 'Bu kitap için henüz kısa bir tanıtım bulunmuyor. '
                                  'Kitabın adı ve türü üzerinden daha fazla bilgi edinmek için '
                                  'kütüphane kaynaklarına göz atabilirsin.');

                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: aciklamaKartRengi,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      aciklama,
                      style: TextStyle(
                        height: 1.65,
                        fontSize: 15,
                        color: yaziRengi,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 26),
              ElevatedButton.icon(
                onPressed: _rafimaEkle,
                icon: Icon(
                  zatenEklendi
                      ? Icons.bookmark_added_rounded
                      : Icons.bookmark_add_outlined,
                ),
                label: Text(zatenEklendi ? 'Rafımda' : 'Rafıma Ekle'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: koyuTema
                      ? koyuYesil
                      : (zatenEklendi ? adaCayi : seftali),
                  foregroundColor: koyuTema ? acikYazi : kahveAcik,
                  minimumSize: const Size(double.infinity, 52),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kapakYedegi(bool koyuTema) {
    return Container(
      width: 175,
      height: 250,
      color: koyuTema ? koyuYesil : adaCayi,
      child: Icon(
        Icons.menu_book_rounded,
        size: 64,
        color: koyuTema ? acikYazi : kahveAcik,
      ),
    );
  }
}

class _BilgiKutusu extends StatelessWidget {
  const _BilgiKutusu({
    required this.baslik,
    required this.deger,
    required this.koyuTema,
  });

  final String baslik;
  final String deger;
  final bool koyuTema;

  @override
  Widget build(BuildContext context) {
    final baslikRengi = koyuTema
        ? const Color(0xFFD0C7BA)
        : const Color(0xFF8B7968);
    final degerRengi = koyuTema
        ? const Color(0xFFF8F3EA)
        : const Color(0xFF765F4D);

    return Column(
      children: [
        Text(baslik, style: TextStyle(fontSize: 12, color: baslikRengi)),
        const SizedBox(height: 5),
        SizedBox(
          width: 120,
          child: Text(
            deger,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: degerRengi,
            ),
          ),
        ),
      ],
    );
  }
}
