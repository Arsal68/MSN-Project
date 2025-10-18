import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class QuizPage extends StatefulWidget {
  final String subject;
  final String difficulty;
  final Future<void> Function(int score) onQuizCompleted;

  const QuizPage({
    super.key,
    required this.subject,
    required this.difficulty,
    required this.onQuizCompleted,
  });

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage>
    with SingleTickerProviderStateMixin {
  int currentQuestionIndex = 0;
  String? selectedOption;
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  final List<String> questionDocs = [
    "question 1",
    "question 2",
    "question 3",
    "question 4",
  ];
  List<Map<String, dynamic>> questions = [];
  bool isLoading = true;
  bool quizStarted = false; // 🚨 track if quiz has started

  int timeLeft = 30;
  Timer? _timer;

  int correctAnswers = 0;
  int totalPointsEarned = 0;
  int secondsTaken = 0;

  bool _isSubmitting = false;

  String _mapSubjectName(String subject) {
    switch (subject) {
      case "App Development":
        return "app dev";
      case "Web Development":
        return "web dev";
      case "Dot Net Development":
        return "dot net";
      case "Data Analyst":
        return "data analysis";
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

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _controller.forward();

    // 🚨 Show warning dialog before fetching questions
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showStartWarning();
    });
  }

  Future<void> _showStartWarning() async {
    final start = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("⚠️ Start Quiz?"),
        content: const Text(
          "Once you click YES, the quiz will start and the timer will begin.\n\n"
          "Make sure you are ready!",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Yes, Start"),
          ),
        ],
      ),
    );

    if (start == true) {
      setState(() {
        quizStarted = true;
        isLoading = true;
      });
      _fetchQuestions();
    } else {
      Navigator.pop(context); // 🚪 exit if user cancels
    }
  }

  Future<void> _fetchQuestions() async {
    try {
      String firestoreSubject = _mapSubjectName(widget.subject);
      List<Map<String, dynamic>> fetchedQuestions = [];

      for (String docName in questionDocs) {
        DocumentSnapshot snapshot = await FirebaseFirestore.instance
            .collection('fields')
            .doc(firestoreSubject)
            .collection('levels')
            .doc(widget.difficulty)
            .collection('quizzes')
            .doc(docName)
            .get();
        if (snapshot.exists) {
          fetchedQuestions.add({
            "mcq": snapshot.get('mcq'),
            "options": snapshot.get('options'),
            "correctOpt": snapshot.get('correct opt'),
          });
        }
      }

      setState(() {
        questions = fetchedQuestions;
        isLoading = false;
      });

      // ✅ start timer only when questions are ready
      _startTimer();
    } catch (e) {
      debugPrint("Error fetching questions: $e");
      setState(() => isLoading = false);
    }
  }

  void _startTimer() {
    _timer?.cancel();
    timeLeft = 30;
    secondsTaken = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timeLeft > 0) {
        setState(() {
          timeLeft--;
          secondsTaken++;
        });
      } else {
        timer.cancel();
        _goToNextQuestion();
      }
    });
  }

  int _speedBonus(int seconds) {
    if (seconds <= 10) return 10;
    if (seconds <= 15) return 8;
    if (seconds <= 20) return 6;
    if (seconds <= 25) return 4;
    return 0;
  }

  Future<void> _goToNextQuestion() async {
    if (selectedOption != null &&
        selectedOption == questions[currentQuestionIndex]["correctOpt"]) {
      correctAnswers++;
      totalPointsEarned += 10 + _speedBonus(secondsTaken);
    }

    if (currentQuestionIndex < questionDocs.length - 1) {
      setState(() {
        currentQuestionIndex++;
        selectedOption = null;
        _controller.forward(from: 0);
        _startTimer();
      });
    } else {
      _timer?.cancel();
      int scorePercent = ((correctAnswers / questionDocs.length) * 100).round();
      await _finalizeQuiz(scorePercent);
    }
  }

  Future<void> _finalizeQuiz(int scorePercent) async {
    if (_isSubmitting) return;
    _isSubmitting = true;

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final firestore = FirebaseFirestore.instance;
      final completedDoc = firestore
          .collection('users')
          .doc(user.uid)
          .collection('completed_levels')
          .doc('${widget.subject}_${widget.difficulty}');
      final completedSnap = await completedDoc.get();

      if (!completedSnap.exists) {
        await firestore.runTransaction((txn) async {
          final userDoc = firestore.collection('users').doc(user.uid);
          final userSnap = await txn.get(userDoc);
          int oldPoints = userSnap.data()?['totalPoints'] ?? 0;
          txn.set(userDoc, {
            'totalPoints': oldPoints + totalPointsEarned,
          }, SetOptions(merge: true));
          txn.set(completedDoc, {
            'subject': widget.subject,
            'difficulty': widget.difficulty,
            'pointsEarned': totalPointsEarned,
            'timestamp': FieldValue.serverTimestamp(),
          });
        });
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("🎯 Score: $scorePercent% | +$totalPointsEarned pts"),
          backgroundColor: Colors.green,
        ),
      );
      await widget.onQuizCompleted(scorePercent);
      Navigator.pop(context);
    }
  }

  Future<bool> _onWillPop() async {
    final leave = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Leave Quiz?"),
        content: const Text(
          "Leaving will immediately submit the quiz and you won't be able to earn more points.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Stay"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Submit & Leave"),
          ),
        ],
      ),
    );
    if (leave == true) {
      _timer?.cancel();
      int scorePercent = ((correctAnswers / questionDocs.length) * 100).round();
      await _finalizeQuiz(scorePercent);
      return true;
    }
    return false;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!quizStarted) {
      return const Scaffold(
        body: Center(
          child: Text(
            "Waiting to start quiz...",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF1F2243)),
        ),
      );
    }

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          iconTheme: const IconThemeData(color: Colors.white),
          backgroundColor: const Color(0xFF1D1F45),
          title: Text(
            "${widget.subject} Quiz",
            style: const TextStyle(
              color: Colors.white,
              fontFamily: "McLaren",
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Difficulty: ${widget.difficulty}",
                      style: const TextStyle(
                        color: Color(0xFF1F2243),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5D61AC),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.timer,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "$timeLeft s",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                LinearProgressIndicator(
                  value: (currentQuestionIndex + 1) / questionDocs.length,
                  backgroundColor: Colors.grey.shade300,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF5D61AC),
                  ),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(height: 20),
                Text(
                  "Q${currentQuestionIndex + 1}) ${questions[currentQuestionIndex]["mcq"]}",
                  style: const TextStyle(
                    color: Color(0xFF1F2243),
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: "McLaren",
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 25),
                ...questions[currentQuestionIndex]["options"].map<Widget>((
                  option,
                ) {
                  final isSelected = selectedOption == option;
                  return GestureDetector(
                    onTap: () => setState(() => selectedOption = option),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: isSelected
                            ? const Color(0xFF5D61AC)
                            : Colors.grey.shade100,
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF5D61AC)
                              : Colors.grey.shade400,
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF5D61AC),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              option,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF1F2243),
                                fontSize: 16,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      if (selectedOption == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Please select an option first!"),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                        return;
                      }
                      _goToNextQuestion();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1D1F45),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 6,
                    ),
                    child: Text(
                      currentQuestionIndex < questionDocs.length - 1
                          ? "Next"
                          : "Finish",
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
