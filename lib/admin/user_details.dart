import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class UserDetailPage extends StatelessWidget {
  final String uid;
  final String username;

  const UserDetailPage({super.key, required this.uid, required this.username});

  Future<List<String>> _getFullyCompletedSubjects() async {
    final completedLevelsSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('completed_levels')
        .get();

    Map<String, Set<String>> subjectLevels = {};

    for (var doc in completedLevelsSnapshot.docs) {
      final data = doc.data();
      final subject = data['subject'] ?? 'Unknown';
      final difficulty = data['difficulty'] ?? '';

      subjectLevels.putIfAbsent(subject, () => {});
      subjectLevels[subject]!.add(difficulty);
    }

    return subjectLevels.entries
        .where(
          (entry) => entry.value.containsAll([
            "beginner",
            "intermediate",
            "advanced",
            "expert",
          ]),
        )
        .map((entry) => entry.key)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.black),
        backgroundColor: Colors.white,
        elevation: 2,
        title: Text(
          "$username's Progress",
          style: GoogleFonts.mcLaren(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('users')
                .doc(uid)
                .get(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: LinearProgressIndicator(color: Colors.red),
                );
              }
              final userData = snapshot.data!.data() as Map<String, dynamic>?;

              final email = userData?['email'] ?? 'N/A';
              final phone = userData?['phone'] ?? 'N/A';

              return FutureBuilder<List<String>>(
                future: _getFullyCompletedSubjects(),
                builder: (context, subjectSnapshot) {
                  final completedSubjects = subjectSnapshot.data ?? [];

                  return Card(
                    color: Colors.white,
                    elevation: 5,
                    margin: const EdgeInsets.all(16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.red, width: 1.5),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoRow("Username", username),
                          const SizedBox(height: 6),
                          _buildInfoRow("Email", email),
                          const SizedBox(height: 6),
                          _buildInfoRow("Phone", phone),
                          const Divider(
                            color: Colors.black26,
                            thickness: 1,
                            height: 20,
                          ),
                          Text(
                            "Fully Completed Subjects:",
                            style: GoogleFonts.mcLaren(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(height: 5),
                          completedSubjects.isEmpty
                              ? Text(
                                  "No subjects fully completed yet.",
                                  style: GoogleFonts.mcLaren(
                                    fontSize: 14,
                                    color: Colors.black54,
                                  ),
                                )
                              : Wrap(
                                  spacing: 6,
                                  children: completedSubjects
                                      .map(
                                        (s) => Chip(
                                          label: Text(
                                            s,
                                            style: GoogleFonts.mcLaren(
                                              color: Colors.white,
                                            ),
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      )
                                      .toList(),
                                ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .collection('completed_levels')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: Text(
                      'Loading...',
                      style: GoogleFonts.mcLaren(
                        fontSize: 16,
                        color: Colors.black,
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Text(
                      'No levels completed yet.',
                      style: GoogleFonts.mcLaren(
                        fontSize: 16,
                        color: Colors.black,
                      ),
                    ),
                  );
                }

                final levels = snapshot.data!.docs;

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemCount: levels.length,
                  itemBuilder: (context, index) {
                    final data = levels[index].data() as Map<String, dynamic>;
                    final subject = data['subject'] ?? 'Unknown';
                    final difficulty = data['difficulty'] ?? 'Unknown';
                    final points = data['pointsEarned'] ?? 0;
                    final ts = (data['timestamp'] as Timestamp?)?.toDate();

                    // ✅ Format timestamp nicely
                    final formattedDate = ts != null
                        ? DateFormat("MMM d, yyyy – hh:mm a").format(ts)
                        : "N/A";

                    return Card(
                      color: Colors.white,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: Colors.red, width: 1.2),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildInfoRow("Subject", subject),
                            const SizedBox(height: 4),
                            _buildInfoRow("Difficulty", difficulty),
                            const SizedBox(height: 4),
                            _buildInfoRow("Points", points.toString()),
                            const SizedBox(height: 4),
                            _buildInfoRow("Completed", formattedDate),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildInfoRow(String label, String value) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        "$label: ",
        style: GoogleFonts.mcLaren(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
      Expanded(
        child: Text(
          value,
          style: GoogleFonts.mcLaren(fontSize: 15, color: Colors.black87),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}
