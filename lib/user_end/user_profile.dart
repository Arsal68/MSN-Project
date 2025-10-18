import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:msn_project/user_end/history.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  final List<String> subjects = const [
    "App Development",
    "Data Analyst",
    "Web Development",
    "Gen AI",
    "Dot Net Development",
    "Graphic Designing",
    "Digital Marketing",
    "Python Programming",
  ];

  final List<String> levels = const [
    "beginner",
    "intermediate",
    "advanced",
    "expert",
  ];

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: Text("Profile", style: GoogleFonts.mcLaren(color: Colors.white)),
        backgroundColor: const Color(0xFF1D1F45),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 3,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection("users")
            .doc(user?.uid)
            .get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>? ?? {};
          final username = userData['username'] ?? "N/A";
          final email = userData['email'] ?? "N/A";
          final phone = userData['phone'] ?? "N/A";

          return StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection("user_progress")
                .doc(user?.uid)
                .snapshots(),
            builder: (context, progressSnapshot) {
              if (!progressSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final progressData =
                  progressSnapshot.data!.data() as Map<String, dynamic>? ?? {};

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🔹 Profile Header Card
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 5,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: CircleAvatar(
                                radius: 40,
                                backgroundColor: const Color(0xFF1D1F45),
                                child: Text(
                                  username.isNotEmpty ? username[0] : "U",
                                  style: GoogleFonts.mcLaren(
                                    fontSize: 30,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),
                            Center(
                              child: Text(
                                username,
                                style: GoogleFonts.mcLaren(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1D1F45),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Divider(color: Colors.grey[300]),
                            const SizedBox(height: 10),
                            _buildInfoField("Username", username),
                            const SizedBox(height: 8),
                            _buildInfoField("Email", email),
                            const SizedBox(height: 8),
                            _buildInfoField("Phone", phone),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // 🔹 Progress Section
                    Text(
                      "Subject Progress",
                      style: GoogleFonts.mcLaren(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1D1F45),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Column(
                      children: subjects.map((subject) {
                        final key = subject.toLowerCase();
                        final subjectData =
                            progressData[key] as Map<String, dynamic>? ?? {};

                        int completed = 0;
                        for (var level in levels) {
                          if (subjectData[level] is Map &&
                              subjectData[level]["completed"] == true) {
                            completed++;
                          }
                        }
                        final progress = completed / 4;

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 3,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      subject,
                                      style: GoogleFonts.mcLaren(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: const Color(0xFF1D1F45),
                                      ),
                                    ),
                                    Text(
                                      "${(progress * 100).toInt()}%",
                                      style: GoogleFonts.mcLaren(
                                        fontSize: 14,
                                        color: progress == 1.0
                                            ? Colors.green
                                            : Colors.blueAccent,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    minHeight: 10,
                                    backgroundColor: Colors.grey[300],
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      progress == 1.0
                                          ? Colors.green
                                          : Colors.blueAccent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 30),

                    // 🔹 History Button
                    Center(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1D1F45),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 5,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HistoryPage(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.history, color: Colors.white),
                        label: Text(
                          "View History",
                          style: GoogleFonts.mcLaren(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// 🔹 Modern Info Field Widget
Widget _buildInfoField(String label, String value) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            "$label:",
            style: GoogleFonts.mcLaren(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.mcLaren(fontSize: 15, color: Colors.black54),
          ),
        ),
      ],
    ),
  );
}
