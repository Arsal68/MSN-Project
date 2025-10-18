import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

class CertificateRequestPage extends StatelessWidget {
  CertificateRequestPage({super.key});

  String _mapSubjectName(String subject) {
    switch (subject) {
      case "App Development":
        return "app development";
      case "Web Development":
        return "web development";
      case "Dot Net Development":
        return "dot net development";
      case "Data Analyst":
        return "data analyst";
      case "Digital Marketing":
        return "digital marketing";
      case "Python Programming":
        return "python programming";
      case "Gen AI":
        return "gen ai";
      case "Graphic Designing":
        return "graphic designing";
      default:
        return subject.toLowerCase();
    }
  }

  /// 🔹 List of all subjects
  final List<String> subjects = [
    "App Development",
    "Web Development",
    "Dot Net Development",
    "Data Analyst",
    "Digital Marketing",
    "Python Programming",
    "Gen AI",
    "Graphic Designing",
  ];

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Request Certificate",
          style: GoogleFonts.mcLaren(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1D1F45),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: const Color(0xFFF5F6FA),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("user_progress")
            .doc(user?.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
          final List<String> completedSubjects = [];

          // 🔹 Check each subject's progress
          for (var subject in subjects) {
            final key = _mapSubjectName(subject);
            final subjectData = data[key] as Map<String, dynamic>? ?? {};

            int completed = 0;
            for (var level in [
              "beginner",
              "intermediate",
              "advanced",
              "expert",
            ]) {
              if (subjectData[level] is Map &&
                  subjectData[level]["completed"] == true) {
                completed++;
              }
            }

            if (completed == 4) {
              completedSubjects.add(subject);
            }
          }

          if (completedSubjects.isEmpty) {
            return Center(
              child: Text(
                "No subjects completed yet.",
                style: GoogleFonts.mcLaren(fontSize: 16),
              ),
            );
          }

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("certificate_requests")
                .where("uid", isEqualTo: user?.uid)
                .snapshots(),
            builder: (context, requestSnapshot) {
              final existingRequests =
                  requestSnapshot.data?.docs
                      .map((doc) => doc.data() as Map<String, dynamic>)
                      .toList() ??
                  [];

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: completedSubjects.length,
                itemBuilder: (context, index) {
                  final subject = completedSubjects[index];

                  final request = existingRequests.firstWhere(
                    (req) => req["subject"] == subject,
                    orElse: () => {},
                  );

                  final bool alreadyRequested = request.isNotEmpty;
                  final String status = request["status"] ?? "pending";

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 3,
                    child: ListTile(
                      title: Text(
                        subject,
                        style: GoogleFonts.mcLaren(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        alreadyRequested
                            ? (status == "approved"
                                  ? "✅ Certificate will be sent soon"
                                  : "Status: Pending")
                            : "Completed! Tap to request certificate",
                        style: GoogleFonts.mcLaren(fontSize: 14),
                      ),
                      trailing: alreadyRequested
                          ? (status == "approved"
                                ? const Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                  )
                                : const Icon(
                                    Icons.hourglass_bottom,
                                    color: Colors.orange,
                                  ))
                          : const Icon(Icons.arrow_forward_ios),
                      enabled: !alreadyRequested,
                      onTap: alreadyRequested
                          ? null
                          : () async {
                              // 🔹 Show confirmation dialog
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text(
                                    "Confirm Request",
                                    style: GoogleFonts.mcLaren(),
                                  ),
                                  content: Text(
                                    "Are you sure you want to request a certificate for $subject?",
                                    style: GoogleFonts.mcLaren(),
                                  ),
                                  actions: [
                                    TextButton(
                                      child: Text(
                                        "Cancel",
                                        style: GoogleFonts.mcLaren(
                                          color: Colors.red,
                                        ),
                                      ),
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF1D1F45,
                                        ),
                                      ),
                                      child: Text(
                                        "Yes, Request",
                                        style: GoogleFonts.mcLaren(
                                          color: Colors.white,
                                        ),
                                      ),
                                      onPressed: () => Navigator.pop(ctx, true),
                                    ),
                                  ],
                                ),
                              );

                              if (confirm == true) {
                                await FirebaseFirestore.instance
                                    .collection("certificate_requests")
                                    .add({
                                      "uid": user?.uid,
                                      "username":
                                          user?.displayName ?? "Unknown",
                                      "email": user?.email ?? "",
                                      "subject": subject,
                                      "timestamp": FieldValue.serverTimestamp(),
                                      "status": "pending",
                                    });

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      "Request for $subject certificate sent!",
                                      style: GoogleFonts.mcLaren(),
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            },
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
