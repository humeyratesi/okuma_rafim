import 'package:flutter/material.dart';

import '../services/raf_service.dart';

class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key});

  static const Color vanilya = Color(0xFFF8F3EA);
  static const Color adaCayi = Color(0xFFD9E2D3);
  static const Color yulaf = Color(0xFFE9DCCB);
  static const Color kahve = Color(0xFF8B7968);
  static const Color seftali = Color(0xFFE9CBAE);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: vanilya,
      appBar: AppBar(
        backgroundColor: adaCayi,
        foregroundColor: kahve,
        elevation: 0,
        title: const Text(
          'Kitaplığım',
          style: TextStyle(fontFamily: 'Georgia', fontWeight: FontWeight.bold),
        ),
      ),
      body: AnimatedBuilder(
        animation: RafService.instance,
        builder: (context, _) {
          final kitaplar = RafService.instance.kitaplar;
          if (kitaplar.isEmpty) return _bosRaf();

          return Column(
            children: [
              _ozetKarti(
                kitaplar.length,
                RafService.instance.okunanKitapSayisi,
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: kitaplar.length,
                  itemBuilder: (context, index) =>
                      _kitapKarti(context, kitaplar[index]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _ozetKarti(int toplam, int okunan) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: yulaf,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const Icon(Icons.menu_book_rounded, color: kahve, size: 38),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Okuma yolculuğun',
                  style: TextStyle(
                    color: kahve,
                    fontFamily: 'Georgia',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$toplam kitap • $okunan kitap tamamlandı',
                  style: const TextStyle(color: kahve, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bosRaf() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: const BoxDecoration(
                color: adaCayi,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: kahve,
                size: 56,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Rafın henüz boş',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: kahve,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Keşfet sayfasından sevdiğin kitapları rafına ekleyerek kendi okuma köşeni oluşturabilirsin.',
              textAlign: TextAlign.center,
              style: TextStyle(color: kahve, height: 1.5, fontSize: 14),
            ),
            const SizedBox(height: 18),
            const Icon(Icons.favorite_rounded, color: Color(0xFFD7A69A)),
          ],
        ),
      ),
    );
  }

  Widget _kitapKarti(BuildContext context, RafKitabi rafKitabi) {
    final kitap = rafKitabi.kitap;
    final toplam = kitap.sayfaSayisi;
    final ilerleme = toplam > 0
        ? (rafKitabi.okunanSayfa / toplam).clamp(0.0, 1.0)
        : 0.0;

    return Card(
      color: const Color(0xFFF2E5D8),
      elevation: 0.5,
      margin: const EdgeInsets.only(bottom: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: kitap.kapakUrl.isEmpty
                      ? Container(
                          width: 76,
                          height: 108,
                          color: adaCayi,
                          child: const Icon(Icons.menu_book, color: kahve),
                        )
                      : Image.network(
                          kitap.kapakUrl,
                          width: 76,
                          height: 108,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 76,
                            height: 108,
                            color: adaCayi,
                            child: const Icon(Icons.menu_book, color: kahve),
                          ),
                        ),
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
                          color: kahve,
                          fontFamily: 'Georgia',
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        kitap.yazar,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: kahve, fontSize: 13),
                      ),
                      const SizedBox(height: 9),
                      DropdownButtonFormField<String>(
                        initialValue: rafKitabi.durum,
                        isExpanded: true,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: vanilya,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Okunacak',
                            child: Text('Okunacak'),
                          ),
                          DropdownMenuItem(
                            value: 'Okunuyor',
                            child: Text('Okunuyor'),
                          ),
                          DropdownMenuItem(
                            value: 'Okundu',
                            child: Text('Okundu'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            RafService.instance.durumDegistir(rafKitabi, value);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Raftan çıkar',
                  onPressed: () {
                    RafService.instance.cikar(rafKitabi);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Kitap rafından çıkarıldı.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.delete_outline, color: kahve),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Okunan sayfalar',
                    style: TextStyle(color: kahve, fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  toplam > 0
                      ? '${rafKitabi.okunanSayfa} / $toplam'
                      : '${rafKitabi.okunanSayfa} sayfa',
                  style: const TextStyle(color: kahve, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: ilerleme,
                minHeight: 8,
                backgroundColor: seftali,
                valueColor: const AlwaysStoppedAnimation(kahve),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: ValueKey('${kitap.id}-${rafKitabi.okunanSayfa}'),
              initialValue: rafKitabi.okunanSayfa.toString(),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Okuduğun sayfa',
                isDense: true,
                filled: true,
                fillColor: vanilya,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                final sayfa = int.tryParse(value);
                if (sayfa != null) {
                  RafService.instance.sayfaGuncelle(rafKitabi, sayfa);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
