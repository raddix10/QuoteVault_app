import 'package:flutter/material.dart';
import 'package:quotevault_app/Pages/AuthGate.dart';
import 'package:quotevault_app/Pages/FavoritePage.dart';
import 'package:quotevault_app/Pages/LoginPage.dart';
import 'package:quotevault_app/Pages/ProfilePage.dart';
import 'package:quotevault_app/Pages/SignUpPage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  await Supabase.initialize(
    url: 'https://jszxocgjlkpiverrlpbx.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpzenhvY2dqbGtwaXZlcnJscGJ4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg0NzE4MTcsImV4cCI6MjA4NDA0NzgxN30.CsM8jE9jwqILgdHPDJugWksim4oSEJofucGS5u3y9GQ',
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      routes: {
        '/signup': (context) => const SignUpScreen(),
        '/login': (context) => const LoginScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/fav': (context) => const FavoritesScreen(),
      },
      home: const AuthGate(),
    );
  }
}



