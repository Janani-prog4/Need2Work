// lib/profile_setup_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileSetupPage extends StatefulWidget {
  // === THIS IS THE FIX ===
  // It now accepts the user, name, and email from the signup page.
  final User user;
  final String name;
  final String email;

  const ProfileSetupPage({
    super.key,
    required this.user,
    required this.name,
    required this.email,
  });

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedRole; // To hold the selected role
  final List<String> _roles = ['needer', 'workers']; // The available roles

  Future<void> _completeSetup() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedRole == null) {
        // Show an error if no role is selected
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a role.')),
        );
        return;
      }

      try {
        // Save the user's data to Firestore
        await FirebaseFirestore.instance.collection('users').doc(widget.user.uid).set({
          'uid': widget.user.uid,
          'name': widget.name,
          'email': widget.email,
          'role': _selectedRole,
          'createdAt': FieldValue.serverTimestamp(),
          // Add other fields as null initially, to be filled later
          'phoneNumber': null,
          'location': null,
          'skill': null,
          'experience': null,
          'daily_pay': null,
        });

        // After saving, AuthGate will automatically handle navigation,
        // so we don't need to navigate from here.
        // The StreamBuilder in AuthGate will see the new user and redirect.

      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save profile: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Your Profile'),
        automaticallyImplyLeading: false, // Prevents user from going back
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'One Last Step!',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Are you here to find work or to hire?',
                  style: TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                // Role selection dropdown
                DropdownButtonFormField<String>(
                  value: _selectedRole,
                  decoration: const InputDecoration(
                    labelText: 'Select your role',
                    border: OutlineInputBorder(),
                  ),
                  items: _roles.map((String role) {
                    return DropdownMenuItem<String>(
                      value: role,
                      // Capitalize first letter for display
                      child: Text(role[0].toUpperCase() + role.substring(1)),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      _selectedRole = newValue;
                    });
                  },
                  validator: (value) => value == null ? 'Please select a role' : null,
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _completeSetup,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Complete Setup'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
