import 'package:flutter/material.dart';

import 'screens/directorio.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Citas médicas',
      debugShowCheckedModeBanner: false,
      home: const Directorio(),
    );
  }
}
