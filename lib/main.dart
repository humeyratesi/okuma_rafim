import 'package:flutter/material.dart';

import 'screens/auth_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Okuma Rafım',

      theme: ThemeData(
        useMaterial3: true,

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD9E2D3), // Adaçayı
          brightness: Brightness.light,
        ),

        scaffoldBackgroundColor: const Color(0xFFF8F3EA), // Vanilya

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFD9E2D3), // Adaçayı
          foregroundColor: Color(0xFF8B7968), // Sütlü kahve
          centerTitle: true,
        ),

        cardTheme: const CardThemeData(
          color: Color(0xFFE9DCCB), // Yulaf
          elevation: 2,
        ),

        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFFE9DCCB), // Yulaf
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
            borderSide: BorderSide.none,
          ),
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE9CBAE), // Şeftali
            foregroundColor: const Color(0xFF8B7968), // Sütlü kahve
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),

      home: const AuthScreen(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),

      body: Center(
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Okuma Rafım’a hoş geldin',
                  style: TextStyle(
                    color: Color(0xFF8B7968), // Sütlü kahve
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),

                const Text(
                  'Sayaç:',
                  style: TextStyle(color: Color(0xFF8B7968), fontSize: 16),
                ),

                const SizedBox(height: 8),

                Text(
                  '$_counter',
                  style: const TextStyle(
                    color: Color(0xFF8B7968),
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: _incrementCounter,
                  child: const Text('Sayacı artır'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
