// lib/my_posted_jobs_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// STEP 1: IMPORT THE JOB DETAILS PAGE
import 'package:grama_sevai/job_details_page.dart'; // Make sure this path is correct

class MyPostedJobsPage extends StatelessWidget {
  const MyPostedJobsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final neederId = FirebaseAuth.instance.currentUser?.uid;

    if (neederId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Posted Jobs')),
        body: const Center(child: Text('Please log in to see your jobs.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Posted Jobs'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.purpleAccent],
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
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.folder_off_outlined, size: 80, color: Colors.grey),
                    SizedBox(height: 20),
                    Text(
                      'You have not posted any jobs yet.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }

          final jobs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12.0),
            itemCount: jobs.length,
            itemBuilder: (context, index) {
              final job = jobs[index]; // Get the document itself
              final jobData = job.data() as Map<String, dynamic>;
              // STEP 2: GET THE UNIQUE JOB ID
              final String jobId = job.id;
              final title = jobData['jobTitle'] ?? 'No Title';
              final status = jobData['status'] ?? 'unknown';
              final workerName = jobData['workerName'] as String?;

              // STEP 3: WRAP THE CARD WITH INKWELL
              return InkWell(
                onTap: () {
                  // STEP 4: NAVIGATE ON TAP
                  print('Tapped on job with ID: $jobId'); // For debugging
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => JobDetailsPage(jobId: jobId),
                    ),
                  );
                },
                child: Card(
                  elevation: 3.0,
                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        if (workerName != null && status == 'in_progress')
                          Text(
                            'Assigned to: $workerName',
                            style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w500),
                          ),
                      ],
                    ),
                    trailing: _buildStatusChip(status),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color chipColor;
    String chipText;

    switch (status) {
      case 'in_progress':
        chipColor = Colors.orange.shade300;
        chipText = 'In Progress';
        break;
      case 'completed':
        chipColor = Colors.green.shade300;
        chipText = 'Completed';
        break;
      case 'open':
      default:
        chipColor = Colors.blue.shade300;
        chipText = 'Open';
        break;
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
