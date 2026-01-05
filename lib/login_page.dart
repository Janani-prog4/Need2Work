// lib/login_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';import 'package:grama_sevai/home_page.dart';
import 'package:grama_sevai/signup_page.dart';

class LoginPage extends StatefulWidget {
  LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _loginController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _signInAndNavigate() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    String loginInput = _loginController.text.trim();
    String password = _passwordController.text.trim();
    String emailToSignIn = '';

    try {
      // இப்போதைக்கு பழைய லாஜிக் அப்படியே இருக்கட்டும்,
      // ஆனால் UI-ல் Email மட்டும் கேட்பதால் யூசர் Email தான் டைப் பண்ணுவாங்க.
      bool isEmail = loginInput.contains('@');

      if (isEmail) {
        emailToSignIn = loginInput;
      } else {
        // ஒருவேளை யாராவது ஃபோன் நம்பர் போட்டாலும் எரர் வராம இருக்க இந்த லாஜிக் இருக்கட்டும்.
        final querySnapshot = await FirebaseFirestore.instance
            .collection('users')
            .where('phoneNumber', isEqualTo: loginInput)
            .limit(1)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          emailToSignIn = querySnapshot.docs.first.data()['email'] as String;
        } else {
          throw FirebaseAuthException(code: 'user-not-found');
        }
      }

      final userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailToSignIn,
        password: password,
      );

      if (userCredential.user != null) {
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => const HomePage(),
            ),
                (Route<dynamic> route) => false,
          );
        }
      }
    } on FirebaseAuthException {
      if (mounted) {
        setState(() => _errorMessage = 'Incorrect credentials or user not found.');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple.shade400, Colors.blue.shade300],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30.0),
              child: Container(
                padding: const EdgeInsets.all(30.0),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset('assets/img.png', width: 80, height: 80),
                    const SizedBox(height: 10),
                    const Text('Welcome Back', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                    const SizedBox(height: 30),

                    // <<<--- INGA MAATHRAM PANNIRUKKEN (Email Mattum) --->>>
                    TextField(
                      controller: _loginController,
                      decoration: InputDecoration(
                        labelText: 'Email', // "Email" என்று மாற்றியாச்சு
                        prefixIcon: Icon(Icons.email_outlined, color: Colors.deepPurple.shade300), // Icon-ையும் Email Icon-ஆக மாற்றியாச்சு
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const SizedBox(height: 20),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: Icon(Icons.lock_outline, color: Colors.deepPurple.shade300),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_errorMessage != null)
                      Text(_errorMessage!, style: const TextStyle(color: Colors.redAccent, fontSize: 14)),
                    const SizedBox(height: 20),
                    if (_isLoading)
                      const CircularProgressIndicator()
                    else
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _signInAndNavigate,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Sign In', style: TextStyle(fontSize: 18, color: Colors.white)),
                        ),
                      ),
                    const SizedBox(height: 20),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text("Don't have an account?"),
                        TextButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => SignupPage())),
                          child: const Text('Sign Up', style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
