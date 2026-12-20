import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/kitap.dart';

class KitapService {
  static const String _baseUrl = 'https://openlibrary.org/search.json';

  static const int _hedefKitapSayisi = 40;
  static const int _minimumKitapSayisi = 15;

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

  // Ana kitap listesi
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

      try {
        final response = await http
            .get(uri, headers: {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 12));

        if (response.statusCode != 200) {
          debugPrint(
            '${arama['tur']} kitapları alınamadı. '
            'Yanıt kodu: ${response.statusCode}',
          );
          continue;
        }

        final data =
            jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

        final docs = data['docs'] as List<dynamic>? ?? [];

        int buTurdenEklenen = 0;

        for (final dynamic item in docs) {
          if (item is! Map<String, dynamic>) continue;

          final baslik = (item['title'] ?? '').toString().trim();

          if (baslik.isEmpty) continue;

          final yazarlar = item['author_name'] as List<dynamic>? ?? [];

          final yazar = yazarlar.isNotEmpty
              ? yazarlar.first.toString()
              : 'Yazar bilgisi yok';

          final key = (item['key'] ?? '').toString();

          final benzersizKimlik = key.isNotEmpty ? key : '$baslik-$yazar';

          if (!eklenenler.add(benzersizKimlik)) continue;

          final kapakId = item['cover_i'] as int?;

          final sayfa = (item['number_of_pages_median'] as num?)?.toInt() ?? 0;

          final yil = (item['first_publish_year'] as num?)?.toInt();

          // API verisi Kitap.fromJson ile modele dönüştürülüyor.
          final kitap = Kitap.fromJson({
            'id': benzersizKimlik,
            'kitapAdi': baslik,
            'yazar': yazar,
            'tur': arama['tur']!,
            'sayfaSayisi': sayfa,
            'aciklama': yil != null
                ? 'İlk basım yılı: $yil'
                : 'Bu kitap için kısa açıklama henüz bulunmuyor.',
            'kapakUrl': kapakId != null
                ? 'https://covers.openlibrary.org/b/id/$kapakId-M.jpg'
                : '',
          });

          kitaplar.add(kitap);
          buTurdenEklenen++;

          if (buTurdenEklenen >= 5) break;

          if (kitaplar.length >= _hedefKitapSayisi) break;
        }
      } catch (e) {
        debugPrint('${arama['tur']} kitapları yüklenemedi: $e');
        continue;
      }

      if (kitaplar.length >= _hedefKitapSayisi) break;
    }

    // 40 kitap tamamlanmadıysa ek aramalar yapılır.
    if (kitaplar.length < _hedefKitapSayisi) {
      await _eksikKitaplariTamamla(kitaplar, eklenenler);
    }

    // Ödevin minimum 15 kitap şartı kontrol edilir.
    if (kitaplar.length < _minimumKitapSayisi) {
      throw Exception(
        'Yeterli sayıda kitap yüklenemedi. '
        'Lütfen internet bağlantınızı kontrol edip tekrar deneyin.',
      );
    }

    return kitaplar.take(_hedefKitapSayisi).toList();
  }

  // Eksik kitapları tamamlamak için ek API aramaları
  Future<void> _eksikKitaplariTamamla(
    List<Kitap> kitaplar,
    Set<String> eklenenler,
  ) async {
    const List<Map<String, String>> ekAramalar = [
      {'tur': 'Roman', 'konu': 'novels'},
      {'tur': 'Klasik', 'konu': 'classic literature'},
      {'tur': 'Bilim Kurgu', 'konu': 'science fiction'},
      {'tur': 'Polisiye', 'konu': 'detective fiction'},
      {'tur': 'Fantastik', 'konu': 'fantasy fiction'},
      {'tur': 'Kişisel Gelişim', 'konu': 'personal development'},
      {'tur': 'Tarih', 'konu': 'world history'},
      {'tur': 'Şiir', 'konu': 'poetry collections'},
    ];

    for (final arama in ekAramalar) {
      if (kitaplar.length >= _hedefKitapSayisi) break;

      final uri = Uri.parse(_baseUrl).replace(
        queryParameters: {
          'q': 'subject:${arama['konu']}',
          'limit': '15',
          'fields': 'key,title,author_name,subject,number_of_pages_median,cover_i,first_publish_year',
        },
      );

      try {
        final response = await http
            .get(uri, headers: {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 20));

        if (response.statusCode != 200) {
          debugPrint(
            'Ek kitap araması başarısız: ${arama['konu']} '
            '(Kod: ${response.statusCode})',
          );
          continue;
        }

        final data =
            jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

        final docs = data['docs'] as List<dynamic>? ?? [];

        for (final dynamic item in docs) {
          if (kitaplar.length >= _hedefKitapSayisi) break;

          if (item is! Map<String, dynamic>) continue;

          final baslik = (item['title'] ?? '').toString().trim();

          if (baslik.isEmpty) continue;

          final yazarlar = item['author_name'] as List<dynamic>? ?? [];

          final yazar = yazarlar.isNotEmpty
              ? yazarlar.first.toString()
              : 'Yazar bilgisi yok';

          final key = (item['key'] ?? '').toString();

          final benzersizKimlik = key.isNotEmpty ? key : '$baslik-$yazar';

          if (!eklenenler.add(benzersizKimlik)) continue;

          final kapakId = item['cover_i'] as int?;

          final sayfa = (item['number_of_pages_median'] as num?)?.toInt() ?? 0;

          final yil = (item['first_publish_year'] as num?)?.toInt();

          // Ek aramalardan gelen veriler de fromJson ile dönüştürülüyor.
          final kitap = Kitap.fromJson({
            'id': benzersizKimlik,
            'kitapAdi': baslik,
            'yazar': yazar,
            'tur': arama['tur']!,
            'sayfaSayisi': sayfa,
            'aciklama': yil != null
                ? 'İlk basım yılı: $yil'
                : 'Bu kitap için kısa açıklama henüz bulunmuyor.',
            'kapakUrl': kapakId != null
                ? 'https://covers.openlibrary.org/b/id/$kapakId-M.jpg'
                : '',
          });

          kitaplar.add(kitap);
        }
      } catch (e) {
        debugPrint('Ek kitap araması sırasında hata oluştu: $e');
        continue;
      }
    }
  }
}
