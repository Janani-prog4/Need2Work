// lib/worker_registration_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:grama_sevai/home_page.dart';
import 'package:grama_sevai/image_helper.dart';

class WorkerRegistrationPage extends StatefulWidget {
  const WorkerRegistrationPage({super.key});

  @override
  State<WorkerRegistrationPage> createState() => _WorkerRegistrationPageState();
}

class _WorkerRegistrationPageState extends State<WorkerRegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _experienceController = TextEditingController();
  final _dailyPayController = TextEditingController();
  final _locationController = TextEditingController();

  String? _selectedSkill;
  List<String> _skills = [];
  bool _isLoading = true;
  String? _errorMessage;

  File? _profileImage;

  @override
  void initState() {
    super.initState();
    _fetchSkills();
  }

  Future<void> _fetchSkills() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('categories').get();
      if (mounted) {
        setState(() {
          _skills = snapshot.docs.map((doc) => doc['name'] as String).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError('Failed to load skills: $e');
      }
    }
  }

  void _showError(String message) {
    setState(() => _errorMessage = message);
  }

  Future<void> _pickProfileImage() async {
    final imageFile = await pickImage(context);
    if (imageFile != null) {
      setState(() => _profileImage = imageFile);
    }
  }

  Future<void> _saveWorkerDetails() async {
    if (!_formKey.currentState!.validate()) return;

    // <<< CHANGE 1: REMOVED THE REQUIRED IMAGE CHECK.
    // if (_profileImage == null) {
    //   _showError('Please upload a profile picture.');
    //   return;
    // }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);
    _errorMessage = null;

    try {
      String imageUrl = ''; // Default to an empty string

      // <<< CHANGE 2: ONLY UPLOAD IF AN IMAGE WAS SELECTED.
      if (_profileImage != null) {
        // 1. Upload Image to Firebase Storage
        final storageRef = FirebaseStorage.instance.ref().child('profile_images').child('${user.uid}.jpg');
        await storageRef.putFile(_profileImage!);
        imageUrl = await storageRef.getDownloadURL();
      }

      // 2. Update user's display name and photo URL in Firebase Auth
      await user.updateDisplayName(_nameController.text.trim());
      // Only update the photo URL if a new one was uploaded
      if (imageUrl.isNotEmpty) {
        await user.updatePhotoURL(imageUrl);
      }

      // 3. Save all data to Firestore
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'name': _nameController.text.trim(),
        'phoneNumber': _phoneController.text.trim(),
        'skill': _selectedSkill,
        'experience': int.tryParse(_experienceController.text) ?? 0,
        'daily_pay': int.tryParse(_dailyPayController.text) ?? 0,
        'location': _locationController.text.trim(),
        'role': 'worker',
        'email': user.email,
        'photoUrl': imageUrl, // <<< CHANGE 3: SAVES THE URL OR AN EMPTY STRING.
      }, SetOptions(merge: true));

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const HomePage()),
              (route) => false,
        );
      }
    } catch (e) {
      _showError('Failed to save details: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple.shade400, Colors.blue.shade300],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: _isLoading && _skills.isEmpty
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 50.0),
            child: Container(
              padding: const EdgeInsets.all(30.0),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5)),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Complete Your Profile', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                    const SizedBox(height: 10),
                    const Text('Profile photo is optional', style: TextStyle(fontSize: 14, color: Colors.grey)), // Added a small helper text
                    const SizedBox(height: 10),

                    GestureDetector(
                      onTap: _pickProfileImage,
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.deepPurple.shade50,
                        backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                        child: _profileImage == null
                            ? Icon(Icons.camera_alt_outlined, size: 40, color: Colors.deepPurple.shade200)
                            : null,
                      ),
                    ),
                    const SizedBox(height: 20),

                    _buildTextField(_nameController, 'Full Name', Icons.person_outline, validator: (v) => v!.isEmpty ? 'Enter your name' : null),
                    const SizedBox(height: 16),
                    _buildTextField(_phoneController, 'Phone Number', Icons.phone_outlined, keyboardType: TextInputType.phone, validator: (v) => v!.isEmpty ? 'Enter phone number' : null),
                    const SizedBox(height: 16),
                    _buildSkillDropdown(),
                    const SizedBox(height: 16),
                    _buildTextField(_experienceController, 'Years of Experience', Icons.work_history_outlined, keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Enter experience' : null),
                    const SizedBox(height: 16),
                    _buildTextField(_dailyPayController, 'Expected Daily Pay (₹)', Icons.currency_rupee, keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Enter expected pay' : null),
                    const SizedBox(height: 16),
                    _buildTextField(_locationController, 'Your Location (City, Area)', Icons.location_on_outlined, validator: (v) => v!.isEmpty ? 'Please enter your location' : null),

                    if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(_errorMessage!, style: const TextStyle(color: Colors.redAccent, fontSize: 14), textAlign: TextAlign.center),
                      ),
                    const SizedBox(height: 20),

                    if (_isLoading)
                      const CircularProgressIndicator()
                    else
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _saveWorkerDetails,
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          child: const Text('Save and Continue', style: TextStyle(fontSize: 18, color: Colors.white)),
                        ),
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

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {TextInputType? keyboardType, String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.deepPurple.shade300),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      keyboardType: keyboardType,
      validator: validator,
    );
  }

  Widget _buildSkillDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedSkill,
      decoration: InputDecoration(
        labelText: 'Primary Skill',
        prefixIcon: Icon(Icons.build_outlined, color: Colors.deepPurple.shade300),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: _skills.map((String skill) => DropdownMenuItem(value: skill, child: Text(skill))).toList(),
      onChanged: (newValue) => setState(() => _selectedSkill = newValue),
      validator: (value) => value == null ? 'Please select a skill' : null,
    );
  }
}
