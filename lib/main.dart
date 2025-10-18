import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:msn_project/login/landing_page.dart';
import 'package:provider/provider.dart';

import 'package:msn_project/provider/subject_provider.dart';
import 'package:msn_project/login/login_page.dart';
import 'package:msn_project/user_end/dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    // 🔹 Web initialization requires FirebaseOptions
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyBz8oD12yBHDrO7g7xXxFxAeRRepVZWP1A",
        authDomain: "msn-project-2e280.firebaseapp.com",
        projectId: "msn-project-2e280",
        storageBucket: "msn-project-2e280.firebasestorage.app",
        messagingSenderId: "608843044150",
        appId: "1:608843044150:web:259e7ac75fa4ce81764f97",
      ),
    );
  } else {
    // 🔹 Mobile (Android/iOS) initialization
    await Firebase.initializeApp();
  }

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => SubjectProvider())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const Dashboard(); // ✅ Dashboard now sees SubjectProvider
        } else {
          return const LandingPage();
        }
      },
    );
  }
}
