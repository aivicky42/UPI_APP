import 'package:flutter/material.dart';

import 'features/home/home_page.dart';

class UpiPaymentLabApp extends StatelessWidget {
  const UpiPaymentLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UPI Payment Lab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF006B5A),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        cardTheme: const CardThemeData(margin: EdgeInsets.zero),
      ),
      home: const HomePage(),
    );
  }
}
