
import 'package:flutter/material.dart';

import '../models/society_info.dart';
import 'resident_profile_setup_screen.dart';

class ChooseRoleScreen extends StatefulWidget {
  final SocietyInfo society;

  const ChooseRoleScreen({
    super.key,
    required this.society,
  });

  @override
  State<ChooseRoleScreen> createState() => _ChooseRoleScreenState();
}

class _ChooseRoleScreenState extends State<ChooseRoleScreen> {
  static const Color beige = Color(0xFFF4F0E6);
  static const Color olive = Color(0xFF667C45);
  static const Color sage = Color(0xFFDCE3C9);
  static const Color forest = Color(0xFF373D2E);

  String selectedRole = 'Resident';

  Widget roleCard({
    required String title,
    required String description,
    required IconData icon,
  }) {
    final bool isSelected = selectedRole == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedRole = title;
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? sage : beige,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? olive : const Color(0xFFB8B99F),
            width: isSelected ? 1.4 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: forest,
                  size: 21,
                ),
                const Spacer(),
                Container(
                  width: 19,
                  height: 19,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? olive : Colors.transparent,
                    border: Border.all(
                      color: isSelected ? olive : const Color(0xFFB8B99F),
                    ),
                  ),
                  child: isSelected
                      ? const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 13,
                  )
                      : null,
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: forest,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              description,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ),
          child: Column(
            children: [
              const SizedBox(height: 15),

              Image.asset(
                'assets/images/nexahood_icon.png',
                width: 65,
                height: 65,
              ),

              const SizedBox(height: 25),

              const Text(
                'Choose Your Role',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: forest,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'How will you join the neighborhood?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 35),

              roleCard(
                title: 'Resident',
                description:
                'Connect with neighbours, raise concerns and enjoy life in your society.',
                icon: Icons.home_outlined,
              ),

              const SizedBox(height: 15),

              roleCard(
                title: 'Business Owner',
                description:
                'Showcase your services and build trusted connections with local residents.',
                icon: Icons.storefront_outlined,
              ),

              const SizedBox(height: 28),

              const Text(
                'Select the role that best describes you.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (selectedRole == 'Resident') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ResidentProfileSetupScreen(
                                society: widget.society,
                              ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Business Owner setup will be added later.',
                          ),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: olive,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                'Step 3 of 4 · Your community role',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.black45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
