import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  // Subject to gradient colors mapping
  List<Color> _getSubjectGradient(String subject) {
    switch (subject.toLowerCase()) {
      case "app development":
        return [const Color(0xffEB0000), const Color(0xffFFD93D)];
      case "data analyst":
        return [const Color(0xff36D1DC), const Color(0xff5B86E5)];
      case "web development":
        return [const Color(0xffA4FF5F), const Color(0xff004D15)];
      case "gen ai":
        return [const Color(0xff6A11CB), const Color(0xff2575FC)];
      case "dot net development":
        return [const Color(0xffF7971E), const Color(0xffFFD200)];
      case "graphic designing":
        return [const Color(0xffFF512F), const Color(0xffDD2476)];
      case "digital marketing":
        return [const Color(0xff11998E), const Color(0xff38EF7D)];
      case "python programming":
        return [const Color(0xffF7971E), const Color(0xffFFD200)];
      default:
        return [Colors.grey, Colors.grey.shade400];
    }
  }

  // Convert number to Roman numeral
  String _toRoman(int number) {
    const romanMap = {
      1000: 'M',
      900: 'CM',
      500: 'D',
      400: 'CD',
      100: 'C',
      90: 'XC',
      50: 'L',
      40: 'XL',
      10: 'X',
      9: 'IX',
      5: 'V',
      4: 'IV',
      1: 'I',
    };
    String result = '';
    int remaining = number;

    romanMap.forEach((value, numeral) {
      while (remaining >= value) {
        result += numeral;
        remaining -= value;
      }
    });

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Completed Levels",
          style: GoogleFonts.mcLaren(color: Colors.white, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF1D1F45),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: const Color(0xFFF5F6FA),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(user?.uid)
            .collection("completed_levels")
            .orderBy("timestamp", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                "No completed levels yet.",
                style: GoogleFonts.mcLaren(fontSize: 16, color: Colors.black54),
              ),
            );
          }

          final levels = snapshot.data!.docs;

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemCount: levels.length,
            itemBuilder: (context, index) {
              final data = levels[index].data() as Map<String, dynamic>;
              final subject = data['subject'] ?? "Unknown";
              final difficulty = data['difficulty'] ?? "Unknown";
              final points = data['pointsEarned'] ?? 0;
              final ts = (data['timestamp'] as Timestamp?)?.toDate();
              final formattedDate = ts != null
                  ? DateFormat("MMM d, yyyy – hh:mm a").format(ts)
                  : "N/A";

              final gradientColors = _getSubjectGradient(subject);

              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: gradientColors.last.withOpacity(0.4),
                      blurRadius: 6,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🔹 Roman numeral Circle
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        child: Text(
                          _toRoman(index + 1),
                          style: GoogleFonts.mcLaren(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),

                      // 🔹 Level Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Subject & Difficulty
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  subject,
                                  style: GoogleFonts.mcLaren(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    difficulty.toUpperCase(),
                                    style: GoogleFonts.mcLaren(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Points Earned
                            Text(
                              "🏆 Points Earned: $points",
                              style: GoogleFonts.mcLaren(
                                fontSize: 14,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),

                            // Completion Date
                            Text(
                              "📅 Completed on $formattedDate",
                              style: GoogleFonts.mcLaren(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
