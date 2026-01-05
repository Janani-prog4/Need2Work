// lib/home_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:grama_sevai/job_feed_page.dart';
import 'package:grama_sevai/post_job_page.dart';
import 'package:grama_sevai/workers_list_page.dart';
import 'package:grama_sevai/my_posted_jobs_page.dart';
import 'package:grama_sevai/my_active_jobs_page.dart';
import 'package:grama_sevai/main_page.dart';

// This widget loads user data and passes it to the MainPage
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const ThemedErrorScreen(message: "User not logged in.");
    }

    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const ThemedLoadingScreen();
        }

        if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
          return const ThemedErrorScreen(message: 'Could not load user data.');
        }

        final userData = snapshot.data!.data()!;
        // Ippo MainPage-ku anupurom
        return MainPage(userData: userData);
      },
    );
  }
}

// This is the main UI for the Home Screen (the first tab in MainPage)
class UnifiedHomeScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const UnifiedHomeScreen({super.key, required this.userData});

  @override
  State<UnifiedHomeScreen> createState() => _UnifiedHomeScreenState();
}

class _UnifiedHomeScreenState extends State<UnifiedHomeScreen> {
  late Future<List<QueryDocumentSnapshot>> _categoriesFuture;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = _fetchCategories();
  }

  Future<List<QueryDocumentSnapshot>> _fetchCategories() async {
    final snapshot = await FirebaseFirestore.instance.collection('categories').orderBy('name').get();
    return snapshot.docs;
  }

  IconData _getIconForCategory(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'plumber': return Icons.plumbing;
      case 'electrician': return Icons.electrical_services;
      case 'tailor': return Icons.content_cut;
      case 'driver': return Icons.drive_eta;
      case 'painter': return Icons.format_paint;
      case 'carpenter': return Icons.handyman;
      case 'mechanic': return Icons.build;
      case 'cleaning': return Icons.cleaning_services;
      case 'welder': return Icons.engineering;
      case 'farming': return Icons.agriculture_outlined;
      case 'household': return Icons.home_work_outlined;
      case 'mason': return Icons.foundation_outlined;
      case 'others': return Icons.more_horiz;
      default: return Icons.work;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String role = widget.userData['role'] ?? 'needer';
    final String name = widget.userData['name'] ?? 'User';

    return Scaffold(
      backgroundColor: Colors.grey[100],
      // No AppBar here, it's handled by MainPage if needed
      body: Stack(
        children: [
          // Background Gradient
          Container(
            height: 180,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.deepPurple.shade400, Colors.blue.shade300],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Welcome Text on top
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 20.0, 16.0, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, ${name.split(' ').first}!',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white, height: 1.2),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    role == 'worker'
                        ? 'Find new jobs or view your active ones.'
                        : 'Find skilled workers near you.',
                    style: const TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
          // Scrollable Content area
          Padding(
            padding: const EdgeInsets.only(top: 130.0),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: role == 'worker' ? _buildWorkerButtons() : _buildNeederButtons(),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Browse by category',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 16),
                        Expanded(child: _buildCategoryGrid()),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: role == 'needer'
          ? FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (context) => const PostJobPage()));
        },
        backgroundColor: Colors.deepPurple,
        icon: const Icon(Icons.add),
        label: const Text('Post Job'),
      )
          : null,
    );
  }

  // =======================================================================
  // <<<--- INTHA HELPER WIDGETS-ODA COMPLETE CODE INGEYE IRUKKU ---<<<
  // =======================================================================

  Widget _buildCategoryGrid() {
    return FutureBuilder<List<QueryDocumentSnapshot>>(
      future: _categoriesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text('Could not load categories.'));
        }
        final categories = snapshot.data!;
        return GridView.builder(
          padding: const EdgeInsets.only(bottom: 24), // Add padding at the bottom
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.95,
          ),
          itemCount: categories.length + 1,
          itemBuilder: (context, index) {
            if (index == categories.length) {
              return _buildCategoryCard('Others');
            }
            final category = categories[index].data() as Map<String, dynamic>;
            final categoryName = category['name'] ?? 'Unnamed';
            return _buildCategoryCard(categoryName);
          },
        );
      },
    );
  }

  Widget _buildNeederButtons() {
    return OutlinedButton.icon(
      icon: const Icon(Icons.history_edu_outlined, color: Colors.deepPurple),
      label: const Text('My Posted Jobs'),
      onPressed: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const MyPostedJobsPage()));
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.deepPurple,
        backgroundColor: Colors.white,
        side: BorderSide(color: Colors.deepPurple.shade100),
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildWorkerButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (context) => const JobFeedPage()));
            },
            icon: const Icon(Icons.search),
            label: const Text('Find Jobs'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.assignment_turned_in_outlined),
            label: const Text('My Jobs'),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const MyActiveJobsPage()));
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.green.shade700,
              backgroundColor: Colors.white,
              side: BorderSide(color: Colors.green.shade300),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryCard(String categoryName) {
    return Card(
      elevation: 1.0,
      shadowColor: Colors.black.withOpacity(0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (context) => WorkersListPage(category: categoryName)));
        },
        borderRadius: BorderRadius.circular(15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_getIconForCategory(categoryName), size: 36, color: Colors.deepPurple),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: Text(
                categoryName,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// <<<--- INTHA HELPER WIDGETS-ODA COMPLETE CODE INGEYE IRUKKU ---<<<
// =========================================================================

class ThemedLoadingScreen extends StatelessWidget {
  const ThemedLoadingScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple.shade400, Colors.blue.shade300],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      ),
    );
  }
}

class ThemedErrorScreen extends StatelessWidget {
  final String message;
  const ThemedErrorScreen({super.key, required this.message});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.red.shade400, Colors.orange.shade300],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 50),
                const SizedBox(height: 16),
                Text(
                  message,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
