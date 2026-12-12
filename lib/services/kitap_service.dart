import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/kitap.dart';

class KitapService {
  static const String _baseUrl = 'https://openlibrary.org/search.json';

  // Her tür için ayrı arama yapıyoruz. Böylece liste tek bir türün
  // (örneğin yalnızca roman/fiction) kitaplarıyla dolmuyor.
  static const List<Map<String, String>> _turAramalari = [
    {'tur': 'Roman', 'konu': 'fiction'},
    {'tur': 'Klasik', 'konu': 'classics'},
    {'tur': 'Bilim Kurgu', 'konu': 'science_fiction'},
    {'tur': 'Polisiye', 'konu': 'mystery'},
    {'tur': 'Fantastik', 'konu': 'fantasy'},
    {'tur': 'Kişisel Gelişim', 'konu': 'self_help'},
    {'tur': 'Tarih', 'konu': 'history'},
    {'tur': 'Şiir', 'konu': 'poetry'},
  ];

  Future<List<Kitap>> kitaplariGetir() async {
    final List<Kitap> kitaplar = [];
    final Set<String> eklenenler = {};

    for (final arama in _turAramalari) {
      final uri = Uri.parse(_baseUrl).replace(
        queryParameters: {
          'q': 'subject:${arama['konu']}',
          'limit': '18',
          'fields': 'key,title,author_name,subject,number_of_pages_median,cover_i,first_publish_year',
        },
      );

      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        continue;
      }

      final Map<String, dynamic> data =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final List<dynamic> docs = (data['docs'] as List<dynamic>?) ?? [];

      int buTurdenEklenen = 0;
      for (final dynamic item in docs) {
        if (item is! Map<String, dynamic>) continue;

        final String baslik = (item['title'] ?? '').toString().trim();
        if (baslik.isEmpty) continue;

        final List<dynamic> yazarlar =
            (item['author_name'] as List<dynamic>?) ?? [];
        final String yazar = yazarlar.isNotEmpty
            ? yazarlar.first.toString()
            : 'Yazar bilgisi yok';

        final String key = (item['key'] ?? '').toString();
        final String benzersizKimlik = key.isNotEmpty ? key : '$baslik-$yazar';
        if (!eklenenler.add(benzersizKimlik)) continue;

        final int? kapakId = item['cover_i'] as int?;
        final int sayfa =
            (item['number_of_pages_median'] as num?)?.toInt() ?? 0;
        final int? yil = (item['first_publish_year'] as num?)?.toInt();

        kitaplar.add(
          Kitap(
            id: benzersizKimlik,
            kitapAdi: baslik,
            yazar: yazar,
            tur: arama['tur']!,
            sayfaSayisi: sayfa,
            aciklama: yil != null
                ? 'İlk basım yılı: $yil'
                : 'Bu kitap için kısa açıklama henüz bulunmuyor.',
            kapakUrl: kapakId != null
                ? 'https://covers.openlibrary.org/b/id/$kapakId-M.jpg'
                : '',
          ),
        );

        buTurdenEklenen++;
        if (buTurdenEklenen >= 5) break;
      }
    }

    if (kitaplar.length < 40) {
      // Bazı türlerde API az sonuç döndürürse farklı konulardan tamamla.
      await _eksikKitaplariTamamla(kitaplar, eklenenler);
    }

    return kitaplar.take(40).toList();
  }

  Future<void> _eksikKitaplariTamamla(
    List<Kitap> kitaplar,
    Set<String> eklenenler,
  ) async {
    const ekAramalar = [
      {'tur': 'Roman', 'konu': 'novel'},
      {'tur': 'Polisiye', 'konu': 'detective'},
      {'tur': 'Fantastik', 'konu': 'mythology'},
      {'tur': 'Kişisel Gelişim', 'konu': 'personal_development'},
      {'tur': 'Tarih', 'konu': 'biography'},
      {'tur': 'Şiir', 'konu': 'poems'},
      {'tur': 'Bilim Kurgu', 'konu': 'space'},
      {'tur': 'Klasik', 'konu': 'literature'},
    ];

    for (final arama in ekAramalar) {
      if (kitaplar.length >= 40) break;

      final uri = Uri.parse(_baseUrl).replace(
        queryParameters: {
          'q': 'subject:${arama['konu']}',
          'limit': '15',
          'fields': 'key,title,author_name,number_of_pages_median,cover_i,first_publish_year',
        },
      );

      try {
        final response = await http
            .get(uri, headers: {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 20));
        if (response.statusCode != 200) continue;

        final Map<String, dynamic> data =
            jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final List<dynamic> docs = (data['docs'] as List<dynamic>?) ?? [];

        for (final dynamic item in docs) {
          if (kitaplar.length >= 40) break;
          if (item is! Map<String, dynamic>) continue;

          final String baslik = (item['title'] ?? '').toString().trim();
          if (baslik.isEmpty) continue;

          final List<dynamic> yazarlar =
              (item['author_name'] as List<dynamic>?) ?? [];
          final String yazar = yazarlar.isNotEmpty
              ? yazarlar.first.toString()
              : 'Yazar bilgisi yok';

          final String key = (item['key'] ?? '').toString();
          final String kimlik = key.isNotEmpty ? key : '$baslik-$yazar';
          if (!eklenenler.add(kimlik)) continue;

          final int? kapakId = item['cover_i'] as int?;
          final int sayfa =
              (item['number_of_pages_median'] as num?)?.toInt() ?? 0;
          final int? yil = (item['first_publish_year'] as num?)?.toInt();

          kitaplar.add(
            Kitap(
              id: kimlik,
              kitapAdi: baslik,
              yazar: yazar,
              tur: arama['tur']!,
              sayfaSayisi: sayfa,
              aciklama: yil != null
                  ? 'İlk basım yılı: $yil'
                  : 'Bu kitap için kısa açıklama henüz bulunmuyor.',
              kapakUrl: kapakId != null
                  ? 'https://covers.openlibrary.org/b/id/$kapakId-M.jpg'
                  : '',
            ),
          );
        }
      } catch (_) {
        // Bir ek arama başarısız olursa diğer türlerle devam et.
      }
    }
  }
}
