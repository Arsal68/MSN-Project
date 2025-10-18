import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AchievementsPage extends StatelessWidget {
  AchievementsPage({super.key});

  final user = FirebaseAuth.instance.currentUser;

  final List<String> subjects = [
    "app development",
    "web development",
    "dot net development",
    "data analyst",
    "digital marketing",
    "python programming",
    "gen ai",
    "graphic designing",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FC),
      appBar: AppBar(
        title: Text(
          "Achievements",
          style: GoogleFonts.mcLaren(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1D1F45),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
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

          int totalLevels = 0;
          int completedLevels = 0;
          int expertCompleted = 0;
          int beginnerCompleted = 0;
          int advancedCompleted = 0;
          int subjectsStarted = 0;
          int subjectsFullyCompleted = 0;

          for (var subject in subjects) {
            final subjectData = data[subject] as Map<String, dynamic>? ?? {};
            int subjectCompleted = 0;
            for (var level in [
              "beginner",
              "intermediate",
              "advanced",
              "expert",
            ]) {
              if (subjectData[level] is Map) {
                totalLevels++;
                if (subjectData[level]["completed"] == true) {
                  completedLevels++;
                  subjectCompleted++;
                  if (level == "expert") expertCompleted++;
                  if (level == "beginner") beginnerCompleted++;
                  if (level == "advanced") advancedCompleted++;
                }
              }
            }
            if (subjectCompleted > 0) subjectsStarted++;
            if (subjectCompleted == 4) subjectsFullyCompleted++;
          }

          double completionRate = totalLevels > 0
              ? completedLevels / totalLevels
              : 0.0;

          final achievements = [
            {
              "title": "First Step Taken",
              "desc": "Complete your first beginner level.",
              "unlocked": beginnerCompleted >= 1,
              "icon": "flag",
              "color": "teal",
            },
            {
              "title": "Level Up",
              "desc": "Complete your first advanced level.",
              "unlocked": advancedCompleted >= 1,
              "icon": "trending_up",
              "color": "blueAccent",
            },
            {
              "title": "Expert Explorer",
              "desc": "Complete your first expert level.",
              "unlocked": expertCompleted >= 1,
              "icon": "military_tech",
              "color": "deepPurpleAccent",
            },
            {
              "title": "Halfway Hero",
              "desc": "Complete 50% of all levels.",
              "unlocked": completionRate >= 0.5,
              "icon": "star_half",
              "color": "orange",
            },
            {
              "title": "Completion Champion",
              "desc": "Complete all levels across all subjects.",
              "unlocked": completionRate == 1.0,
              "icon": "workspace_premium",
              "color": "amber",
            },
            {
              "title": "Learning Streak",
              "desc": "Complete levels in 3 different subjects.",
              "unlocked": subjectsStarted >= 3,
              "icon": "local_fire_department",
              "color": "redAccent",
            },
            {
              "title": "Dedicated Learner",
              "desc": "Complete expert levels in 2 subjects.",
              "unlocked": expertCompleted >= 2,
              "icon": "school",
              "color": "indigo",
            },
            {
              "title": "Explorer",
              "desc": "Complete beginner level in 4 subjects.",
              "unlocked": subjectsStarted >= 4,
              "icon": "travel_explore",
              "color": "green",
            },
            {
              "title": "Knowledge Collector",
              "desc": "Complete at least one level in every subject.",
              "unlocked": subjectsStarted == subjects.length,
              "icon": "lightbulb",
              "color": "deepOrange",
            },
            {
              "title": "Ultimate Achiever",
              "desc": "Complete every expert level in all subjects.",
              "unlocked": expertCompleted == subjects.length,
              "icon": "emoji_events",
              "color": "pinkAccent",
            },
            for (var subject in subjects)
              {
                "title": "${_formatSubjectName(subject)} Master",
                "desc":
                    "Complete all 4 levels of ${_formatSubjectName(subject)}.",
                "unlocked": _isSubjectComplete(data[subject]),
                "icon": "workspace_premium",
                "color": "purpleAccent",
              },
          ];

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, // 🌈 3 per row now
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemCount: achievements.length,
            itemBuilder: (context, index) {
              final ach = achievements[index];
              final unlocked = ach["unlocked"] as bool;
              final iconData = _getIcon(ach["icon"] as String);
              final colorData = _getColor(ach["color"] as String);

              return GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      title: Row(
                        children: [
                          Icon(iconData, color: colorData, size: 30),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              ach["title"] as String,
                              style: GoogleFonts.mcLaren(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      content: Text(
                        unlocked
                            ? ach["desc"] as String
                            : "This achievement is locked.",
                        style: GoogleFonts.mcLaren(
                          color: unlocked ? Colors.black : Colors.grey,
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Close"),
                        ),
                      ],
                    ),
                  );
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    color: unlocked ? colorData : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      if (unlocked)
                        BoxShadow(
                          color: colorData.withOpacity(0.7),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(iconData, size: 40, color: Colors.white),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          ach["title"] as String,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.mcLaren(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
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

  static bool _isSubjectComplete(dynamic subjectData) {
    if (subjectData is! Map<String, dynamic>) return false;
    int completed = 0;
    for (var level in ["beginner", "intermediate", "advanced", "expert"]) {
      if (subjectData[level] is Map &&
          subjectData[level]["completed"] == true) {
        completed++;
      }
    }
    return completed == 4;
  }

  static String _formatSubjectName(String subject) {
    return subject
        .split(' ')
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  static IconData _getIcon(String name) {
    switch (name) {
      case "flag":
        return Icons.flag;
      case "trending_up":
        return Icons.trending_up;
      case "military_tech":
        return Icons.military_tech;
      case "star_half":
        return Icons.star_half;
      case "workspace_premium":
        return Icons.workspace_premium;
      case "local_fire_department":
        return Icons.local_fire_department;
      case "school":
        return Icons.school;
      case "travel_explore":
        return Icons.travel_explore;
      case "lightbulb":
        return Icons.lightbulb;
      case "emoji_events":
        return Icons.emoji_events;
      default:
        return Icons.workspace_premium;
    }
  }

  static Color _getColor(String name) {
    switch (name) {
      case "teal":
        return Colors.teal;
      case "blueAccent":
        return Colors.blueAccent;
      case "deepPurpleAccent":
        return Colors.deepPurpleAccent;
      case "orange":
        return Colors.orange;
      case "amber":
        return Colors.amber;
      case "redAccent":
        return Colors.redAccent;
      case "indigo":
        return Colors.indigo;
      case "green":
        return Colors.green;
      case "deepOrange":
        return Colors.deepOrange;
      case "pinkAccent":
        return Colors.pinkAccent;
      case "purpleAccent":
        return Colors.purpleAccent;
      default:
        return Colors.grey;
    }
  }
}
