import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:msn_project/admin/user_details.dart';

class UserProgressListPage extends StatelessWidget {
  const UserProgressListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: const Color(0xFF1D1F45),
        title: Text(
          'Users Progress',
          style: GoogleFonts.mcLaren(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .orderBy('totalPoints', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Text('Loading...', style: GoogleFonts.mcLaren()),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                'No users found.',
                style: GoogleFonts.mcLaren(fontSize: 16),
              ),
            );
          }

          final users = snapshot.data!.docs;

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final data = users[index].data() as Map<String, dynamic>;
              final uid = users[index].id;
              final username = data['username'] ?? 'Unknown';
              final totalPoints = data['totalPoints'] ?? 0;

              return FutureBuilder<QuerySnapshot>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .collection('completed_levels')
                    .orderBy('timestamp', descending: true)
                    .limit(1)
                    .get(),
                builder: (context, compSnap) {
                  final completedCount = compSnap.data?.docs.length ?? 0;

                  String lastCompletedText = "No levels completed yet";
                  if (compSnap.hasData && compSnap.data!.docs.isNotEmpty) {
                    final latestData =
                        compSnap.data!.docs.first.data()
                            as Map<String, dynamic>;
                    final ts = (latestData['timestamp'] as Timestamp?)
                        ?.toDate();
                    if (ts != null) {
                      lastCompletedText =
                          "Last completed: ${DateFormat("MMM d, yyyy – hh:mm a").format(ts)}";
                    }
                  }

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF1D1F45),
                      child: Text(
                        '${index + 1}',
                        style: GoogleFonts.mcLaren(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      username,
                      style: GoogleFonts.mcLaren(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1F2243),
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      'Levels completed: $completedCount\nPoints: $totalPoints\n$lastCompletedText',
                      style: GoogleFonts.mcLaren(height: 1.4, fontSize: 14),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              UserDetailPage(uid: uid, username: username),
                        ),
                      );
                    },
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
