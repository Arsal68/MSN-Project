import 'package:flutter/material.dart';
import 'package:msn_project/login/login_page.dart';
import 'package:msn_project/login/landing_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  var viewpass = true;
  bool isLoading = false;
  final username = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final phone = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final List<String> subjects = [
    "app dev",
    "data analysis",
    "digital marketing",
    "python programming",
    "dot net",
    "gen ai",
    "web dev",
    "graphic designing",
  ];

  @override
  void dispose() {
    username.dispose();
    email.dispose();
    password.dispose();
    phone.dispose();
    super.dispose();
  }

  Future<void> signupUser() async {
    try {
      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: email.text.trim(),
            password: password.text.trim(),
          );

      final uid = userCredential.user!.uid;

      await FirebaseFirestore.instance.collection("users").doc(uid).set({
        'username': username.text.trim(),
        'userid': uid,
        'email': email.text.trim(),
        'phone': phone.text.trim(),
        'avatar': 'school',
        'progress': 0,
        'badges': [],
        'certificates': [],
        'totalPoints': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      for (String subject in subjects) {
        await FirebaseFirestore.instance
            .collection("users")
            .doc(uid)
            .collection("subjects")
            .doc(subject)
            .set({
              "unlockedLevels": ["beginner"],
            });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User account created successfully!')),
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
        );
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'weak-password':
          errorMessage = 'The password provided is too weak.';
          break;
        case 'email-already-in-use':
          errorMessage = 'An account already exists for this email.';
          break;
        case 'invalid-email':
          errorMessage = 'The email address is not valid.';
          break;
        default:
          errorMessage = e.message ?? 'Signup failed';
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage)));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Something went wrong')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 29, 31, 69),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LandingPage()),
                );
              },
              child: Image.asset(
                "assets/images/logo.png",
                width: 200,
                height: 200,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Card(
                elevation: 60,
                child: Container(
                  width: 350,
                  height: 450,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 29, 31, 69),
                    border: Border.all(
                      width: 2,
                      color: const Color.fromARGB(255, 207, 28, 50),
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "SignUp",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontFamily: "Mclaren",
                            ),
                          ),
                          const SizedBox(height: 15),

                          TextFormField(
                            controller: username,
                            style: const TextStyle(color: Colors.white),
                            decoration: _inputDecoration(
                              label: "Username",
                              icon: Icons.account_box,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter a username';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 15),

                          TextFormField(
                            controller: email,
                            style: const TextStyle(color: Colors.white),
                            decoration: _inputDecoration(
                              label: "Email",
                              icon: Icons.email,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter an email';
                              }
                              if (!RegExp(
                                r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                              ).hasMatch(value)) {
                                return 'Enter a valid email address';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 15),

                          TextFormField(
                            controller: phone,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: Colors.white),
                            decoration: _inputDecoration(
                              label: "Phone Number",
                              icon: Icons.phone,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter a phone number';
                              }
                              if (!RegExp(
                                r'^0\d{10}$',
                              ).hasMatch(value.trim())) {
                                return 'Phone must be 11 digits, start with 0, no dashes';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 15),

                          TextFormField(
                            controller: password,
                            style: const TextStyle(color: Colors.white),
                            decoration: _inputDecoration(
                              label: "Password",
                              icon: Icons.lock,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  viewpass
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: const Color.fromARGB(255, 207, 28, 50),
                                ),
                                onPressed: () {
                                  setState(() {
                                    viewpass = !viewpass;
                                  });
                                },
                              ),
                            ),
                            obscureText: viewpass,
                            validator: (value) {
                              if (value == null || value.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 15),

                          ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () async {
                                    if (formKey.currentState!.validate()) {
                                      setState(() => isLoading = true);
                                      await signupUser();
                                      if (mounted) {
                                        setState(() => isLoading = false);
                                      }
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color.fromARGB(
                                255,
                                207,
                                28,
                                50,
                              ),
                              foregroundColor: Colors.white,
                              elevation: 30,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : const Text(
                                    "Sign up",
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: Colors.white,
                                      fontFamily: "Mclaren",
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                );
              },
              child: const Text(
                "Already have an account?\nLogin here",
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white,
                  fontFamily: "Mclaren",
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: Color.fromARGB(255, 207, 28, 50),
          width: 2,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: Color.fromARGB(255, 255, 234, 0),
          width: 3,
        ),
      ),
      prefixIcon: Icon(
        icon,
        size: 30,
        color: const Color.fromARGB(255, 207, 28, 50),
      ),
      suffixIcon: suffixIcon,
    );
  }
}
