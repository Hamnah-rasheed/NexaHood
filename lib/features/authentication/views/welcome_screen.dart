
import 'package:flutter/material.dart';
import 'society_verification_screen.dart';
import 'login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const Color olive = Color(0xFF667C45);
  static const Color beige = Color(0xFFF4F0E6);
  static const Color forest = Color(0xFF373D2E);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenHeight = constraints.maxHeight;

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: screenHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 12),

                      Image.asset(
                        'assets/images/nexahood_icon.png',
                        width: 85,
                        height: 85,
                        fit: BoxFit.contain,
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Your Neighborhood,\nYour Community',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: forest,
                          height: 1.25,
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'Connect with neighbours, discover local\n'
                            'services and make your community a\n'
                            'better place.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF555555),
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 12),

                      SizedBox(
                        height: screenHeight * 0.32,
                        width: double.infinity,
                        child: Center(
                          child: Image.asset(
                            'assets/images/welcome_illustration.png',
                            width: 420,
                            height: 340,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Get Started
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                const SocietyVerificationScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: olive,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Get Started',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Login
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginScreen(),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: olive,
                            side: const BorderSide(
                              color: olive,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Login',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        'Terms of Service  •  Privacy Policy',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF777777),
                        ),
                      ),

                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
