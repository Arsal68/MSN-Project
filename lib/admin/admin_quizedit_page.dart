import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

class EditQuizPage extends StatefulWidget {
  final String subjectName;
  final String levelName;
  final String quizId;
  final Map<String, dynamic> initialData;

  const EditQuizPage({
    super.key,
    required this.subjectName,
    required this.levelName,
    required this.quizId,
    required this.initialData,
  });

  @override
  State<EditQuizPage> createState() => _EditQuizPageState();
}

class _EditQuizPageState extends State<EditQuizPage> {
  late TextEditingController mcqController;
  late TextEditingController optionsController;
  late TextEditingController correctOptController;

  @override
  void initState() {
    super.initState();
    mcqController = TextEditingController(
      text: widget.initialData['mcq'] ?? '',
    );
    optionsController = TextEditingController(
      text: (widget.initialData['options'] as List?)?.join(', ') ?? '',
    );
    correctOptController = TextEditingController(
      text: widget.initialData['correct opt'] ?? '',
    );
  }

  Future<void> _saveChanges() async {
    final optionsList = optionsController.text
        .split(',')
        .map((e) => e.trim())
        .toList();

    await FirebaseFirestore.instance
        .collection('fields')
        .doc(widget.subjectName)
        .collection('levels')
        .doc(widget.levelName)
        .collection('quizzes')
        .doc(widget.quizId)
        .update({
          'mcq': mcqController.text,
          'options': optionsList,
          'correct opt': correctOptController.text,
        });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Quiz updated successfully!',
          style: GoogleFonts.mcLaren(), // ✅ McLaren font in snackbar
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: const Color(0xFF1D1F45),
        title: Text(
          'Edit Quiz',
          style: GoogleFonts.mcLaren(
            // ✅ McLaren font
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: mcqController,
              decoration: InputDecoration(
                labelText: 'Question',
                labelStyle: GoogleFonts.mcLaren(), // ✅ McLaren font
              ),
              style: GoogleFonts.mcLaren(), // ✅ Text inside field
            ),
            const SizedBox(height: 12),
            TextField(
              controller: optionsController,
              decoration: InputDecoration(
                labelText: 'Options (comma separated)',
                labelStyle: GoogleFonts.mcLaren(), // ✅ McLaren font
              ),
              style: GoogleFonts.mcLaren(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: correctOptController,
              decoration: InputDecoration(
                labelText: 'Correct Option',
                labelStyle: GoogleFonts.mcLaren(), // ✅ McLaren font
              ),
              style: GoogleFonts.mcLaren(),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D1F45),
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 32,
                ),
              ),
              onPressed: _saveChanges,
              child: Text(
                'Save Changes',
                style: GoogleFonts.mcLaren(
                  // ✅ McLaren font
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
