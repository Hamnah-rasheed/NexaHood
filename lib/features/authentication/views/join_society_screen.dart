
import 'package:flutter/material.dart';

import '../models/society_info.dart';
import 'login_screen.dart';
import 'signup_screen.dart';
import 'society_verification_screen.dart';

class JoinSocietyScreen extends StatelessWidget {
  final SocietyInfo society;

  const JoinSocietyScreen({
    super.key,
    required this.society,
  });

  static const Color beige = Color(0xFFF4F0E6);
  static const Color olive = Color(0xFF667C45);
  static const Color sage = Color(0xFFDCE3C9);
  static const Color forest = Color(0xFF373D2E);

  void showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 15,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top bar
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: forest,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.notifications_none,
                          color: forest,
                          size: 25,
                        ),
                        const SizedBox(width: 15),
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: sage,
                          child: const Icon(
                            Icons.person,
                            color: olive,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Join your society',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: forest,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      society.societyName,
                      style: const TextStyle(
                        fontSize: 14,
                        color: olive,
                      ),
                    ),

                    const SizedBox(height: 30),

                    Text(
                      society.societyName,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: forest,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      society.societyAddress,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Society verification complete. Sign in or create '
                          'your account before entering any dashboard.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.6,
                        color: Colors.black54,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Login
                    _buildOptionCard(
                      icon: Icons.login,
                      title: 'Login',
                      subtitle: 'I already have a NexaHood account',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => LoginScreen(
                              society: society,
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 15),

                    // Create Account
                    _buildOptionCard(
                      icon: Icons.person_add_alt_1,
                      title: 'Create Account',
                      subtitle: "I'm new to the community",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SignupScreen(
                              society: society,
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 15),

                    // Change Society
                    _buildOptionCard(
                      icon: Icons.location_on_outlined,
                      title: 'Change society',
                      subtitle: 'Return to society verification',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                            const SocietyVerificationScreen(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 25),

                    // Information box
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: sage.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Your society and role permissions are verified '
                            'in the live service. This is a navigation prototype.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.5,
                          color: forest,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom navigation
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: beige,
                border: Border(
                  top: BorderSide(
                    color: sage.withValues(alpha: 0.7),
                  ),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _BottomNavItem(
                    icon: Icons.home_outlined,
                    label: 'Home',
                  ),
                  _BottomNavItem(
                    icon: Icons.explore_outlined,
                    label: 'Explore',
                  ),
                  _BottomNavItem(
                    icon: Icons.dynamic_feed_outlined,
                    label: 'Feed',
                  ),
                  _BottomNavItem(
                    icon: Icons.bookmark_border,
                    label: 'Saved',
                  ),
                  _BottomNavItem(
                    icon: Icons.person_outline,
                    label: 'Profile',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: sage,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: sage.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: olive,
                size: 23,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: forest,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: olive,
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _BottomNavItem({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: JoinSocietyScreen.forest,
          size: 22,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: JoinSocietyScreen.forest,
          ),
        ),
      ],
    );
  }
}
