// lib/profile_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:grama_sevai/login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<DocumentSnapshot<Map<String, dynamic>>> _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = _fetchUserData();
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> _fetchUserData() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Future.error('No user logged in.');
    }
    return FirebaseFirestore.instance.collection('users').doc(user.uid).get();
  }

  void _signOut() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        // <<<--- INTHA EDATHULA IRUNTHA 'CONST' REMOVE PANNAPATTATHU ---<<<
        MaterialPageRoute(builder: (context) => LoginPage()), // 'const' eduthachu
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        future: _userFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data?.data() == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Could not load profile data.'),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => setState(() {
                      _userFuture = _fetchUserData();
                    }),
                    child: const Text('Try Again'),
                  )
                ],
              ),
            );
          }
          final userData = snapshot.data!.data()!;
          return _buildProfileContent(userData);
        },
      ),
    );
  }

  Widget _buildProfileContent(Map<String, dynamic> userData) {
    final name = userData['name'] ?? 'No Name';
    final email = userData['email'] ?? 'No Email';
    final role = userData['role'] ?? 'needer';
    final phoneNumber = userData['phoneNumber'] ?? 'Not specified';
    final location = userData['location'] ?? 'Not specified';
    final photoUrl = userData['photoUrl'] ?? '';

    final skill = userData['skill'] ?? 'Not specified';
    final experience = userData['experience'] ?? 0;
    final dailyPay = userData['daily_pay'] ?? 0;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.deepPurple.shade300, Colors.blue.shade200],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          AppBar(
            title: const Text('My Profile'),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
          ),
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white70,
            backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
            child: photoUrl.isEmpty
                ? Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: const TextStyle(fontSize: 48, color: Colors.deepPurple),
            )
                : null,
          ),
          const SizedBox(height: 10),
          Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          Text(email, style: const TextStyle(fontSize: 16, color: Colors.white70)),
          const SizedBox(height: 30),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 30.0),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Table(
                      columnWidths: const {
                        0: IntrinsicColumnWidth(),
                        1: FixedColumnWidth(20.0),
                        2: FlexColumnWidth(),
                      },
                      children: [
                        _buildInfoTableRow(Icons.phone_outlined, 'Contact', phoneNumber),
                        _buildInfoTableRow(Icons.location_on_outlined, 'Location', location),
                        if (role == 'worker') ...[
                          _buildInfoTableRow(Icons.build_outlined, 'Skill', skill),
                          _buildInfoTableRow(Icons.work_history_outlined, 'Experience', '$experience years'),
                          _buildInfoTableRow(Icons.currency_rupee_outlined, 'Daily Pay', '₹$dailyPay'),
                        ],
                      ],
                    ),
                    const SizedBox(height: 40),
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: _signOut,
                        icon: const Icon(Icons.logout),
                        label: const Text('Sign Out'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                          textStyle: const TextStyle(fontSize: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  TableRow _buildInfoTableRow(IconData icon, String title, String subtitle) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Icon(icon, color: Colors.deepPurple, size: 24),
        ),
        const SizedBox(),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
