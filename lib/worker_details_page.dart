// lib/worker_details_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';

class WorkerDetailsPage extends StatelessWidget {
  final Map<String, dynamic> workerData;

  const WorkerDetailsPage({super.key, required this.workerData});

  // --- Function to make a phone call ---
  Future<void> _makePhoneCall(String phoneNumber, BuildContext context) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );

    // For web, canLaunchUrl might not work as expected. We can try to launch directly.
    // For mobile, this check is more reliable.
    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch call to $phoneNumber')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error launching phone call: $e')),
      );
    }
  }

  // --- Function to create a booking request ---
  Future<void> _createBooking(BuildContext context) async {
    final needer = FirebaseAuth.instance.currentUser;
    if (needer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to book.')),
      );
      return;
    }

    // Show a loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // Get the worker's UID from the workerData map.
      // This 'uid' MUST be passed from the previous page.
      final workerId = workerData['uid'];

      if (workerId == null) {
        throw Exception("Worker ID is missing. Cannot create booking.");
      }

      await FirebaseFirestore.instance.collection('bookings').add({
        'neederId': needer.uid,
        'workerId': workerId,
        'neederName': needer.displayName ?? 'Unknown Needer', // Good practice to have a name
        'workerName': workerData['name'] ?? 'Unknown Worker',
        'skill': workerData['skill'] ?? 'Unknown Skill',
        'status': 'pending', // Initial status
        'timestamp': FieldValue.serverTimestamp(),
      });

      // Hide loading indicator
      Navigator.of(context).pop();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Booking request sent successfully!'),
            backgroundColor: Colors.green),
      );
    } catch (e) {
      // Hide loading indicator
      Navigator.of(context).pop();
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send booking request: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Extracting data with null safety
    final name = workerData['name'] ?? 'No Name';
    final email = workerData['email'] ?? 'No Email Provided';
    final skill = workerData['skill'] ?? 'Not specified';
    final experience = workerData['experience']?.toString() ?? '0'; // Convert to String
    final dailyPay = workerData['daily_pay']?.toString() ?? 'N/A'; // Convert to String
    final phoneNumber = workerData['phoneNumber'] ?? '';
    final location = workerData['location'] ?? 'Not specified';
    final photoUrl = workerData['photoUrl'] ?? '';

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // Ensure back button is visible on dark gradient
        leading: const BackButton(color: Colors.white),
      ),
      body: Column(
        children: [
          // --- Header with Photo and Basic Info ---
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 80, bottom: 30),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.deepPurple.shade400, Colors.purpleAccent.shade100],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.white70,
                  backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
                  child: photoUrl.isEmpty
                      ? Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: const TextStyle(
                        fontSize: 52, color: Colors.deepPurple),
                  )
                      : null,
                ),
                const SizedBox(height: 15),
                Text(name,
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                Text(skill,
                    style: const TextStyle(fontSize: 18, color: Colors.white70)),
              ],
            ),
          ),
          // --- Details Section ---
          Expanded(
            child: Container(
              color: Colors.white,
              child: ListView(
                padding: const EdgeInsets.all(20.0),
                children: [
                  const Text(
                    'Details',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  _buildInfoRow(Icons.work_history_outlined, 'Experience', '$experience years'),
                  _buildInfoRow(Icons.currency_rupee_outlined, 'Daily Pay', '₹$dailyPay'),
                  _buildInfoRow(Icons.location_on_outlined, 'Location', location),
                  _buildInfoRow(Icons.email_outlined, 'Email', email),
                  const SizedBox(height: 30),

                  // --- Action Buttons ---
                  Row(
                    children: [
                      // Book Now Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            _createBooking(context);
                          },
                          icon: const Icon(Icons.calendar_today_outlined, size: 20),
                          label: const Text('Book Now'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Call Now Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            if (phoneNumber.isNotEmpty) {
                              _makePhoneCall(phoneNumber, context);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('This worker has not provided a phone number.')),
                              );
                            }
                          },
                          icon: const Icon(Icons.call, size: 20),
                          label: const Text('Call Now'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  // Helper widget to build detail rows consistently
  Widget _buildInfoRow(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.deepPurple, size: 28),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
