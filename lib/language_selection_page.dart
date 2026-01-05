// lib/language_selection_page.dart

import 'package:flutter/material.dart';
import 'package:grama_sevai/login_page.dart';

class LanguageSelectionPage extends StatelessWidget {
  const LanguageSelectionPage({super.key});

  void _navigateToLogin(BuildContext context) {
    // When a language is selected, we navigate to the LoginPage.
    // In a real app, you would save the selected language preference here.
    Navigator.of(context).pushReplacement(
      // <<<--- INGA IRUNTHA 'CONST' REMOVE PANNAPATTATHU ---<<<
      MaterialPageRoute(builder: (context) => LoginPage()), // const eduthachu
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Your app logo, just like on the splash screen
              Image.asset('assets/img.png', height: 100),
              const SizedBox(height: 20),
              const Text(
                'Select Your Language\nமொழிనిத் தேர்ந்தெடுக்கவும்',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 50),

              // English Button
              ElevatedButton(
                onPressed: () {
                  print("English selected");
                  _navigateToLogin(context);
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                child: const Text('English'),
              ),
              const SizedBox(height: 20),

              // Tamil Button
              ElevatedButton(
                onPressed: () {
                  print("Tamil selected");
                  _navigateToLogin(context);
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                child: const Text('தமிழ் (Tamil)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
