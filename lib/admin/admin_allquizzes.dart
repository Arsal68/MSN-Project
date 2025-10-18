import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:msn_project/admin/admin_quizzesforlevel.dart';

class AllQuizzesPage extends StatelessWidget {
  const AllQuizzesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: const Color(0xFF1D1F45),
        title: Text(
          'All Subjects & Levels',
          style: GoogleFonts.mcLaren(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('fields').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Text('Loading...', style: GoogleFonts.mcLaren()),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                'No subjects found.',
                style: GoogleFonts.mcLaren(
                  // ✅ McLaren font
                  fontSize: 16,
                ),
              ),
            );
          }

          final subjects = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: subjects.length,
            itemBuilder: (context, index) {
              final subjectDoc = subjects[index];
              final subjectName = subjectDoc.id;

              return ExpansionTile(
                title: Text(
                  subjectName,
                  style: GoogleFonts.mcLaren(
                    // ✅ McLaren font
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1F2243),
                    fontSize: 18,
                  ),
                ),
                children: [
                  StreamBuilder<QuerySnapshot>(
                    stream: subjectDoc.reference
                        .collection('levels')
                        .snapshots(),
                    builder: (context, levelSnap) {
                      if (!levelSnap.hasData || levelSnap.data!.docs.isEmpty) {
                        return ListTile(
                          title: Text(
                            'No levels found',
                            style: GoogleFonts.mcLaren(), // ✅ McLaren font
                          ),
                        );
                      }

                      return Column(
                        children: levelSnap.data!.docs.map((levelDoc) {
                          final levelName = levelDoc.id;
                          return ListTile(
                            title: Text(
                              'Level: $levelName',
                              style: GoogleFonts.mcLaren(
                                // ✅ McLaren font
                                fontSize: 16,
                              ),
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => QuizzesForLevelPage(
                                    subjectName: subjectName,
                                    levelName: levelName,
                                  ),
                                ),
                              );
                            },
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
