import 'package:flutter/material.dart';
import 'cores.dart';
import 'screens/auth_screen.dart';

void main() => runApp(const OrbitaApp());

class OrbitaApp extends StatelessWidget {
  const OrbitaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Órbita',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Cores.fundo,
        colorScheme: const ColorScheme.dark(
          primary: Cores.rosa,
          secondary: Cores.ciano,
        ),
      ),
      home: const AuthScreen(),
    );
  }
}
