// lib/my_active_jobs_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:grama_sevai/job_details_page.dart';

// --- JOB CARD-A INGA KONDU VARROM ---
// Note: Intha JobCard-a oru thani file-la pottu, rendu page-layum import panrathu innum best practice.
// Aana ippothaikku, ithu easy-a irukkum.
class JobCard extends StatelessWidget {
  final Map<String, dynamic> jobData;
  final String jobId;

  const JobCard({
    super.key,
    required this.jobData,
    required this.jobId,
  });

  @override
  Widget build(BuildContext context) {
    final title = jobData['jobTitle'] ?? 'No Title';
    final location = jobData['location'] ?? 'Not Specified';
    final budgetValue = jobData['budget'];
    final budget = (budgetValue != null && budgetValue.toString().isNotEmpty)
        ? '₹${budgetValue.toString()}'
        : 'Not specified';
    final postedByName = jobData['postedByName'] ?? 'A User';
    final status = jobData['status'] ?? 'Unknown';

    Color statusColor;
    switch (status) {
      case 'active':
        statusColor = Colors.green;
        break;
      case 'completed':
        statusColor = Colors.blue;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Card(
      elevation: 4.0,
      shadowColor: Colors.deepPurple.withOpacity(0.1),
      margin: const EdgeInsets.only(bottom: 16.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => JobDetailsPage(jobId: jobId)),
          );
        },
        borderRadius: BorderRadius.circular(15.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Posted by: $postedByName',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              _buildInfoRow(
                icon: Icons.location_on_outlined,
                text: location,
              ),
              const SizedBox(height: 8),
              _buildInfoRow(
                icon: Icons.currency_rupee,
                text: "Budget: $budget",
                iconColor: Colors.green.shade700,
              ),
              const Divider(height: 24, thickness: 1),
              const Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('View Details', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w600)),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward, color: Colors.blue, size: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({required IconData icon, required String text, Color? iconColor}) {
    return Row(
      children: [
        Icon(icon, color: iconColor ?? Colors.grey.shade600, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: TextStyle(fontSize: 15, color: Colors.grey.shade800))),
      ],
    );
  }
}


class MyActiveJobsPage extends StatefulWidget {
  const MyActiveJobsPage({super.key});

  @override
  State<MyActiveJobsPage> createState() => _MyActiveJobsPageState();
}

class _MyActiveJobsPageState extends State<MyActiveJobsPage> {
  Stream<QuerySnapshot>? _myJobsStream;

  @override
  void initState() {
    super.initState();
    _setupMyJobsStream();
  }

  void _setupMyJobsStream() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() {
      _myJobsStream = FirebaseFirestore.instance
          .collection('posted_jobs')
          .where('acceptedBy', isEqualTo: user.uid)
          .orderBy('postedAt', descending: true)
          .snapshots();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('My Active Jobs'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green, Colors.teal],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: _myJobsStream == null
          ? const Center(child: Text('Please log in to see your jobs.'))
          : StreamBuilder<QuerySnapshot>(
        stream: _myJobsStream,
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
                    Icon(Icons.work_history_outlined, size: 80, color: Colors.grey),
                    SizedBox(height: 20),
                    Text(
                      'You haven\'t accepted any jobs yet.',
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
              final jobDoc = jobs[index];
              final jobData = jobDoc.data() as Map<String, dynamic>;
              return JobCard(jobData: jobData, jobId: jobDoc.id);
            },
          );
        },
      ),
    );
  }
}
