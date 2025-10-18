import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Color primary = const Color(0xFF1F2243);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        backgroundColor: primary,
        centerTitle: true,
        title: Text(
          'Leaderboard',
          style: GoogleFonts.mcLaren(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 2,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .orderBy('totalPoints', descending: true)
            .limit(10)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF1F2243)),
            );
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading leaderboard'));
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return Center(
              child: Text(
                'No players yet!',
                style: GoogleFonts.mcLaren(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 8,
                    ),
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: Text('Rank', style: _headerStyle),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text('Player', style: _headerStyle),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'Points',
                            style: _headerStyle,
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.separated(
                      itemCount: docs.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final data = docs[index].data() as Map<String, dynamic>;
                        final username = data['username'] ?? 'Unknown';
                        final totalPoints = data['totalPoints'] ?? 0;

                        Widget rankWidget;
                        if (index == 0) {
                          rankWidget = const Icon(
                            Icons.emoji_events,
                            color: Colors.amber,
                          );
                        } else if (index == 1) {
                          rankWidget = const Icon(
                            Icons.emoji_events,
                            color: Colors.grey,
                          );
                        } else if (index == 2) {
                          rankWidget = const Icon(
                            Icons.emoji_events,
                            color: Color(0xFFCD7F32),
                          ); // bronze
                        } else {
                          rankWidget = Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primary,
                            ),
                          );
                        }

                        final rowColor = index.isEven
                            ? Colors.grey.shade100
                            : Colors.white;

                        return Container(
                          color: rowColor,
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 8,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 1,
                                child: Center(child: rankWidget),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  username,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                    color: primary,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  '$totalPoints pts',
                                  style: GoogleFonts.mcLaren(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                    color: primary,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

TextStyle _headerStyle = GoogleFonts.mcLaren(
  color: Colors.white,
  fontWeight: FontWeight.bold,
  fontSize: 16,
);
