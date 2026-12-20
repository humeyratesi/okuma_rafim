import 'package:flutter/material.dart';

import 'screens/auth_screen.dart';
import 'services/theme_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ThemeService.instance.yukle();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeService.instance,
      builder: (context, child) {
        final koyuTema = ThemeService.instance.koyuTemaAktif;

        const vanilya = Color(0xFFF8F3EA);
        const adaCayi = Color(0xFFD9E2D3);
        const yulaf = Color(0xFFE9DCCB);
        const seftali = Color(0xFFE9CBAE);
        const kahve = Color(0xFF8B7968);

        const koyuArkaPlan = Color(0xFF292B27);
        const koyuKart = Color(0xFF3A3D36);
        const koyuYesil = Color(0xFF465347);
        const acikYazi = Color(0xFFF8F3EA);

        final acikTema = ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          colorScheme: ColorScheme.fromSeed(
            seedColor: adaCayi,
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: vanilya,

          appBarTheme: const AppBarTheme(
            backgroundColor: adaCayi,
            foregroundColor: kahve,
            surfaceTintColor: Colors.transparent,
            centerTitle: true,
            elevation: 0,
          ),

          cardTheme: const CardThemeData(color: yulaf, elevation: 2),

          inputDecorationTheme: const InputDecorationTheme(
            filled: true,
            fillColor: yulaf,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
              borderSide: BorderSide(color: kahve, width: 2),
            ),
          ),

          textSelectionTheme: const TextSelectionThemeData(
            cursorColor: kahve,
            selectionColor: Color(0x558B7968),
            selectionHandleColor: kahve,
          ),

          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: vanilya,
            selectedItemColor: kahve,
            unselectedItemColor: Color(0xFFB9A99A),
            type: BottomNavigationBarType.fixed,
            elevation: 8,
          ),

          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: seftali,
              foregroundColor: kahve,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        );

        final koyuTemaData = ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: adaCayi,
            brightness: Brightness.dark,
            surface: koyuArkaPlan,
          ),
          scaffoldBackgroundColor: koyuArkaPlan,

          appBarTheme: const AppBarTheme(
            backgroundColor: koyuYesil,
            foregroundColor: acikYazi,
            surfaceTintColor: Colors.transparent,
            centerTitle: true,
            elevation: 0,
          ),

          cardTheme: const CardThemeData(color: koyuKart, elevation: 2),

          inputDecorationTheme: const InputDecorationTheme(
            filled: true,
            fillColor: koyuKart,
            labelStyle: TextStyle(color: acikYazi),
            hintStyle: TextStyle(color: Color(0xFFBDBDBD)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
              borderSide: BorderSide(color: adaCayi, width: 2),
            ),
          ),

          textSelectionTheme: const TextSelectionThemeData(
            cursorColor: adaCayi,
            selectionColor: Color(0x55D9E2D3),
            selectionHandleColor: adaCayi,
          ),

          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: koyuArkaPlan,
            selectedItemColor: adaCayi,
            unselectedItemColor: Color(0xFFBDBDBD),
            type: BottomNavigationBarType.fixed,
            elevation: 8,
          ),

          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: adaCayi,
              foregroundColor: koyuYesil,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        );

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Okuma Rafım',
          themeMode: koyuTema ? ThemeMode.dark : ThemeMode.light,
          theme: acikTema,
          darkTheme: koyuTemaData,
          home: const AuthScreen(),
        );
      },
    );
  }
}
