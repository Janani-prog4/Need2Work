// lib/splash_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
// import 'package:grama_sevai/auth_gate.dart'; // AuthGate தேவையில்லை என்றால் இதை கமெண்ட் செய்யலாம்
import 'package:grama_sevai/login_page.dart'; // Login Page-ஐ இம்போர்ட் செய்யவும்

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        // மாற்றம்: AuthGate() க்கு பதில் LoginPage() க்கு செல்கிறது
        // இது மொழித் தேர்வு பக்கத்தை (Language Page) பைபாஸ் செய்யும்.
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => LoginPage(),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ==========================================================
            //       YOUR CUSTOM IMAGE
            // ==========================================================
            Image.asset(
              'assets/img.png', // The path to your image
              width: 150,       // You can adjust the size
              height: 150,      // You can adjust the size
            ),
            const SizedBox(height: 20),
            const Text( // Added const for better performance
              'Need2Work',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
