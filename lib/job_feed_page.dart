// lib/job_feed_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:grama_sevai/job_details_page.dart';

class JobFeedPage extends StatefulWidget {
  const JobFeedPage({super.key});

  @override
  State<JobFeedPage> createState() => _JobFeedPageState();
}

class _JobFeedPageState extends State<JobFeedPage> {
  Stream<QuerySnapshot>? _jobsStream;
  String _workerSkill = '';

  @override
  void initState() {
    super.initState();
    _getWorkerSkillAndSetupStream();
  }

  Future<void> _getWorkerSkillAndSetupStream() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    final userData = userDoc.data();

    if (userData != null && userData['role'] == 'worker') {
      if (mounted) {
        setState(() {
          _workerSkill = userData['skill'] ?? 'Unknown';
          // Unga logic-a apdiye vechirukken
          _jobsStream = FirebaseFirestore.instance
              .collection('posted_jobs')
              .where('category', isEqualTo: _workerSkill)
              .where('status', isEqualTo: 'open')
              .orderBy('postedAt', descending: true)
              .snapshots();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], // Background color maathirukken
      appBar: AppBar(
        title: Text(_workerSkill.isNotEmpty ? 'Jobs for $_workerSkill' : 'Finding Jobs...'),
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
      body: _jobsStream == null
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<QuerySnapshot>(
        stream: _jobsStream,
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
                    Icon(Icons.work_off_outlined, size: 80, color: Colors.grey),
                    SizedBox(height: 20),
                    Text(
                      'No available jobs for your skill right now.\nCheck back later!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }

          final jobs = snapshot.data!.docs;

          // <<--- ITHA LISTVIEW.BUILDER-A PUTHU JOB CARD-ODA MAATHIRUKKEN ---<<
          return ListView.builder(
            padding: const EdgeInsets.all(12.0),
            itemCount: jobs.length,
            itemBuilder: (context, index) {
              final jobDoc = jobs[index];
              final jobData = jobDoc.data() as Map<String, dynamic>;

              // JobCard-ku data-va pass panrom
              return JobCard(jobData: jobData, jobId: jobDoc.id);
            },
          );
        },
      ),
    );
  }
}

// =========================================================================
// <<<--- PUTHU, PROFESSIONAL-AANA JOB CARD WIDGET ---<<<
// =========================================================================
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
    // Unga database fields-ku etha maathiri data-va eduthu, null check panrom
    final title = jobData['jobTitle'] ?? 'No Title';
    final location = jobData['location'] ?? 'Not Specified';
    final budgetValue = jobData['budget'];
    final budget = (budgetValue != null && budgetValue.toString().isNotEmpty)
        ? '₹${budgetValue.toString()}'
        : 'Not specified';
    final postedByName = jobData['postedByName'] ?? 'A User';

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
              // JOB TITLE
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
              const SizedBox(height: 4),
              // POSTED BY NAME
              Text(
                'Posted by: $postedByName',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),

              // LOCATION INFO
              _buildInfoRow(
                icon: Icons.location_on_outlined,
                text: location,
              ),
              const SizedBox(height: 8),

              // BUDGET INFO
              _buildInfoRow(
                icon: Icons.currency_rupee,
                text: "Budget: $budget",
                iconColor: Colors.green.shade700,
              ),

              const Divider(height: 24, thickness: 1),

              // VIEW DETAILS HINT
              const Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View Details',
                      style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w600),
                    ),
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

  // Chinna helper widget, icon-um text-um kaaturathukku
  Widget _buildInfoRow({required IconData icon, required String text, Color? iconColor}) {
    return Row(
      children: [
        Icon(icon, color: iconColor ?? Colors.grey.shade600, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 15, color: Colors.grey.shade800),
          ),
        ),
      ],
    );
  }
}

