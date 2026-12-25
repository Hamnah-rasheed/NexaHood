
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CreatePostScreen extends StatefulWidget {
  final String societyName;

  const CreatePostScreen({
    super.key,
    required this.societyName,
  });

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  static const Color olive = Color(0xFF667C45);
  static const Color forest = Color(0xFF373D2E);
  static const Color beige = Color(0xFFF4F0E6);
  static const Color paleGreen = Color(0xFFDCE3C9);

  final TextEditingController contentController =
  TextEditingController();

  final List<String> categories = [
    'Lost & Found',
    'Recommendations',
    'Discussion',
    'Neighbour Help',
  ];

  String? selectedCategory;
  bool isPublishing = false;

  Future<void> publishPost() async {
    final content = contentController.text.trim();

    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write something before publishing.'),
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in first.'),
        ),
      );
      return;
    }

    setState(() {
      isPublishing = true;
    });

    try {
      // Fetch the logged-in resident's profile.
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final userData = userDoc.data() ?? {};

      final authorName = userData['fullName'] ??
          user.displayName ??
          'NexaHood Resident';

      final society =
          userData['societyName'] ?? widget.societyName;

      final houseAddress = userData['houseAddress'] ??
          userData['houseBlock'] ??
          '';

      // Save the post in Firestore.
      final postRef = await FirebaseFirestore.instance
          .collection('posts')
          .add({
        'userId': user.uid,
        'authorName': authorName,
        'societyName': society,
        'houseAddress': houseAddress,
        'content': content,
        'category': selectedCategory,
        'postType':
        selectedCategory == null ? 'General' : selectedCategory,
        'createdAt': FieldValue.serverTimestamp(),
        'likesCount': 0,
        'likedBy': [],
        'commentsCount': 0,
      });

      debugPrint('Post published successfully: ${postRef.id}');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your post has been published!'),
          backgroundColor: olive,
        ),
      );

      // Close the screen after successful publishing.
      Navigator.pop(context, postRef.id);
    } catch (e) {
      debugPrint('Error publishing post: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not publish post: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isPublishing = false;
        });
      }
    }
  }

  @override
  void dispose() {
    contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: beige,
        foregroundColor: forest,
        elevation: 0,
        title: const Text(
          'Create Post',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: forest,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Share with your neighbourhood',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: forest,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Your post will be shared with residents of ${widget.societyName}.',
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 22),

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: paleGreen),
              ),
              padding: const EdgeInsets.all(15),
              child: TextField(
                controller: contentController,
                maxLines: 8,
                maxLength: 1000,
                decoration: const InputDecoration(
                  hintText:
                  'What would you like to share with your neighbours?',
                  border: InputBorder.none,
                  hintStyle: TextStyle(
                    color: Colors.black45,
                    fontSize: 14,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Choose a category',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: forest,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Optional – you can publish without selecting a category.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 14),

            Wrap(
              spacing: 9,
              runSpacing: 10,
              children: categories.map((category) {
                final isSelected = selectedCategory == category;

                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      selectedCategory =
                      selected ? category : null;
                    });
                  },
                  selectedColor: olive,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : forest,
                    fontWeight: FontWeight.w500,
                  ),
                  side: BorderSide(
                    color: isSelected ? olive : paleGreen,
                  ),
                  showCheckmark: false,
                );
              }).toList(),
            ),

            const SizedBox(height: 12),

            TextButton(
              onPressed: () {
                setState(() {
                  selectedCategory = null;
                });
              },
              child: const Text(
                'Remove category',
                style: TextStyle(color: olive),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: isPublishing ? null : publishPost,
                style: ElevatedButton.styleFrom(
                  backgroundColor: olive,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: isPublishing
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                )
                    : const Text(
                  'Publish Post',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
