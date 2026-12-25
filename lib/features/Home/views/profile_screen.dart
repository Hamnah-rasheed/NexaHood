
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

import '../../authentication/views/login_screen.dart';

// ======================================================
// PROFILE SCREEN
// ======================================================

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const Color olive = Color(0xFF667C45);
  static const Color forest = Color(0xFF373D2E);
  static const Color beige = Color(0xFFF4F0E6);
  static const Color paleGreen = Color(0xFFDCE3C9);

  ImageProvider? getImage(String? imageData) {
    if (imageData == null || imageData.isEmpty) return null;

    try {
      return MemoryImage(base64Decode(imageData));
    } catch (_) {
      return null;
    }
  }

  Future<void> logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();

      if (!context.mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
            (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to log out: $e')),
      );
    }
  }

  void showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature coming soon!'),
        backgroundColor: forest,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 20),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: forest,
        ),
      ),
    );
  }

  Widget menuTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          color: iconColor ?? olive,
          size: 22,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: textColor ?? forest,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: Colors.black45,
        ),
      ),
    );
  }

  Widget informationTile(
      IconData icon,
      String title,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: olive, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? 'Not provided' : value,
                  style: const TextStyle(
                    fontSize: 13,
                    color: forest,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please log in again.')),
      );
    }

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: beige,
        elevation: 0,
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: forest,
            fontWeight: FontWeight.bold,
          ),
        ),
        automaticallyImplyLeading: true,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: olive),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load your profile.'),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text('Profile information not found.'),
            );
          }

          final data = snapshot.data!.data()!;

          final name = data['fullName']?.toString() ?? 'Resident';
          final email = data['email']?.toString() ?? user.email ?? '';
          final about = data['about']?.toString() ?? '';
          final phone = data['phone']?.toString() ?? '';
          final houseNumber = data['houseNumber']?.toString() ?? '';
          final society = data['societyName']?.toString() ?? 'My Society';

          final image = getImage(
            data['profileImageBase64']?.toString(),
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // PROFILE HEADER
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: paleGreen,
                        backgroundImage: image,
                        child: image == null
                            ? const Icon(
                          Icons.person,
                          color: olive,
                          size: 48,
                        )
                            : null,
                      ),
                      const SizedBox(height: 13),
                      Text(
                        name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: forest,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        email,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: paleGreen,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_user,
                              size: 15,
                              color: olive,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Verified Resident',
                              style: TextStyle(
                                color: forest,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditProfileScreen(
                                  initialData: data,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit Profile'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: olive,
                            side: const BorderSide(color: olive),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ABOUT
                sectionTitle('About Me'),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    about.isEmpty
                        ? 'You haven\'t added an introduction yet.'
                        : about,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: about.isEmpty ? Colors.black45 : forest,
                    ),
                  ),
                ),

                // PERSONAL INFORMATION
                sectionTitle('Personal Information'),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      informationTile(
                        Icons.phone_outlined,
                        'Phone Number',
                        phone,
                      ),
                      informationTile(
                        Icons.home_outlined,
                        'House / Flat Number',
                        houseNumber,
                      ),
                      informationTile(
                        Icons.location_on_outlined,
                        'My Society',
                        society,
                      ),
                    ],
                  ),
                ),

                // MY ACTIVITY
                sectionTitle('My Activity'),

                menuTile(
                  icon: Icons.article_outlined,
                  title: 'My Posts',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyPostsScreen(),
                      ),
                    );
                  },
                ),

                menuTile(
                  icon: Icons.bookmark_border,
                  title: 'Saved Posts',
                  onTap: () => showComingSoon(context, 'Saved Posts'),
                ),

                menuTile(
                  icon: Icons.apartment_outlined,
                  title: 'My Society',
                  onTap: () => showComingSoon(context, 'My Society'),
                ),

                // SETTINGS
                sectionTitle('Settings'),

                menuTile(
                  icon: Icons.notifications_none,
                  title: 'Notifications',
                  onTap: () => showComingSoon(context, 'Notifications'),
                ),

                menuTile(
                  icon: Icons.security_outlined,
                  title: 'Privacy & Security',
                  onTap: () =>
                      showComingSoon(context, 'Privacy & Security'),
                ),

                menuTile(
                  icon: Icons.help_outline,
                  title: 'Help & Support',
                  onTap: () => showComingSoon(context, 'Help & Support'),
                ),

                const SizedBox(height: 12),

                // LOGOUT
                menuTile(
                  icon: Icons.logout,
                  title: 'Log Out',
                  iconColor: Colors.red,
                  textColor: Colors.red,
                  onTap: () => showDialog(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Log Out'),
                      content: const Text(
                        'Are you sure you want to log out of NexaHood?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            logout(context);
                          },
                          child: const Text(
                            'Log Out',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const Center(
                  child: Text(
                    'NexaHood · Your neighbourhood, connected.',
                    style: TextStyle(
                      color: Colors.black45,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ======================================================
// EDIT PROFILE SCREEN
// ======================================================

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> initialData;

  const EditProfileScreen({
    super.key,
    required this.initialData,
  });

  @override
  State<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const Color olive = Color(0xFF667C45);
  static const Color forest = Color(0xFF373D2E);
  static const Color beige = Color(0xFFF4F0E6);
  static const Color paleGreen = Color(0xFFDCE3C9);

  late final TextEditingController nameController;
  late final TextEditingController phoneController;
  late final TextEditingController houseController;
  late final TextEditingController aboutController;

  final ImagePicker picker = ImagePicker();

  Uint8List? selectedImage;
  String? existingImage;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.initialData['fullName']?.toString() ?? '',
    );

    phoneController = TextEditingController(
      text: widget.initialData['phone']?.toString() ?? '',
    );

    houseController = TextEditingController(
      text: widget.initialData['houseNumber']?.toString() ?? '',
    );

    aboutController = TextEditingController(
      text: widget.initialData['about']?.toString() ?? '',
    );

    existingImage =
        widget.initialData['profileImageBase64']?.toString();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    houseController.dispose();
    aboutController.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    try {
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 60,
        maxWidth: 400,
        maxHeight: 400,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        selectedImage = bytes;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to select image.'),
        ),
      );
    }
  }

  Future<void> saveChanges() async {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        houseController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields.'),
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() {
      isSaving = true;
    });

    try {
      final Map<String, dynamic> updatedData = {
        'fullName': nameController.text.trim(),
        'phone': phoneController.text.trim(),
        'houseNumber': houseController.text.trim(),
        'about': aboutController.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (selectedImage != null) {
        updatedData['profileImageBase64'] =
            base64Encode(selectedImage!);
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update(updatedData);

      await user.updateDisplayName(nameController.text.trim());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: olive,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to update profile: $e'),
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
    ImageProvider? imageProvider;

    try {
      if (selectedImage != null) {
        imageProvider = MemoryImage(selectedImage!);
      } else if (existingImage != null && existingImage!.isNotEmpty) {
        imageProvider = MemoryImage(base64Decode(existingImage!));
      }
    } catch (_) {
      imageProvider = null;
    }

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: beige,
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            color: forest,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: forest),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PROFILE IMAGE
            Center(
              child: GestureDetector(
                onTap: pickImage,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: paleGreen,
                      backgroundImage: imageProvider,
                      child: imageProvider == null
                          ? const Icon(
                        Icons.person,
                        size: 48,
                        color: olive,
                      )
                          : null,
                    ),
                    const Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: olive,
                        child: Icon(
                          Icons.camera_alt,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            buildLabel('Full Name'),
            buildField(nameController, 'Enter your name'),

            buildLabel('Phone Number'),
            buildField(
              phoneController,
              'Enter your phone number',
              keyboardType: TextInputType.phone,
            ),

            buildLabel('House / Flat Number'),
            buildField(
              houseController,
              'Enter house or flat number',
            ),

            buildLabel('About (Optional)'),
            TextField(
              controller: aboutController,
              maxLines: 4,
              maxLength: 250,
              textCapitalization: TextCapitalization.sentences,
              decoration: fieldDecoration(
                'Tell your neighbours a little about yourself...',
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isSaving ? null : saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: olive,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isSaving
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                )
                    : const Text(
                  'Save Changes',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 17, bottom: 7),
      child: Text(
        text,
        style: const TextStyle(
          color: forest,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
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
        borderSide: const BorderSide(color: paleGreen),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: paleGreen),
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

  Widget buildField(
      TextEditingController controller,
      String hint, {
        TextInputType keyboardType = TextInputType.text,
      }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: fieldDecoration(hint),
    );
  }
}

// ======================================================
// MY POSTS SCREEN
// ======================================================

class MyPostsScreen extends StatelessWidget {
  const MyPostsScreen({super.key});

  static const Color olive = Color(0xFF667C45);
  static const Color forest = Color(0xFF373D2E);
  static const Color beige = Color(0xFFF4F0E6);
  static const Color paleGreen = Color(0xFFDCE3C9);

  String formatDate(dynamic createdAt) {
    if (createdAt == null) {
      return 'Just now';
    }

    if (createdAt is Timestamp) {
      final date = createdAt.toDate().toLocal();

      return '${date.day}/${date.month}/${date.year}';
    }

    return '';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please log in again.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: beige,
        foregroundColor: forest,
        elevation: 0,
        title: const Text(
          'My Posts',
          style: TextStyle(
            color: forest,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('posts')
            .where('userId', isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: olive),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load your posts.'),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.article_outlined,
                      size: 65,
                      color: olive.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'No Posts Yet',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: forest,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'The posts you publish in your neighbourhood '
                          'will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final documents = snapshot.data!.docs.toList();

          // Sort newest posts first.
          documents.sort((a, b) {
            final aTime = a.data()['createdAt'];
            final bTime = b.data()['createdAt'];

            final aDate = aTime is Timestamp
                ? aTime.toDate()
                : DateTime.fromMillisecondsSinceEpoch(0);

            final bDate = bTime is Timestamp
                ? bTime.toDate()
                : DateTime.fromMillisecondsSinceEpoch(0);

            return bDate.compareTo(aDate);
          });

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: Text(
                  'Your published posts (${documents.length})',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: forest,
                  ),
                ),
              ),

              ...documents.map((document) {
                final post = document.data();

                final authorName =
                    post['authorName']?.toString() ?? 'Resident';

                final content =
                    post['content']?.toString() ?? '';

                final category =
                    post['category']?.toString() ?? '';

                final houseAddress =
                    post['houseAddress']?.toString() ?? '';

                final likesCount = post['likesCount'] is num
                    ? (post['likesCount'] as num).toInt()
                    : 0;

                final commentsCount = post['commentsCount'] is num
                    ? (post['commentsCount'] as num).toInt()
                    : 0;

                final date = formatDate(post['createdAt']);

                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: paleGreen),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // AUTHOR INFORMATION
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 20,
                            backgroundColor: paleGreen,
                            child: Icon(
                              Icons.person,
                              color: olive,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  authorName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: forest,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  houseAddress.isEmpty
                                      ? date
                                      : '$houseAddress · $date',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (category.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: paleGreen,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Text(
                                category,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: forest,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      // POST CONTENT
                      Text(
                        content,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: forest,
                        ),
                      ),

                      const SizedBox(height: 15),

                      const Divider(color: paleGreen),

                      // LIKES AND COMMENTS COUNTS
                      Row(
                        children: [
                          const Icon(
                            Icons.favorite_border,
                            size: 19,
                            color: olive,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$likesCount Likes',
                            style: const TextStyle(
                              fontSize: 12,
                              color: forest,
                            ),
                          ),
                          const SizedBox(width: 22),
                          const Icon(
                            Icons.chat_bubble_outline,
                            size: 18,
                            color: olive,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$commentsCount Comments',
                            style: const TextStyle(
                              fontSize: 12,
                              color: forest,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
