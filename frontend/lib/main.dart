import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/video_provider.dart'; // N'oublie pas d'importer ton VideoProvider
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 1. On déclare l'AuthProvider
        ChangeNotifierProvider(create: (_) => AuthProvider()),

        // 2. On injecte le VideoProvider qui manquait à l'appel !
        ChangeNotifierProvider(create: (_) => VideoProvider()),
      ],
      child: MaterialApp(
        title: 'KɛnɛyaRDV',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(primarySwatch: Colors.blue),
        home:
            const HomeScreen(), // Désormais, HomeScreen y aura accès sans erreur
      ),
    );
  }
}
