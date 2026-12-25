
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

  final ScrollController _scrollController = ScrollController();

  final List<String> filters = [
    'For You',
    'Recent',
    'Nearby',
    'Trending',
  ];

  // Original dummy community posts.
  final List<Map<String, dynamic>> posts = [
    {
      'name': 'Asma Khalid',
      'block': 'Block B',
      'time': '15 min ago',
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

  // Open Profile.
  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );
  }

  // Open Create Post screen.
  Future<void> openCreatePost() async {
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
        ),
      ),
    );

    // New posts are not inserted into the dummy Community Feed.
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'NexaHood',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: forest,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: const [
                  Icon(
                    Icons.location_on_outlined,
                    size: 15,
                    color: olive,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Greenwood Residency',
                    style: TextStyle(
                      fontSize: 13,
                      color: forest,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Notifications.
        IconButton(
          onPressed: () => showComingSoon('Notifications'),
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: forest,
            size: 26,
          ),
        ),

        // Messages.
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
        border: Border.all(
          color: paleGreen,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: paleGreen,
                child: Icon(
                  Icons.person,
                  color: olive,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: openCreatePost,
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
          const Divider(height: 1),
          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              buildPostAction(
                Icons.photo_outlined,
                'Photo',
                    () => showComingSoon('Photo upload'),
              ),
              buildPostAction(
                Icons.videocam_outlined,
                'Video',
                    () => showComingSoon('Video upload'),
              ),
              buildPostAction(
                Icons.edit_outlined,
                'Post',
                openCreatePost,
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

  // Filter chips.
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

  // Category chips.
  Widget buildCategoryChips() {
    final categories = [
      'Lost & Found',
      'Recommendations',
      'Discussions',
      'Neighbour Help',
    ];

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (context, index) =>
        const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: paleGreen.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              categories[index],
              style: const TextStyle(
                fontSize: 11,
                color: forest,
                fontWeight: FontWeight.w500,
              ),
            ),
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
        border: Border.all(
          color: paleGreen,
        ),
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

            // Home
            if (index == 0) {
              setState(() {
                selectedIndex = 0;
              });
              return;
            }

            // Toolkit
            if (index == 1) {
              setState(() {
                selectedIndex = 1;
              });

              openToolkit();
              return;
            }

            // Profile
            if (index == 4) {
              openProfile();
              return;
            }

            // Explore and Saved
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

                    // Only original dummy posts are displayed.
                    ...posts.map(buildPostCard),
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
