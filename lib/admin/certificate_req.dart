import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class CertificateRequestsPage extends StatelessWidget {
  const CertificateRequestsPage({super.key});

  Future<void> _showApprovalDialog(
    BuildContext context,
    String uid,
    String requestId,
    String subject,
  ) async {
    final userDoc = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();

    String username = userDoc.data()?["username"] ?? "Unknown";
    String email = userDoc.data()?["email"] ?? "No email";
    String phoneNumber = userDoc.data()?["phone"] ?? "Not available";

    final completedLevels = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .collection("completed_levels")
        .where("subject", isEqualTo: subject)
        .get();

    int totalPoints = 0;
    String expertCompletedAt = "Not available";

    for (var doc in completedLevels.docs) {
      final data = doc.data();
      final difficulty = data["difficulty"] ?? "";
      final points = (data["pointsEarned"] ?? 0) as num;
      totalPoints += points.toInt();
      if (difficulty.toString().toLowerCase() == "expert") {
        final ts = (data["timestamp"] as Timestamp?)?.toDate();
        if (ts != null) {
          expertCompletedAt = DateFormat(
            "MMM d, yyyy – hh:mm a",
          ).format(ts.toLocal());
        }
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Approve Certificate?", style: GoogleFonts.mcLaren()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("👤 Username: $username", style: GoogleFonts.mcLaren()),
            Text("📧 Email: $email", style: GoogleFonts.mcLaren()),
            Text("📞 Phone: $phoneNumber", style: GoogleFonts.mcLaren()),
            const SizedBox(height: 10),
            Text("📚 Subject: $subject", style: GoogleFonts.mcLaren()),
            Text(
              "⭐ Total Points: $totalPoints",
              style: GoogleFonts.mcLaren(fontWeight: FontWeight.bold),
            ),
            Text(
              "🏆 Expert Completed: $expertCompletedAt",
              style: GoogleFonts.mcLaren(),
            ),
            const SizedBox(height: 12),
            Text(
              "Do you want to approve this certificate?",
              style: GoogleFonts.mcLaren(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection("certificate_requests")
                  .doc(requestId)
                  .update({"status": "approved"});

              Navigator.pop(ctx);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    "Certificate approved for $subject!",
                    style: GoogleFonts.mcLaren(),
                  ),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text("Approve"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Certificate Requests",
          style: GoogleFonts.mcLaren(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1D1F45),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: const Color(0xFFF5F6FA),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("certificate_requests")
            .orderBy("timestamp", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                "No certificate requests",
                style: GoogleFonts.mcLaren(),
              ),
            );
          }

          final requests = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final data = requests[index].data() as Map<String, dynamic>;
              final status = data["status"] ?? "pending";

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const Icon(
                    Icons.person,
                    color: Colors.blue,
                    size: 32,
                  ),
                  title: Text(
                    data['subject'] ?? "Unknown Subject",
                    style: GoogleFonts.mcLaren(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "Status: $status",
                    style: GoogleFonts.mcLaren(fontSize: 14),
                  ),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: status == "approved"
                          ? Colors.green
                          : Colors.orange,
                    ),
                    onPressed: status == "approved"
                        ? null
                        : () {
                            _showApprovalDialog(
                              context,
                              data["uid"],
                              requests[index].id,
                              data["subject"],
                            );
                          },
                    child: Text(status == "approved" ? "Approved" : "Approve"),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
