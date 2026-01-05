// lib/my_posted_jobs_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:grama_sevai/job_details_page.dart';

class MyPostedJobsPage extends StatelessWidget {
  const MyPostedJobsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final neederId = FirebaseAuth.instance.currentUser?.uid;

    if (neederId == null) {
      // Handle user not being logged in
      return Scaffold(
        appBar: AppBar(title: const Text("My Posted Jobs")),
        body: const Center(child: Text("Please log in to see your jobs.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Posted Jobs'),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple.shade400, Colors.blue.shade300],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('posted_jobs')
            .where('postedById', isEqualTo: neederId)
            .orderBy('postedAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong.'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.folder_off_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'You have not posted any jobs yet.',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          final jobs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: jobs.length,
            itemBuilder: (context, index) {
              final jobDoc = jobs[index];
              final jobData = jobDoc.data() as Map<String, dynamic>;
              final status = jobData['status'] ?? 'open';

              // --- THIS IS THE NEW PART ---
              // Create a subtitle widget that changes based on the job status
              Widget subtitleWidget;
              if (status == 'in_progress') {
                final workerName = jobData['workerName'] ?? 'a worker';
                subtitleWidget = Text('Assigned to: $workerName');
              } else if (status == 'completed') {
                subtitleWidget = const Text('This job is completed.');
              } else {
                // If status is 'open' or anything else
                subtitleWidget = const Text('Waiting for a worker to accept.');
              }
              // --- END OF NEW PART ---

              return Card(
                elevation: 3.0,
                margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 6.0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  title: Text(
                    jobData['jobTitle'] ?? 'No Title',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  // --- USE THE NEW SUBTITLE WIDGET HERE ---
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: subtitleWidget,
                  ),
                  trailing: StatusChip(status: status),
                  onTap: () {
                    // Navigate to the same job details page
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => JobDetailsPage(jobId: jobDoc.id),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// --- HELPER WIDGET FOR THE STATUS CHIP ---
class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color chipColor;
    String chipText;

    switch (status) {
      case 'in_progress':
        chipColor = Colors.orange.shade700;
        chipText = 'In Progress';
        break;
      case 'completed':
        chipColor = Colors.green.shade700;
        chipText = 'Completed';
        break;
      default: // 'open'
        chipColor = Colors.blue.shade700;
        chipText = 'Open';
    }

    return Chip(
      label: Text(
        chipText,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      backgroundColor: chipColor,
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
    );
  }
}
