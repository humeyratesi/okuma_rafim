import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    final koyuTema = Theme.of(context).brightness == Brightness.dark;

    final arkaPlan = koyuTema ? const Color(0xFF292B27) : vanilya;

    final kartRengi = koyuTema
        ? const Color(0xFF3A3D36)
        : const Color(0xFFF2E5D8);

    final yaziRengi = koyuTema ? const Color(0xFFF8F3EA) : kahve;

    final vurguRengi = koyuTema ? const Color(0xFFD9E2D3) : kahve;

    final acikYesil = koyuTema ? const Color(0xFF465347) : adaCayi;

    final ilerlemeArkaPlan = koyuTema ? const Color(0xFF596052) : seftali;

    return Scaffold(
      backgroundColor: arkaPlan,
      appBar: AppBar(
        backgroundColor: koyuTema ? const Color(0xFF465347) : adaCayi,
        surfaceTintColor: Colors.transparent,
        foregroundColor: yaziRengi,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: const Text(
          'Kitaplığım',
          style: TextStyle(fontFamily: 'Georgia', fontWeight: FontWeight.bold),
        ),
      ),
      body: AnimatedBuilder(
        animation: RafService.instance,
        builder: (context, _) {
          final kitaplar = RafService.instance.kitaplar;

          if (kitaplar.isEmpty) {
            return _bosRaf(yaziRengi, acikYesil, koyuTema);
          }

          return FutureBuilder<SharedPreferences>(
            future: SharedPreferences.getInstance(),
            builder: (context, snapshot) {
              final hedef = snapshot.data?.getInt('reading_goal_count') ?? 1;

              return Column(
                children: [
                  _ozetKarti(
                    kitaplar.length,
                    RafService.instance.okunanKitapSayisi,
                    hedef,
                    kartRengi,
                    yaziRengi,
                    vurguRengi,
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: kitaplar.length,
                      itemBuilder: (context, index) => _kitapKarti(
                        context,
                        kitaplar[index],
                        koyuTema,
                        kartRengi,
                        yaziRengi,
                        vurguRengi,
                        acikYesil,
                        ilerlemeArkaPlan,
                        arkaPlan,
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _ozetKarti(
    int toplam,
    int okunan,
    int hedef,
    Color kartRengi,
    Color yaziRengi,
    Color vurguRengi,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: kartRengi,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Icon(Icons.menu_book_rounded, color: vurguRengi, size: 38),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Okuma yolculuğun',
                  style: TextStyle(
                    color: yaziRengi,
                    fontFamily: 'Georgia',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$toplam kitap • $okunan kitap tamamlandı',
                  style: TextStyle(color: yaziRengi, fontSize: 13),
                ),
                const SizedBox(height: 5),
                Text(
                  'Hedefin: $hedef kitap',
                  style: TextStyle(
                    color: yaziRengi,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bosRaf(Color yaziRengi, Color acikYesil, bool koyuTema) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                color: acikYesil,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.menu_book_rounded, color: yaziRengi, size: 56),
            ),
            const SizedBox(height: 22),
            Text(
              'Rafın henüz boş',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: yaziRengi,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Keşfet sayfasından sevdiğin kitapları rafına ekleyerek kendi okuma köşeni oluşturabilirsin.',
              textAlign: TextAlign.center,
              style: TextStyle(color: yaziRengi, height: 1.5, fontSize: 14),
            ),
            const SizedBox(height: 18),
            const Icon(Icons.favorite_rounded, color: Color(0xFFD7A69A)),
          ],
        ),
      ),
    );
  }

  Widget _kitapKarti(
    BuildContext context,
    RafKitabi rafKitabi,
    bool koyuTema,
    Color kartRengi,
    Color yaziRengi,
    Color vurguRengi,
    Color acikYesil,
    Color ilerlemeArkaPlan,
    Color arkaPlan,
  ) {
    final kitap = rafKitabi.kitap;
    final toplam = kitap.sayfaSayisi;

    final ilerleme = toplam > 0
        ? (rafKitabi.okunanSayfa / toplam).clamp(0.0, 1.0)
        : 0.0;

    return Card(
      color: kartRengi,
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
                          color: acikYesil,
                          child: Icon(Icons.menu_book, color: yaziRengi),
                        )
                      : Image.network(
                          kitap.kapakUrl,
                          width: 76,
                          height: 108,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 76,
                            height: 108,
                            color: acikYesil,
                            child: Icon(Icons.menu_book, color: yaziRengi),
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
                        style: TextStyle(
                          color: yaziRengi,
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
                        style: TextStyle(color: yaziRengi, fontSize: 13),
                      ),
                      const SizedBox(height: 9),
                      DropdownButtonFormField<String>(
                        initialValue: rafKitabi.durum,
                        isExpanded: true,
                        dropdownColor: kartRengi,
                        style: TextStyle(color: yaziRengi),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: arkaPlan,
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
                  icon: Icon(Icons.delete_outline, color: vurguRengi),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Okunan sayfalar',
                    style: TextStyle(
                      color: yaziRengi,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  toplam > 0
                      ? '${rafKitabi.okunanSayfa} / $toplam'
                      : '${rafKitabi.okunanSayfa} sayfa',
                  style: TextStyle(color: yaziRengi, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: ilerleme,
                minHeight: 8,
                backgroundColor: ilerlemeArkaPlan,
                valueColor: AlwaysStoppedAnimation(vurguRengi),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: ValueKey('${kitap.id}-${rafKitabi.okunanSayfa}'),
              initialValue: rafKitabi.okunanSayfa.toString(),
              keyboardType: TextInputType.number,
              style: TextStyle(color: yaziRengi),
              decoration: InputDecoration(
                labelText: 'Okuduğun sayfa',
                labelStyle: TextStyle(color: yaziRengi),
                isDense: true,
                filled: true,
                fillColor: arkaPlan,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: vurguRengi, width: 2),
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
