import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class CreatePostScreen extends StatefulWidget {
  final String societyName;

  // These options allow HomeScreen to open a particular media picker.
  final bool openPhotoPickerOnStart;
  final bool openVideoPickerOnStart;

  const CreatePostScreen({
    super.key,
    required this.societyName,
    this.openPhotoPickerOnStart = false,
    this.openVideoPickerOnStart = false,
  });

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  static const Color olive = Color(0xFF667C45);
  static const Color forest = Color(0xFF373D2E);
  static const Color beige = Color(0xFFF4F0E6);
  static const Color paleGreen = Color(0xFFDCE3C9);

  static const int maxImages = 5;
  static const int maxImageSize = 5 * 1024 * 1024;
  static const int maxVideoSize = 50 * 1024 * 1024;

  final TextEditingController contentController =
  TextEditingController();

  final ImagePicker imagePicker = ImagePicker();

  final List<String> categories = [
    'Lost & Found',
    'Recommendations',
    'Discussions',
    'Neighbour Help',
  ];

  // Selected images and their bytes.
  final List<XFile> selectedImages = [];
  final List<Uint8List> selectedImageBytes = [];

  // Selected video and its bytes.
  XFile? selectedVideo;
  Uint8List? selectedVideoBytes;

  String? selectedCategory;

  bool isPublishing = false;
  bool isPickingImages = false;
  bool isPickingVideo = false;

  @override
  void initState() {
    super.initState();

    // Automatically open the selected picker when coming from HomeScreen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (widget.openPhotoPickerOnStart) {
        pickImages();
      } else if (widget.openVideoPickerOnStart) {
        pickVideo();
      }
    });
  }

  // ---------------------------------------------------------
  // PICK IMAGES
  // ---------------------------------------------------------

  Future<void> pickImages() async {
    if (isPickingImages || isPublishing || isPickingVideo) {
      return;
    }

    final remainingSlots = maxImages - selectedImages.length;

    if (remainingSlots <= 0) {
      showMessage('You can add up to $maxImages photos.');
      return;
    }

    setState(() {
      isPickingImages = true;
    });

    try {
      final pickedFiles = await imagePicker.pickMultiImage(
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (pickedFiles.isEmpty) return;

      final filesToAdd = pickedFiles.take(remainingSlots).toList();

      for (final file in filesToAdd) {
        final bytes = await file.readAsBytes();

        if (bytes.length > maxImageSize) {
          if (mounted) {
            showMessage(
              '${file.name} is larger than 5 MB and was skipped.',
            );
          }
          continue;
        }

        if (!mounted) return;

        setState(() {
          selectedImages.add(file);
          selectedImageBytes.add(bytes);
        });
      }

      if (pickedFiles.length > remainingSlots && mounted) {
        showMessage(
          'Only $maxImages photos can be added to one post.',
        );
      }
    } catch (e) {
      if (mounted) {
        showMessage('Could not select photos: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          isPickingImages = false;
        });
      }
    }
  }

  // Remove a selected image.
  void removeImage(int index) {
    setState(() {
      selectedImages.removeAt(index);
      selectedImageBytes.removeAt(index);
    });
  }

  // ---------------------------------------------------------
  // PICK VIDEO
  // ---------------------------------------------------------

  Future<void> pickVideo() async {
    if (isPickingVideo || isPublishing || isPickingImages) {
      return;
    }

    setState(() {
      isPickingVideo = true;
    });

    try {
      final XFile? pickedFile = await imagePicker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 2),
      );

      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();

      if (bytes.length > maxVideoSize) {
        if (mounted) {
          showMessage(
            'Video is larger than 50 MB. Please select a smaller video.',
          );
        }
        return;
      }

      if (!mounted) return;

      setState(() {
        selectedVideo = pickedFile;
        selectedVideoBytes = bytes;
      });
    } catch (e) {
      if (mounted) {
        showMessage('Could not select video: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          isPickingVideo = false;
        });
      }
    }
  }

  // Remove selected video.
  void removeVideo() {
    setState(() {
      selectedVideo = null;
      selectedVideoBytes = null;
    });
  }

  // ---------------------------------------------------------
  // MESSAGES
  // ---------------------------------------------------------

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ---------------------------------------------------------
  // UPLOAD IMAGES TO FIREBASE STORAGE
  // ---------------------------------------------------------

  Future<List<String>> uploadImages(
      String userId,
      String postId,
      ) async {
    final List<String> imageUrls = [];

    for (int i = 0; i < selectedImages.length; i++) {
      final image = selectedImages[i];

      final fileName =
          '${DateTime.now().microsecondsSinceEpoch}_${i}_${image.name}';
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('posts')
          .child(userId)
          .child(postId)
          .child('images')
          .child(fileName);

      final metadata = SettableMetadata(
        contentType: image.mimeType ?? 'image/jpeg',
      );

      final uploadTask = await storageRef.putData(
        selectedImageBytes[i],
        metadata,
      );

      final downloadUrl = await uploadTask.ref.getDownloadURL();

      imageUrls.add(downloadUrl);
    }

    return imageUrls;
  }

  // ---------------------------------------------------------
  // UPLOAD VIDEO TO FIREBASE STORAGE
  // ---------------------------------------------------------

  Future<String?> uploadVideo(
      String userId,
      String postId,
      ) async {
    if (selectedVideo == null || selectedVideoBytes == null) {
      return null;
    }

    final video = selectedVideo!;

    final fileName =
        '${DateTime.now().microsecondsSinceEpoch}_${video.name}';

    final storageRef = FirebaseStorage.instance
        .ref()
        .child('posts')
        .child(userId)
        .child(postId)
        .child('videos')
        .child(fileName);

    final metadata = SettableMetadata(
      contentType: video.mimeType ?? 'video/mp4',
    );

    final uploadTask = await storageRef.putData(
      selectedVideoBytes!,
      metadata,
    );

    final downloadUrl = await uploadTask.ref.getDownloadURL();

    return downloadUrl;
  }

  // ---------------------------------------------------------
  // PUBLISH POST
  // ---------------------------------------------------------

  Future<void> publishPost() async {
    final content = contentController.text.trim();

    // A post must contain text, a photo, or a video.
    if (content.isEmpty &&
        selectedImages.isEmpty &&
        selectedVideo == null) {
      showMessage(
        'Please write something or add a photo or video.',
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      showMessage('Please log in first.');
      return;
    }

    setState(() {
      isPublishing = true;
    });

    try {
      // Get resident information.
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

      // Create Firestore document first to get its ID.
      final postRef =
      FirebaseFirestore.instance.collection('posts').doc();

      // Upload selected images.
      final imageUrls = await uploadImages(
        user.uid,
        postRef.id,
      );

      // Upload selected video.
      final videoUrl = await uploadVideo(
        user.uid,
        postRef.id,
      );

      // Determine the media type.
      String mediaType = 'text';

      if (imageUrls.isNotEmpty && videoUrl != null) {
        mediaType = 'mixed';
      } else if (imageUrls.isNotEmpty) {
        mediaType = 'image';
      } else if (videoUrl != null) {
        mediaType = 'video';
      }

      // Save post information in Firestore.
      await postRef.set({
        'userId': user.uid,
        'authorName': authorName,
        'societyName': society,
        'houseAddress': houseAddress,
        'content': content,
        'category': selectedCategory,
        'postType': selectedCategory ?? 'General',

        // Media information.
        'imageUrls': imageUrls,
        'videoUrl': videoUrl,
        'videoUrls': videoUrl == null ? [] : [videoUrl],
        'mediaType': mediaType,

        // Engagement information.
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

  // ---------------------------------------------------------
  // PHOTO PREVIEW
  // ---------------------------------------------------------

  Widget buildSelectedImages() {
    if (selectedImages.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: List.generate(selectedImages.length, (index) {
        return Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(
                selectedImageBytes[index],
                width: 105,
                height: 105,
                fit: BoxFit.cover,
              ),
            ),

            Positioned(
              top: 5,
              right: 5,
              child: InkWell(
                onTap: isPublishing
                    ? null
                    : () => removeImage(index),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  // ---------------------------------------------------------
  // VIDEO PREVIEW TILE
  // ---------------------------------------------------------

  Widget buildSelectedVideo() {
    if (selectedVideo == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: paleGreen),
      ),
      child: Row(
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: paleGreen,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.play_circle_fill_rounded,
              color: olive,
              size: 34,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Video selected',
                  style: TextStyle(
                    color: forest,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  selectedVideo!.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: isPublishing ? null : removeVideo,
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // MEDIA PICKER BUTTON
  // ---------------------------------------------------------

  Widget buildMediaButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isLoading = false,
  }) {
    return Expanded(
      child: InkWell(
        onTap: isPublishing ||
            isPickingImages ||
            isPickingVideo
            ? null
            : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: beige,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: paleGreen),
          ),
          child: Column(
            children: [
              if (isLoading)
                const SizedBox(
                  width: 23,
                  height: 23,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: olive,
                  ),
                )
              else
                Icon(
                  icon,
                  color: olive,
                  size: 25,
                ),

              const SizedBox(height: 6),

              Text(
                label,
                style: const TextStyle(
                  color: forest,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // BUILD SCREEN
  // ---------------------------------------------------------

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

            const SizedBox(height: 22),

            // Post content.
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

            const SizedBox(height: 22),

            // Media heading.
            const Text(
              'Add photos or video',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: forest,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Add up to 5 photos and 1 video to your post.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 14),

            // Photo and video selection buttons.
            Row(
              children: [
                buildMediaButton(
                  icon: Icons.add_photo_alternate_outlined,
                  label: 'Add Photos',
                  onTap: pickImages,
                  isLoading: isPickingImages,
                ),

                const SizedBox(width: 12),

                buildMediaButton(
                  icon: Icons.video_library_outlined,
                  label: 'Add Video',
                  onTap: pickVideo,
                  isLoading: isPickingVideo,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Selected image count.
            Row(
              children: [
                const Text(
                  'Selected photos',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: forest,
                  ),
                ),

                const SizedBox(width: 7),

                Text(
                  '(${selectedImages.length}/$maxImages)',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            buildSelectedImages(),

            // Selected video preview.
            buildSelectedVideo(),

            const SizedBox(height: 25),

            // Category heading.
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

            // Category selection.
            Wrap(
              spacing: 9,
              runSpacing: 10,
              children: categories.map((category) {
                final isSelected =
                    selectedCategory == category;

                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: isPublishing
                      ? null
                      : (selected) {
                    setState(() {
                      selectedCategory =
                      selected ? category : null;
                    });
                  },
                  selectedColor: olive,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : forest,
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
              onPressed: isPublishing
                  ? null
                  : () {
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

            // Publish button.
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
                    ? const Row(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                    SizedBox(width: 12),
                    Text('Publishing...'),
                  ],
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