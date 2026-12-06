import 'package:flutter/material.dart';

import 'navigation/app_layout.dart';
import 'navigation/app_nav.dart';

void main() {
  runApp(const HirePathApp());
}

class HirePathApp extends StatelessWidget {
  const HirePathApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HirePath',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Cairo',
      ),
      // نفس العرض لكل الصفحات على الموبايل والكمبيوتر
      builder: (context, child) => AppFrame(child: child ?? const SizedBox.shrink()),
      home: const WelcomeGate(),
    );
  }
}
