// lib/auth_gate.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:grama_sevai/home_page.dart'; // <<<--- MAKE SURE THIS IS POINTING TO home_page.dart
import 'package:grama_sevai/language_selection_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          // User is not signed in, show language selection
          return const LanguageSelectionPage();
        }
        // User is signed in, show the unified HomePage
        return const HomePage(); // <<<--- THIS IS THE CORRECT DESTINATION
      },
    );
  }
}
