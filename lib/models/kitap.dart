class Kitap {
  final String id;
  final String kitapAdi;
  final String yazar;
  final String tur;
  final int sayfaSayisi;
  final String aciklama;
  final String kapakUrl;

  Kitap({
    required this.id,
    required this.kitapAdi,
    required this.yazar,
    required this.tur,
    required this.sayfaSayisi,
    required this.aciklama,
    required this.kapakUrl,
  });

  factory Kitap.fromJson(Map<String, dynamic> json) {
    return Kitap(
      id: json['id']?.toString() ?? '',
      kitapAdi: json['kitapAdi'] ?? '',
      yazar: json['yazar'] ?? '',
      tur: json['tur'] ?? '',
      sayfaSayisi: json['sayfaSayisi'] ?? 0,
      aciklama: json['aciklama'] ?? '',
      kapakUrl: json['kapakUrl'] ?? '',
    );
  }
}
