import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:msn_project/admin/admin_quizedit_page.dart';

class QuizzesForLevelPage extends StatelessWidget {
  final String subjectName;
  final String levelName;

  const QuizzesForLevelPage({
    super.key,
    required this.subjectName,
    required this.levelName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: const Color(0xFF1D1F45),
        title: Text(
          '$subjectName – $levelName',
          style: GoogleFonts.mcLaren(
            // ✅ McLaren font
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('fields')
            .doc(subjectName)
            .collection('levels')
            .doc(levelName)
            .collection('quizzes')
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
                'No quizzes found for this level',
                style: GoogleFonts.mcLaren(fontSize: 16), // ✅ McLaren font
              ),
            );
          }

          final quizzes = snapshot.data!.docs;

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: quizzes.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final quizDoc = quizzes[index];
              final quizData = quizDoc.data() as Map<String, dynamic>;

              final question = quizData['mcq'] ?? 'No question text';
              final options = (quizData['options'] as List?)?.join(', ') ?? '';
              final correct = quizData['correct opt'] ?? '';

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
                child: ListTile(
                  title: Text(
                    question,
                    style: GoogleFonts.mcLaren(
                      // ✅ McLaren font
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1F2243),
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    'Options: $options\nCorrect: $correct',
                    style: GoogleFonts.mcLaren(
                      // ✅ McLaren font
                      height: 1.4,
                      fontSize: 14,
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit, color: Color(0xFF1D1F45)),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditQuizPage(
                            subjectName: subjectName,
                            levelName: levelName,
                            quizId: quizDoc.id,
                            initialData: quizData,
                          ),
                        ),
                      );
                    },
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
