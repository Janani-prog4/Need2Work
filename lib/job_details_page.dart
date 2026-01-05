// lib/job_details_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:grama_sevai/worker_profile_page.dart';
// Phone call panna thevayana package
import 'package:url_launcher/url_launcher.dart';

class JobDetailsPage extends StatefulWidget {
  final String jobId;

  const JobDetailsPage({super.key, required this.jobId});

  @override
  State<JobDetailsPage> createState() => _JobDetailsPageState();
}

class _JobDetailsPageState extends State<JobDetailsPage> {
  bool _isProcessing = false;

  // --- CALL FUNCTION (Ithu thaan Dialer-a open pannum) ---
  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    try {
      // 'canLaunchUrl' check pannama neradiyaga 'launchUrl' panrom (Android 11+ ku ithu better)
      await launchUrl(launchUri);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch dialer: $e')),
        );
      }
    }
  }

  Future<void> _applyForJob() async {
    final User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to apply for a job.')),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final jobDoc = await FirebaseFirestore.instance.collection('posted_jobs').doc(widget.jobId).get();
      if (!jobDoc.exists) throw Exception("Job not found!");

      final jobData = jobDoc.data()!;
      final String neederId = jobData['postedById'];
      final String jobTitle = jobData['jobTitle'] ?? 'Your Job';

      final userDoc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
      final workerName = userDoc.data()?['name'] ?? 'A worker';

      await FirebaseFirestore.instance.collection('job_applications').add({
        'jobId': widget.jobId,
        'jobTitle': jobTitle,
        'neederId': neederId,
        'workerId': currentUser.uid,
        'workerName': workerName,
        'status': 'applied',
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Successfully Applied! The client will be notified.'), backgroundColor: Colors.green),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to apply: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _markAsCompleted(String workerId) async {
    setState(() => _isProcessing = true);
    try {
      await FirebaseFirestore.instance.collection('posted_jobs').doc(widget.jobId).update({'status': 'completed'});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Job marked as completed!'), backgroundColor: Colors.blue),
        );
        _showRatingDialog(workerId);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update status: $e')));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showRatingDialog(String workerId) {
    double userRating = 3.0;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Rate the Worker'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Your feedback helps the community. Please rate the service provided.'),
            const SizedBox(height: 20),
            RatingBar.builder(
              initialRating: userRating,
              minRating: 1,
              itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
              onRatingUpdate: (rating) => userRating = rating,
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
          ),
          ElevatedButton(
            child: const Text('Submit Rating'),
            onPressed: () async {
              final workerRef = FirebaseFirestore.instance.collection('users').doc(workerId);
              try {
                await FirebaseFirestore.instance.runTransaction((transaction) async {
                  final workerSnapshot = await transaction.get(workerRef);
                  if (!workerSnapshot.exists) throw Exception("Worker not found!");
                  final data = workerSnapshot.data() as Map<String, dynamic>;
                  final int currentRatingCount = data['ratingCount'] ?? 0;
                  final double currentTotalRating = (data['totalRating'] as num? ?? 0.0).toDouble();
                  transaction.update(workerRef, {
                    'ratingCount': currentRatingCount + 1,
                    'totalRating': currentTotalRating + userRating,
                    'averageRating': (currentTotalRating + userRating) / (currentRatingCount + 1),
                  });
                });
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Thank you for your feedback!')));
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                }
              } catch (e) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to submit rating: $e')));
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.white),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('posted_jobs').doc(widget.jobId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Job not found.'));
          }

          var jobData = snapshot.data!.data() as Map<String, dynamic>;

          final title = jobData['jobTitle'] ?? 'No Title';
          final description = jobData['description'] ?? 'No description provided.';
          final location = jobData['location'] ?? 'Not specified';
          final postedByName = jobData['clientName'] ?? 'Unknown';
          final budgetValue = jobData['budget'];
          final budget = (budgetValue != null && budgetValue.toString().isNotEmpty) ? '₹$budgetValue' : 'Not specified';
          final status = jobData['status'] ?? 'open';
          final postedById = jobData['postedById'];
          final workerId = jobData['workerId'] as String?;
          final currentUserId = FirebaseAuth.instance.currentUser?.uid;

          // Contact Information
          final clientContact = jobData['clientContact'] as String?;
          final workerContact = jobData['workerContact'] as String?;
          final workerName = jobData['workerName'] as String?;

          // Visibility Logic (Only show contact if job is 'in_progress' or 'active')
          bool canSeeClientContact = ((status == 'in_progress' || status == 'active') && currentUserId == workerId);
          bool canSeeWorkerContact = ((status == 'in_progress' || status == 'active') && currentUserId == postedById);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.only(top: 100, left: 20, right: 20, bottom: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.deepPurple.shade400, Colors.purpleAccent.shade100],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Posted by: $postedByName', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 16)),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    _buildDetailCard(Icons.description_outlined, 'Description', description),
                    _buildDetailCard(Icons.location_on_outlined, 'Location', location),
                    _buildDetailCard(Icons.currency_rupee, 'Budget', budget),

                    const SizedBox(height: 10),

                    // --- WORKER PAARKUM SCREEN: Client Contact Card (CALL BUTTON) ---
                    if (canSeeClientContact && clientContact != null)
                      _buildContactCard(
                        icon: Icons.person_search_outlined,
                        title: 'Contact Client ($postedByName)',
                        contactInfo: clientContact,
                        // Background colour for the card (Highlighting like your image)
                        cardColor: Colors.green.shade100,
                        iconColor: Colors.green.shade800,
                        isClickable: true,
                      ),

                    // --- NEEDER PAARKUM SCREEN: Worker Contact Card (CALL BUTTON) ---
                    if (canSeeWorkerContact && workerContact != null)
                      _buildContactCard(
                        icon: Icons.engineering_outlined,
                        title: 'Contact Worker ($workerName)',
                        contactInfo: workerContact,
                        cardColor: Colors.blue.shade100,
                        iconColor: Colors.blue.shade800,
                        isClickable: true,
                      ),

                    if (workerId != null && jobData['workerName'] != null)
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => WorkerProfilePage(workerId: workerId))),
                        child: _buildDetailCard(Icons.engineering_outlined, 'Assigned To', jobData['workerName']),
                      ),

                    const SizedBox(height: 20),
                    Center(child: _buildStatusChip(status)),
                  ],
                ),
              ),

              // Bottom Buttons
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: _isProcessing
                    ? const Center(child: CircularProgressIndicator())
                    : (currentUserId != postedById && status == 'open')
                    ? ElevatedButton.icon(
                  icon: const Icon(Icons.send_outlined),
                  label: const Text('Apply for this Job'),
                  onPressed: _applyForJob,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                )
                    : (currentUserId == postedById && status == 'in_progress' && workerId != null)
                    ? ElevatedButton.icon(
                  icon: const Icon(Icons.task_alt),
                  label: const Text('Mark as Completed'),
                  onPressed: () => _markAsCompleted(workerId),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                )
                    : const SizedBox.shrink(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDetailCard(IconData icon, String title, String value) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.deepPurple, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 14, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 6),
                  Text(value, style: const TextStyle(fontSize: 17, height: 1.4, color: Colors.black87)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color chipColor;
    String chipText;
    switch (status) {
      case 'in_progress':
      case 'active':
        chipColor = Colors.orange.shade400;
        chipText = 'In Progress';
        break;
      case 'completed':
        chipColor = Colors.green.shade400;
        chipText = 'Completed';
        break;
      case 'open':
      default:
        chipColor = Colors.blue.shade400;
        chipText = 'Open for workers';
        break;
    }
    return Chip(
      label: Text(chipText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      backgroundColor: chipColor,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    );
  }

  // --- UPDATED CONTACT CARD with CALL FUNCTION ---
  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String contactInfo,
    required Color cardColor,
    required Color iconColor,
    bool isClickable = false,
  }) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: cardColor, // Neenga image-la anupuna mathiri highlight color
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: isClickable
            ? () => _makePhoneCall(contactInfo) // Click panna call pogum
            : null,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 28),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(fontSize: 14, color: iconColor.withOpacity(0.8), fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      contactInfo,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ],
                ),
              ),
              // Call Icon right side-la
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.phone, color: iconColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
