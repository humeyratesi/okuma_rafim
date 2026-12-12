import 'package:flutter/foundation.dart';

import '../models/kitap.dart';

class RafKitabi {
  RafKitabi({required this.kitap});

  final Kitap kitap;
  String durum = 'Okunacak';
  int okunanSayfa = 0;
}

class RafService extends ChangeNotifier {
  RafService._();

  static final RafService instance = RafService._();

  final List<RafKitabi> _kitaplar = [];

  List<RafKitabi> get kitaplar => List.unmodifiable(_kitaplar);

  int get okunanKitapSayisi =>
      _kitaplar.where((item) => item.durum == 'Okundu').length;

  bool iceriyorMu(Kitap kitap) =>
      _kitaplar.any((item) => item.kitap.id == kitap.id);

  bool ekle(Kitap kitap) {
    if (iceriyorMu(kitap)) return false;
    _kitaplar.add(RafKitabi(kitap: kitap));
    notifyListeners();
    return true;
  }

  void durumDegistir(RafKitabi rafKitabi, String yeniDurum) {
    rafKitabi.durum = yeniDurum;
    if (yeniDurum == 'Okundu' && rafKitabi.kitap.sayfaSayisi > 0) {
      rafKitabi.okunanSayfa = rafKitabi.kitap.sayfaSayisi;
    }
    notifyListeners();
  }

  void sayfaGuncelle(RafKitabi rafKitabi, int sayfa) {
    final toplam = rafKitabi.kitap.sayfaSayisi;
    rafKitabi.okunanSayfa = toplam > 0
        ? sayfa.clamp(0, toplam).toInt()
        : (sayfa < 0 ? 0 : sayfa);

    if (toplam > 0 && rafKitabi.okunanSayfa == toplam) {
      rafKitabi.durum = 'Okundu';
    } else if (rafKitabi.okunanSayfa > 0 && rafKitabi.durum == 'Okunacak') {
      rafKitabi.durum = 'Okunuyor';
    }
    notifyListeners();
  }

  void cikar(RafKitabi rafKitabi) {
    _kitaplar.remove(rafKitabi);
    notifyListeners();
  }
}
