import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/kitap.dart';
import 'auth_service.dart';

class RafKitabi {
  RafKitabi({required this.kitap});

  final Kitap kitap;
  String durum = 'Okunacak';
  int okunanSayfa = 0;
  DateTime? tamamlanmaTarihi;

  Map<String, dynamic> toJson() {
    return {
      'kitap': {
        'id': kitap.id,
        'kitapAdi': kitap.kitapAdi,
        'yazar': kitap.yazar,
        'tur': kitap.tur,
        'sayfaSayisi': kitap.sayfaSayisi,
        'aciklama': kitap.aciklama,
        'kapakUrl': kitap.kapakUrl,
      },
      'durum': durum,
      'okunanSayfa': okunanSayfa,
      'tamamlanmaTarihi': tamamlanmaTarihi?.toIso8601String(),
    };
  }

  factory RafKitabi.fromJson(Map<String, dynamic> json) {
    final kitapVerisi = Map<String, dynamic>.from(json['kitap'] as Map);
    final rafKitabi = RafKitabi(kitap: Kitap.fromJson(kitapVerisi));

    rafKitabi.durum = json['durum']?.toString() ?? 'Okunacak';
    rafKitabi.okunanSayfa = (json['okunanSayfa'] as num?)?.toInt() ?? 0;

    final tarih = json['tamamlanmaTarihi']?.toString();
    if (tarih != null && tarih.isNotEmpty) {
      rafKitabi.tamamlanmaTarihi = DateTime.tryParse(tarih);
    } else if (rafKitabi.durum == 'Okundu') {
      // Eski sürümde tamamlanma tarihi tutulmadığından,
      // eski "Okundu" kitaplarını ilk açılışta bu aya dahil ediyoruz.
      rafKitabi.tamamlanmaTarihi = DateTime.now();
    }

    return rafKitabi;
  }
}

class RafService extends ChangeNotifier {
  RafService._();

  static final RafService instance = RafService._();

  static const String _eskiKayitAnahtari = 'okuma_rafim_kitaplar';

  final List<RafKitabi> _kitaplar = [];
  String? _aktifKullaniciId;
  bool _yuklendi = false;
  Future<void> _kaydetmeSirasi = Future<void>.value();

  String _kullaniciKayitAnahtari(String userId) =>
      'okuma_rafim_kitaplar_$userId';

  List<RafKitabi> get kitaplar => List.unmodifiable(_kitaplar);

  int get okunanKitapSayisi =>
      _kitaplar.where((item) => item.durum == 'Okundu').length;

  int get buAyOkunanKitapSayisi {
    final simdi = DateTime.now();
    return _kitaplar.where((item) {
      final tarih = item.tamamlanmaTarihi;
      return item.durum == 'Okundu' &&
          tarih != null &&
          tarih.year == simdi.year &&
          tarih.month == simdi.month;
    }).length;
  }

  bool iceriyorMu(Kitap kitap) =>
      _kitaplar.any((item) => item.kitap.id == kitap.id);

  /// Aktif kullanıcının kitaplığını yükler.
  /// Kullanıcı değiştiğinde önceki kullanıcının bellekteki kitaplarını temizler.
  Future<void> kullaniciDegistir(String userId) async {
    if (_aktifKullaniciId == userId && _yuklendi) return;

    _aktifKullaniciId = userId;
    _yuklendi = false;
    _kitaplar.clear();
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final yeniAnahtar = _kullaniciKayitAnahtari(userId);

      // Eski sürümde tek ortak anahtar vardı. Veriyi ilk kullanıcıya
      // bir defaya mahsus aktararak mevcut kitapların kaybolmasını önle.
      if (!prefs.containsKey(yeniAnahtar) &&
          prefs.containsKey(_eskiKayitAnahtari)) {
        final eskiVeri = prefs.getString(_eskiKayitAnahtari);
        if (eskiVeri != null) {
          await prefs.setString(yeniAnahtar, eskiVeri);
        }
        await prefs.remove(_eskiKayitAnahtari);
      }

      final kayitliVeri = prefs.getString(yeniAnahtar);
      if (kayitliVeri != null && kayitliVeri.isNotEmpty) {
        final List<dynamic> liste = jsonDecode(kayitliVeri);
        _kitaplar.addAll(
          liste.map(
            (item) =>
                RafKitabi.fromJson(Map<String, dynamic>.from(item as Map)),
          ),
        );
      }
    } catch (e) {
      debugPrint('Kullanıcının kitaplığı yüklenirken hata oluştu: $e');
    }

    _yuklendi = true;
    notifyListeners();
  }

  /// Geriye dönük uyumluluk için; aktif AuthService kullanıcısını yükler.
  Future<void> yukle() async {
    final user = AuthService.instance.currentUser;
    if (user == null) return;
    await kullaniciDegistir(user.id);
  }

  Future<void> _kaydet() {
    final userId = _aktifKullaniciId;
    if (userId == null || !_yuklendi) return Future<void>.value();

    final veri = jsonEncode(_kitaplar.map((item) => item.toJson()).toList());
    final anahtar = _kullaniciKayitAnahtari(userId);

    // Hızlı arka arkaya güncellemelerde eski kayıt yenisinin üzerine yazmasın.
    _kaydetmeSirasi = _kaydetmeSirasi
        .then((_) async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(anahtar, veri);
        })
        .catchError((Object e) {
          debugPrint('Kitaplar kaydedilirken hata oluştu: $e');
        });

    return _kaydetmeSirasi;
  }

  bool ekle(Kitap kitap) {
    if (!_yuklendi || iceriyorMu(kitap)) return false;

    _kitaplar.add(RafKitabi(kitap: kitap));
    _kaydet();
    notifyListeners();
    return true;
  }

  void durumDegistir(RafKitabi rafKitabi, String yeniDurum) {
    if (!_kitaplar.contains(rafKitabi)) return;

    rafKitabi.durum = yeniDurum;

    if (yeniDurum == 'Okundu') {
      if (rafKitabi.kitap.sayfaSayisi > 0) {
        rafKitabi.okunanSayfa = rafKitabi.kitap.sayfaSayisi;
      }
      rafKitabi.tamamlanmaTarihi ??= DateTime.now();
    } else {
      rafKitabi.tamamlanmaTarihi = null;
    }

    _kaydet();
    notifyListeners();
  }

  void sayfaGuncelle(RafKitabi rafKitabi, int sayfa) {
    if (!_kitaplar.contains(rafKitabi)) return;

    final toplam = rafKitabi.kitap.sayfaSayisi;
    rafKitabi.okunanSayfa = toplam > 0
        ? sayfa.clamp(0, toplam).toInt()
        : (sayfa < 0 ? 0 : sayfa);

    if (toplam > 0 && rafKitabi.okunanSayfa == toplam) {
      rafKitabi.durum = 'Okundu';
      rafKitabi.tamamlanmaTarihi ??= DateTime.now();
    } else {
      if (rafKitabi.durum == 'Okundu') {
        rafKitabi.durum = rafKitabi.okunanSayfa > 0 ? 'Okunuyor' : 'Okunacak';
      } else if (rafKitabi.okunanSayfa > 0 && rafKitabi.durum == 'Okunacak') {
        rafKitabi.durum = 'Okunuyor';
      }
      rafKitabi.tamamlanmaTarihi = null;
    }

    _kaydet();
    notifyListeners();
  }

  void cikar(RafKitabi rafKitabi) {
    if (!_kitaplar.remove(rafKitabi)) return;
    _kaydet();
    notifyListeners();
  }
}
