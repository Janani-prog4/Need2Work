// lib/updates_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
// --- PUTHU PAGE-A IMPORT PANNANUM ---
import 'package:grama_sevai/application_details_page.dart';

class UpdatesPage extends StatefulWidget {
  final Map<String, dynamic> userData;
  const UpdatesPage({super.key, required this.userData});

  @override
  State<UpdatesPage> createState() => _UpdatesPageState();
}

class _UpdatesPageState extends State<UpdatesPage> {
  @override
  Widget build(BuildContext context) {
    final String role = widget.userData['role'] ?? 'needer';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Updates & Notifications'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue, Colors.lightBlueAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: role == 'needer'
          ? _buildNeederUpdatesView()
          : _buildWorkerUpdatesView(),
    );
  }

  Widget _buildNeederUpdatesView() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Center(child: Text("Please log in."));

    final Stream<QuerySnapshot> applicationsStream = FirebaseFirestore.instance
        .collection('job_applications')
        .where('neederId', isEqualTo: user.uid)
        .where('status', isEqualTo: 'applied')
        .orderBy('timestamp', descending: true)
        .snapshots();

    return StreamBuilder<QuerySnapshot>(
      stream: applicationsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyView(
            icon: Icons.notifications_off_outlined,
            message: "You have no new applications for your jobs.",
          );
        }

        final applications = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(12.0),
          itemCount: applications.length,
          itemBuilder: (context, index) {
            final applicationDoc = applications[index];
            final appData = applicationDoc.data() as Map<String, dynamic>;
            final workerName = appData['workerName'] ?? 'A worker';
            final jobTitle = appData['jobTitle'] ?? 'your job';
            final timestamp = (appData['timestamp'] as Timestamp).toDate();

            return Card(
              elevation: 2.0,
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.person_add_alt_1, color: Colors.white),
                ),
                title: Text.rich(
                  TextSpan(
                    style: const TextStyle(fontSize: 16, color: Colors.black87),
                    children: [
                      TextSpan(text: workerName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      TextSpan(text: ' has applied for "$jobTitle".'),
                    ],
                  ),
                ),
                subtitle: Text(
                  DateFormat.yMMMd().add_jm().format(timestamp),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                trailing: const Icon(Icons.chevron_right),
                // <<<--- INTHA ONTAP-LA THAAN LOGIC EZHUTHANUM ---<<<
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ApplicationDetailsPage(applicationId: applicationDoc.id),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  // Worker-ku aana logic-la entha maathramum illa
  Widget _buildWorkerUpdatesView() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Center(child: Text("Please log in."));

    final Stream<QuerySnapshot> applicationsStream = FirebaseFirestore.instance
        .collection('job_applications')
        .where('workerId', isEqualTo: user.uid)
        .where('status', whereIn: ['accepted', 'rejected'])
        .orderBy('timestamp', descending: true)
        .snapshots();

    return StreamBuilder<QuerySnapshot>(
      stream: applicationsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyView(
            icon: Icons.notifications_off_outlined,
            message: "You have no new job updates right now.",
          );
        }

        final applications = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(12.0),
          itemCount: applications.length,
          itemBuilder: (context, index) {
            final appData = applications[index].data() as Map<String, dynamic>;
            final jobTitle = appData['jobTitle'] ?? 'your job';
            final status = appData['status'] ?? 'updated';
            final timestamp = (appData['timestamp'] as Timestamp).toDate();
            bool isAccepted = status == 'accepted';

            return Card(
              elevation: 2.0,
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: isAccepted ? Colors.green : Colors.red,
                  child: Icon(isAccepted ? Icons.check_circle_outline : Icons.highlight_off, color: Colors.white),
                ),
                title: Text.rich(
                  TextSpan(
                    style: const TextStyle(fontSize: 16, color: Colors.black87),
                    children: [
                      const TextSpan(text: 'Your application for "'),
                      TextSpan(text: jobTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
                      TextSpan(text: '" has been ${isAccepted ? "accepted" : "rejected"}.'),
                    ],
                  ),
                ),
                subtitle: Text(
                  DateFormat.yMMMd().add_jm().format(timestamp),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                onTap: () {
                  // TODO: Antha job details page-ku pora logic
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyView({required IconData icon, required String message}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: Colors.grey),
            const SizedBox(height: 20),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
