import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/raf_service.dart';
import 'discover_screen.dart';
import 'shelf_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int seciliIndex = 0;
  bool _kitaplikYukleniyor = true;

  late final List<Widget> ekranlar = [
    DiscoverScreen(
      onProfileTap: () {
        setState(() => seciliIndex = 2);
      },
    ),
    const ShelfScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _aktifKullanicininKitapliginiYukle();
  }

  Future<void> _aktifKullanicininKitapliginiYukle() async {
    final user = AuthService.instance.currentUser;

    if (user == null) {
      if (mounted) {
        setState(() => _kitaplikYukleniyor = false);
      }
      return;
    }

    await RafService.instance.kullaniciDegistir(user.id);

    if (mounted) {
      setState(() => _kitaplikYukleniyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final koyuTema = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: _kitaplikYukleniyor
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF8B7968)),
            )
          : IndexedStack(index: seciliIndex, children: ekranlar),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: seciliIndex,
        onTap: (index) {
          setState(() {
            seciliIndex = index;
          });
        },
        backgroundColor: koyuTema
            ? const Color(0xFF292B27)
            : const Color(0xFFF8F3EA),
        selectedItemColor: koyuTema
            ? const Color(0xFFD9E2D3)
            : const Color(0xFF8B7968),
        unselectedItemColor: koyuTema
            ? const Color(0xFFBDBDBD)
            : const Color(0xFFB9A99A),
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore),
            label: 'Keşfet',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.library_books_outlined),
            activeIcon: Icon(Icons.library_books),
            label: 'Rafım',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
