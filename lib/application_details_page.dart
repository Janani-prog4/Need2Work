// lib/application_details_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ApplicationDetailsPage extends StatefulWidget {
  final String applicationId;

  const ApplicationDetailsPage({super.key, required this.applicationId});

  @override
  State<ApplicationDetailsPage> createState() => _ApplicationDetailsPageState();
}

class _ApplicationDetailsPageState extends State<ApplicationDetailsPage> {

  // =========================================================================
  // <<<--- INTHA FUNCTION-LA THAAN MAATHRAM PANIRUKKOM ---<<<
  // =========================================================================
  Future<void> _updateApplicationStatus(String newStatus) async {
    // try-catch block-oda veliya processing state-a vechukalam
    setState(() {
      _isProcessing = true;
    });

    try {
      final applicationRef = FirebaseFirestore.instance.collection('job_applications').doc(widget.applicationId);
      final applicationDoc = await applicationRef.get();
      final appData = applicationDoc.data();

      if (appData == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Application not found.')));
        return;
      }

      // 1. Application status-a maathrom ('accepted' or 'rejected')
      await applicationRef.update({'status': newStatus});

      // 2. 'accepted' na mattum, posted_jobs collection-layum status-a maathrom
      if (newStatus == 'accepted') {
        final jobId = appData['jobId'];
        final workerId = appData['workerId'];

        // --- PUTHU LOGIC: Worker-oda details-a 'users' collection-la irunthu eduthukrom ---
        final workerDoc = await FirebaseFirestore.instance.collection('users').doc(workerId).get();
        final workerContact = workerDoc.data()?['phoneNumber'] ?? 'Not Provided';
        final workerName = workerDoc.data()?['name'] ?? 'A Worker';
        // --- PUTHU LOGIC MUDINJIDUCHU ---

        final jobRef = FirebaseFirestore.instance.collection('posted_jobs').doc(jobId);
        // Intha update function-la puthu fields-a serthukrom
        await jobRef.update({
          'status': 'active', // Job ippo 'active' aagiruchu
          'acceptedBy': workerId,
          'workerId': workerId, // `workerId` field romba mukkiyam
          'workerName': workerName, // Worker-oda per
          'workerContact': workerContact, // Worker-oda phone number
        });

        // Matha applications-a 'closed' nu mark panrom
        _closeOtherApplications(jobId, widget.applicationId);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Application has been $newStatus!'), backgroundColor: Colors.green),
      );
      Navigator.of(context).pop(); // Page-a vittu veliya varom

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if(mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  // Oru job-ku oru application-a accept pannathum, matha applications-a 'closed' nu mark panrom
  Future<void> _closeOtherApplications(String jobId, String acceptedApplicationId) async {
    final querySnapshot = await FirebaseFirestore.instance
        .collection('job_applications')
        .where('jobId', isEqualTo: jobId)
        .where(FieldPath.documentId, isNotEqualTo: acceptedApplicationId)
        .get();

    for (var doc in querySnapshot.docs) {
      doc.reference.update({'status': 'closed'});
    }
  }

  // Button-a click pannum pothu loading kaaturathukku
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Application Details')),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('job_applications').doc(widget.applicationId).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Application details not found.'));
          }

          final appData = snapshot.data!.data() as Map<String, dynamic>;
          final workerName = appData['workerName'] ?? 'N/A';
          final jobTitle = appData['jobTitle'] ?? 'N/A';

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(jobTitle, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                const Text('Applicant:', style: TextStyle(fontSize: 16, color: Colors.grey)),
                Text(workerName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500)),
                const Divider(height: 32),

                const Spacer(),

                // Buttons ippo loading state-a handle pannum
                _isProcessing
                    ? const Center(child: CircularProgressIndicator())
                    : Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Accept'),
                        onPressed: () => _updateApplicationStatus('accepted'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          textStyle: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.cancel_outlined),
                        label: const Text('Reject'),
                        onPressed: () => _updateApplicationStatus('rejected'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          textStyle: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}
