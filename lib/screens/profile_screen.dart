import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/raf_service.dart';
import '../services/theme_service.dart';
import 'auth_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _cikisOnayi(BuildContext context) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Çıkış Yap'),
          content: const Text('Hesabından çıkış yapmak istediğine emin misin?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Vazgeç'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Çıkış Yap'),
            ),
          ],
        );
      },
    );

    if (onay != true || !context.mounted) return;

    await AuthService.instance.cikisYap();

    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const AuthScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final theme = Theme.of(context);
    final koyuTema = theme.brightness == Brightness.dark;

    final arkaPlanKart = koyuTema
        ? const Color(0xFF3A3D36)
        : const Color(0xFFF2E5D8);

    final adaCayi = koyuTema
        ? const Color(0xFF465347)
        : const Color(0xFFD9E2D3);

    final yaziRengi = koyuTema
        ? const Color(0xFFF8F3EA)
        : const Color(0xFF8B7968);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: adaCayi,
        surfaceTintColor: Colors.transparent,
        foregroundColor: yaziRengi,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: const Text(
          'Profilim',
          style: TextStyle(fontFamily: 'Georgia', fontWeight: FontWeight.bold),
        ),
      ),
      body: user == null
          ? const Center(child: Text('Kullanıcı bilgileri bulunamadı.'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // KULLANICI BİLGİLERİ
                  Card(
                    color: arkaPlanKart,
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 42,
                            backgroundColor: adaCayi,
                            child: Icon(
                              Icons.person_rounded,
                              size: 48,
                              color: yaziRengi,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            user.name,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: yaziRengi,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            user.email,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: yaziRengi,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: adaCayi,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Öğrenci No: 25370601032',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: yaziRengi,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Aylık okuma hedefi: ${user.readingGoal}',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: yaziRengi,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // OKUNAN KİTAP SAYISI
                  Text(
                    'Okuma İstatistiklerim',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  AnimatedBuilder(
                    animation: RafService.instance,
                    builder: (context, child) {
                      final okunanSayisi =
                          RafService.instance.okunanKitapSayisi;

                      return Card(
                        color: arkaPlanKart,
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(22),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: adaCayi,
                                child: Icon(
                                  Icons.menu_book_rounded,
                                  size: 30,
                                  color: yaziRengi,
                                ),
                              ),
                              const SizedBox(width: 18),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Toplam okunan kitap',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(color: yaziRengi),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      '$okunanSayisi kitap',
                                      style: theme.textTheme.headlineSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: yaziRengi,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 22),

                  // TEMA AYARI
                  Text(
                    'Uygulama Ayarları',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  AnimatedBuilder(
                    animation: ThemeService.instance,
                    builder: (context, child) {
                      return Card(
                        color: arkaPlanKart,
                        elevation: 2,
                        child: SwitchListTile(
                          value: ThemeService.instance.koyuTemaAktif,
                          onChanged: (value) {
                            ThemeService.instance.temaDegistir(value);
                          },
                          secondary: Icon(
                            Icons.dark_mode_outlined,
                            color: yaziRengi,
                          ),
                          title: Text(
                            'Koyu Tema',
                            style: TextStyle(color: yaziRengi),
                          ),
                          subtitle: Text(
                            'Uygulamanın görünümünü değiştir',
                            style: TextStyle(color: yaziRengi),
                          ),
                          activeThumbColor: adaCayi,
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 22),

                  // ÇIKIŞ
                  Card(
                    color: arkaPlanKart,
                    elevation: 2,
                    child: ListTile(
                      leading: const Icon(
                        Icons.logout_rounded,
                        color: Colors.redAccent,
                      ),
                      title: const Text('Çıkış Yap'),
                      subtitle: const Text('Hesabından güvenli şekilde çık'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => _cikisOnayi(context),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Center(
                    child: Text(
                      '© 2026 Okuma Rafım',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
