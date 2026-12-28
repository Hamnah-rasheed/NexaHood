
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'toolkit_screen.dart';
import 'create_post_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color olive = Color(0xFF667C45);
  static const Color sage = Color(0xFF91A56D);
  static const Color forest = Color(0xFF373D2E);
  static const Color beige = Color(0xFFF4F0E6);
  static const Color paleGreen = Color(0xFFDCE3C9);

  int selectedIndex = 0;

  String selectedFilter = 'For You';
  String selectedCategory = 'All';

  String? profileImageBase64;

  final ScrollController _scrollController = ScrollController();

  final List<String> filters = [
    'For You',
    'Recent',
    'Nearby',
    'Trending',
  ];

  // Dummy community posts.
  final List<Map<String, dynamic>> posts = [
    {
      'name': 'Asma Khalid',
      'block': 'Block B',
      'time': '15 min ago',
      'createdAt': DateTime.now().subtract(
        const Duration(minutes: 15),
      ),
      'distanceKm': 0.8,
      'category': 'Neighbour Help',
      'content':
      'Looking for volunteers to help with a small garden clean-up this weekend. Anyone interested?',
      'likes': 12,
      'comments': 3,
      'initial': 'A',
      'color': Color(0xFFE7D8C4),
    },
    {
      'name': 'Muhammad Ali',
      'block': 'Block A',
      'time': '1 hour ago',
      'createdAt': DateTime.now().subtract(
        const Duration(hours: 1),
      ),
      'distanceKm': 1.4,
      'category': 'Recommendations',
      'content':
      'Can anyone recommend a reliable electrician in our society? Would really appreciate your suggestions!',
      'likes': 8,
      'comments': 4,
      'initial': 'M',
      'color': Color(0xFFDCE3C9),
    },
    {
      'name': 'Sara Ahmed',
      'block': 'Block C',
      'time': '2 hours ago',
      'createdAt': DateTime.now().subtract(
        const Duration(hours: 2),
      ),
      'distanceKm': 2.1,
      'category': 'Lost & Found',
      'content':
      'Found a set of keys near the society park. If anyone has lost them, please contact me.',
      'likes': 5,
      'comments': 2,
      'initial': 'S',
      'color': Color(0xFFE8D9E5),
    },
  ];

  @override
  void initState() {
    super.initState();
    loadResidentProfile();
  }

  // Load the logged-in resident's profile picture from Firestore.
  Future<void> loadResidentProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!mounted) return;

      final data = userDoc.data();

      setState(() {
        profileImageBase64 =
        data?['profileImageBase64'] as String?;
      });
    } catch (e) {
      debugPrint('Could not load profile picture: $e');
    }
  }

  // Convert the saved Base64 profile picture into an image.
  ImageProvider? get residentProfileImage {
    final imageData = profileImageBase64;

    if (imageData == null || imageData.isEmpty) {
      return null;
    }

    try {
      return MemoryImage(base64Decode(imageData));
    } catch (e) {
      debugPrint('Invalid profile picture: $e');
      return null;
    }
  }

  // Apply category and feed filters together.
  List<Map<String, dynamic>> get filteredPosts {
    List<Map<String, dynamic>> result = posts.where((post) {
      final matchesCategory = selectedCategory == 'All' ||
          post['category'] == selectedCategory;

      return matchesCategory;
    }).toList();

    switch (selectedFilter) {
      case 'Recent':
        result.sort(
              (a, b) => (b['createdAt'] as DateTime)
              .compareTo(a['createdAt'] as DateTime),
        );
        break;

      case 'Nearby':
      // Demo distances are used until posts have real GPS coordinates.
        result = result.where((post) {
          final distance =
              (post['distanceKm'] as num?)?.toDouble() ?? 999;

          return distance <= 5;
        }).toList();

        result.sort(
              (a, b) => ((a['distanceKm'] as num?) ?? 999)
              .compareTo((b['distanceKm'] as num?) ?? 999),
        );
        break;

      case 'Trending':
        result.sort((a, b) {
          final engagementA =
              (a['likes'] as int) + (a['comments'] as int);

          final engagementB =
              (b['likes'] as int) + (b['comments'] as int);

          return engagementB.compareTo(engagementA);
        });
        break;

      case 'For You':
      default:
        break;
    }

    return result;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Open Toolkit.
  void openToolkit() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ToolkitScreen(),
      ),
    );
  }

  // Open Profile and refresh the profile picture when returning.
  Future<void> openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );

    if (!mounted) return;

    await loadResidentProfile();
  }

  // Open Create Post screen.
  // Optional arguments automatically open the selected media picker.
  Future<void> openCreatePost({
    bool openPhotoPicker = false,
    bool openVideoPicker = false,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      showComingSoon('Please log in first');
      return;
    }

    String societyName = 'Greenwood Residency';

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final userData = userDoc.data();

      societyName = userData?['societyName'] ?? societyName;
    } catch (e) {
      debugPrint('Could not fetch society name: $e');
    }

    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreatePostScreen(
          societyName: societyName,
          openPhotoPickerOnStart: openPhotoPicker,
          openVideoPickerOnStart: openVideoPicker,
        ),
      ),
    );
  }

  // Coming soon message.
  void showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature coming soon!'),
        backgroundColor: forest,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Header.
  Widget buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'NexaHood',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: forest,
            ),
          ),
        ),

        IconButton(
          onPressed: () => showComingSoon('Notifications'),
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: forest,
            size: 26,
          ),
        ),

        IconButton(
          onPressed: () => showComingSoon('Messages'),
          icon: const Icon(
            Icons.chat_bubble_outline_rounded,
            color: forest,
            size: 25,
          ),
        ),
      ],
    );
  }

  // Create Post section.
  Widget buildCreatePost() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: paleGreen),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Show the uploaded profile picture.
              // If no picture exists, show the default person icon.
              CircleAvatar(
                radius: 20,
                backgroundColor: paleGreen,
                backgroundImage: residentProfileImage,
                child: residentProfileImage == null
                    ? const Icon(
                  Icons.person,
                  color: olive,
                )
                    : null,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: GestureDetector(
                  onTap: () => openCreatePost(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: beige,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: const Text(
                      'Share something with your neighbourhood...',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              buildPostAction(
                Icons.photo_outlined,
                'Photo',
                    () => openCreatePost(openPhotoPicker: true),
              ),

              buildPostAction(
                Icons.videocam_outlined,
                'Video',
                    () => openCreatePost(openVideoPicker: true),
              ),

              buildPostAction(
                Icons.edit_outlined,
                'Post',
                    () => openCreatePost(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Post action buttons.
  Widget buildPostAction(
      IconData icon,
      String label,
      VoidCallback onTap,
      ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 5,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 19,
              color: olive,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: forest,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Main feed filters.
  Widget buildFilterChips() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (context, index) =>
        const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = selectedFilter == filter;

          return ChoiceChip(
            label: Text(filter),
            selected: isSelected,
            onSelected: (selected) {
              setState(() {
                selectedFilter = filter;
              });
            },
            selectedColor: olive,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : forest,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            side: BorderSide(
              color: isSelected ? olive : paleGreen,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            showCheckmark: false,
          );
        },
      ),
    );
  }

  // Category filters.
  Widget buildCategoryChips() {
    final categories = [
      'All',
      'Lost & Found',
      'Recommendations',
      'Discussions',
      'Neighbour Help',
    ];

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (context, index) =>
        const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategory == category;

          return ChoiceChip(
            label: Text(category),
            selected: isSelected,
            onSelected: (selected) {
              if (!selected) return;

              setState(() {
                selectedCategory = category;
              });
            },
            selectedColor: olive,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              fontSize: 11,
              color: isSelected ? Colors.white : forest,
              fontWeight: FontWeight.w600,
            ),
            side: BorderSide(
              color: isSelected ? olive : paleGreen,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            showCheckmark: false,
          );
        },
      ),
    );
  }

  // Dummy post card.
  Widget buildPostCard(Map<String, dynamic> post) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: paleGreen),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: post['color'] as Color,
                child: Text(
                  post['initial'],
                  style: const TextStyle(
                    color: forest,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: forest,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${post['block']}  •  ${post['time']}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                onPressed: () => showComingSoon('Post options'),
                icon: const Icon(
                  Icons.more_horiz,
                  color: forest,
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: paleGreen.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              post['category'],
              style: const TextStyle(
                color: forest,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            post['content'],
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: forest,
            ),
          ),

          const SizedBox(height: 15),
          const Divider(height: 1),
          const SizedBox(height: 10),

          Row(
            children: [
              buildInteractionButton(
                Icons.favorite_border,
                '${post['likes']} Likes',
                    () => showComingSoon('Like'),
              ),

              const SizedBox(width: 20),

              buildInteractionButton(
                Icons.mode_comment_outlined,
                '${post['comments']} Comments',
                    () => showComingSoon('Comments'),
              ),

              const Spacer(),

              IconButton(
                onPressed: () => showComingSoon('Share'),
                icon: const Icon(
                  Icons.share_outlined,
                  size: 19,
                  color: olive,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Like and comment buttons.
  Widget buildInteractionButton(
      IconData icon,
      String label,
      VoidCallback onTap,
      ) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            icon,
            size: 17,
            color: olive,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: forest,
            ),
          ),
        ],
      ),
    );
  }

  // Bottom navigation.
  Widget buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: (index) {
            if (index == 0) {
              setState(() {
                selectedIndex = 0;
              });
              return;
            }

            if (index == 1) {
              setState(() {
                selectedIndex = 1;
              });

              openToolkit();
              return;
            }

            if (index == 4) {
              setState(() {
                selectedIndex = 4;
              });

              openProfile();
              return;
            }

            setState(() {
              selectedIndex = index;
            });

            final names = [
              'Home',
              'Toolkit',
              'Explore',
              'Saved',
              'Profile',
            ];

            showComingSoon(names[index]);
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: olive,
          unselectedItemColor: Colors.grey,
          selectedFontSize: 11,
          unselectedFontSize: 10,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_outlined),
              activeIcon: Icon(Icons.grid_view),
              label: 'Toolkit',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined),
              activeIcon: Icon(Icons.explore),
              label: 'Explore',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bookmark_border),
              activeIcon: Icon(Icons.bookmark),
              label: 'Saved',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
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
        child: Scrollbar(
          controller: _scrollController,
          thumbVisibility: true,
          thickness: 6,
          radius: const Radius.circular(10),
          interactive: true,
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  18,
                  12,
                  18,
                  20,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    buildHeader(),

                    const SizedBox(height: 22),

                    const Text(
                      'Your Neighbourhood',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: forest,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Stay connected with your community.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),

                    const SizedBox(height: 18),

                    buildCreatePost(),

                    const SizedBox(height: 22),

                    buildFilterChips(),

                    const SizedBox(height: 14),

                    buildCategoryChips(),

                    const SizedBox(height: 22),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Community Feed',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: forest,
                          ),
                        ),

                        TextButton(
                          onPressed: () =>
                              showComingSoon('All posts'),
                          child: const Text(
                            'See all',
                            style: TextStyle(
                              color: olive,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    if (filteredPosts.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                          BorderRadius.circular(16),
                          border: Border.all(color: paleGreen),
                        ),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 34,
                              color: olive,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'No posts found',
                              style: TextStyle(
                                color: forest,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Try another feed filter or category.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...filteredPosts.map(buildPostCard),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: buildBottomNavigation(),
    );
  }
}
