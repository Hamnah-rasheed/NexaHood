
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../home/views/home_screen.dart';

class ResidentProfileSetupScreen extends StatefulWidget {
  const ResidentProfileSetupScreen({super.key});

  @override
  State<ResidentProfileSetupScreen> createState() =>
      _ResidentProfileSetupScreenState();
}

class _ResidentProfileSetupScreenState
    extends State<ResidentProfileSetupScreen> {
  static const Color beige = Color(0xFFF4F0E6);
  static const Color olive = Color(0xFF667C45);
  static const Color sage = Color(0xFFDCE3C9);
  static const Color forest = Color(0xFF373D2E);

  final nameController = TextEditingController();
  final houseController = TextEditingController();
  final houseNumberController = TextEditingController();
  final phoneController = TextEditingController();

  final ImagePicker imagePicker = ImagePicker();

  Uint8List? profileImage;
  bool isSaving = false;

  static const String societyName = 'Greenwood Residency';

  Future<void> pickProfilePicture() async {
    try {
      final XFile? selectedImage = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 60,
        maxWidth: 400,
        maxHeight: 400,
      );

      if (selectedImage != null) {
        final imageBytes = await selectedImage.readAsBytes();

        if (!mounted) return;

        setState(() {
          profileImage = imageBytes;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to select image. Please try again.'),
        ),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    houseController.dispose();
    houseNumberController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  InputDecoration fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: beige,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: sage),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: sage),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: olive,
          width: 1.5,
        ),
      ),
    );
  }

  Widget fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: forest,
      ),
    );
  }

  Future<void> completeProfile() async {
    if (nameController.text.trim().isEmpty ||
        houseController.text.trim().isEmpty ||
        houseNumberController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields.'),
        ),
      );
      return;
    }

    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in again to continue.'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final String? imageBase64 = profileImage != null
          ? base64Encode(profileImage!)
          : null;

      final Map<String, dynamic> residentData = {
        'uid': user.uid,
        'fullName': nameController.text.trim(),
        'email': user.email ?? '',
        'houseBlock': houseController.text.trim(),
        'houseNumber': houseNumberController.text.trim(),
        'phone': phoneController.text.trim(),
        'societyName': societyName,
        'role': 'Resident',
        'profileImageBase64': imageBase64,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Save resident information in Firestore.
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(residentData, SetOptions(merge: true));

      // Update the Firebase Authentication display name.
      await user.updateDisplayName(nameController.text.trim());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your profile has been saved successfully!'),
          backgroundColor: olive,
        ),
      );

      // Navigate to the Home screen.
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save profile: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 20,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/images/nexahood_icon.png',
                      width: 65,
                      height: 65,
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Center(
                    child: Text(
                      'Make yourself at home',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: forest,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Center(
                    child: Text(
                      'Set up your resident profile.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Verified Society Information
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: sage.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: forest,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                societyName,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: forest,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Verified society · Resident',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Profile Picture
                  Center(
                    child: Column(
                      children: [
                        const Text(
                          'Profile Picture',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: forest,
                          ),
                        ),

                        const SizedBox(height: 10),

                        GestureDetector(
                          onTap: pickProfilePicture,
                          child: Stack(
                            children: [
                              Container(
                                width: 88,
                                height: 88,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: sage.withValues(alpha: 0.55),
                                  border: Border.all(
                                    color: olive,
                                    width: 1.5,
                                  ),
                                ),
                                child: ClipOval(
                                  child: profileImage != null
                                      ? Image.memory(
                                    profileImage!,
                                    width: 88,
                                    height: 88,
                                    fit: BoxFit.cover,
                                  )
                                      : const Icon(
                                    Icons.person_outline_rounded,
                                    size: 42,
                                    color: forest,
                                  ),
                                ),
                              ),

                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: olive,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: beige,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.add_a_photo_outlined,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 6),

                        const Text(
                          'Add a photo (Optional)',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Full Name
                  fieldLabel('Full Name'),
                  const SizedBox(height: 7),
                  TextField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: fieldDecoration('Enter your full name'),
                  ),

                  const SizedBox(height: 18),

                  // House / Flat and House Number
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            fieldLabel('House / Flat'),
                            const SizedBox(height: 7),
                            TextField(
                              controller: houseController,
                              decoration: fieldDecoration('Enter block'),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            fieldLabel('House Number'),
                            const SizedBox(height: 7),
                            TextField(
                              controller: houseNumberController,
                              decoration: fieldDecoration('Number'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Phone Number
                  fieldLabel('Phone Number'),
                  const SizedBox(height: 7),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: fieldDecoration('Enter your phone number'),
                  ),

                  const SizedBox(height: 28),

                  // Complete Profile Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : completeProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: olive,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: sage,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isSaving
                          ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : const Text(
                        'Complete Profile',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Center(
                    child: Text(
                      'Step 4 of 4 · Ready to connect',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.black45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
