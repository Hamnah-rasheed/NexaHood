
import 'package:flutter/material.dart';

class ToolkitScreen extends StatefulWidget {
  const ToolkitScreen({super.key});

  @override
  State<ToolkitScreen> createState() => _ToolkitScreenState();
}

class _ToolkitScreenState extends State<ToolkitScreen> {
  // NexaHood Colors
  static const Color olive = Color(0xFF667C45);
  static const Color forest = Color(0xFF373D2E);
  static const Color beige = Color(0xFFF4F0E6);
  static const Color paleGreen = Color(0xFFDCE3C9);

  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature is coming soon!'),
        backgroundColor: forest,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<ToolkitSection> sections = [
      ToolkitSection(
        title: 'Community & Engagement',
        subtitle: 'Connect and participate in your neighborhood.',
        icon: Icons.groups_rounded,
        features: [
          ToolkitFeature(
            title: 'Community Groups',
            description: 'Connect with residents who share your interests.',
            icon: Icons.groups_rounded,
          ),
          ToolkitFeature(
            title: 'Clubs',
            description: 'Explore hobbies, activities and local clubs.',
            icon: Icons.interests_rounded,
          ),
          ToolkitFeature(
            title: 'Events & Activities',
            description: 'Discover upcoming neighborhood events.',
            icon: Icons.event_rounded,
          ),
          ToolkitFeature(
            title: 'Masjid & Prayer',
            description: 'View prayer updates and religious activities.',
            icon: Icons.mosque_rounded,
          ),
        ],
      ),
      ToolkitSection(
        title: 'Neighborhood Services',
        subtitle: 'Find useful services and people around you.',
        icon: Icons.home_repair_service_rounded,
        features: [
          ToolkitFeature(
            title: 'Local Services',
            description: 'Find plumbers, electricians and other helpers.',
            icon: Icons.handyman_rounded,
          ),
          ToolkitFeature(
            title: 'Local Businesses',
            description: 'Discover businesses in your neighborhood.',
            icon: Icons.storefront_rounded,
          ),
          ToolkitFeature(
            title: 'Society Directory',
            description: 'Find useful neighborhood contacts.',
            icon: Icons.contact_phone_rounded,
          ),
        ],
      ),
      ToolkitSection(
        title: 'Society Management',
        subtitle: 'Manage requests and stay informed.',
        icon: Icons.apartment_rounded,
        features: [
          ToolkitFeature(
            title: 'Submit Complaints',
            description: 'Report problems in your neighborhood.',
            icon: Icons.report_problem_rounded,
          ),
          ToolkitFeature(
            title: 'My Complaints',
            description: 'Track the status of your complaints.',
            icon: Icons.assignment_rounded,
          ),
          ToolkitFeature(
            title: 'Request a Guard',
            description: 'Submit a security or guard request.',
            icon: Icons.security_rounded,
          ),
          ToolkitFeature(
            title: 'My Guard Requests',
            description: 'View your previous guard requests.',
            icon: Icons.shield_rounded,
          ),
          ToolkitFeature(
            title: 'Announcements',
            description: 'Read official society announcements.',
            icon: Icons.campaign_rounded,
          ),
        ],
      ),
      ToolkitSection(
        title: 'Marketplace',
        subtitle: 'Buy, sell and explore available properties.',
        icon: Icons.shopping_bag_rounded,
        features: [
          ToolkitFeature(
            title: 'Buy & Sell',
            description: 'Explore items listed by nearby residents.',
            icon: Icons.shopping_cart_rounded,
          ),
          ToolkitFeature(
            title: 'Property Rentals',
            description: 'Discover houses and properties for rent.',
            icon: Icons.house_rounded,
          ),
          ToolkitFeature(
            title: 'My Listings',
            description: 'Manage the items you have listed.',
            icon: Icons.list_alt_rounded,
          ),
        ],
      ),
    ];

    return Scaffold(
      backgroundColor: beige,
      body: SafeArea(
        child: Scrollbar(
          controller: _scrollController,
          thumbVisibility: true,
          thickness: 7,
          radius: const Radius.circular(10),
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: forest,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Toolkit',
                      style: TextStyle(
                        color: forest,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Intro Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: olive,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Your Neighborhood,',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'Made Easier.',
                              style: TextStyle(
                                color: paleGreen,
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 9),
                            Text(
                              'Everything you need to stay connected and manage your community.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 13,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.home_work_rounded,
                        color: paleGreen,
                        size: 58,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),

                const Text(
                  'Explore Services',
                  style: TextStyle(
                    color: forest,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Choose a category to explore its features.',
                  style: TextStyle(
                    color: forest.withValues(alpha: 0.65),
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 20),

                // Toolkit Sections
                ...sections.map((section) {
                  if (section.title == 'Society Management') {
                    return _buildSocietyManagementSection(
                      context,
                      section,
                    );
                  }

                  return _buildSection(context, section);
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Society Management - Updated Design
  Widget _buildSocietyManagementSection(
      BuildContext context,
      ToolkitSection section,
      ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 22),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: paleGreen, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          _buildSectionHeader(section),

          const SizedBox(height: 20),

          // Responsive Feature Cards
          LayoutBuilder(
            builder: (context, constraints) {
              final bool isWide = constraints.maxWidth >= 600;

              final int columns = isWide ? 2 : 1;

              final double spacing = 12;

              final double itemWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) /
                      columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: section.features.map((feature) {
                  return SizedBox(
                    width: itemWidth,
                    height: 126,
                    child: Material(
                      color: beige,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          showComingSoon(context, feature.title);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                feature.icon,
                                color: olive,
                                size: 24,
                              ),

                              const SizedBox(height: 12),

                              Text(
                                feature.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: forest,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Expanded(
                                child: Text(
                                  feature.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: forest.withValues(alpha: 0.65),
                                    fontSize: 11,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  // Other Toolkit Sections - Existing Design
  Widget _buildSection(
      BuildContext context,
      ToolkitSection section,
      ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 22),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: paleGreen,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(section),

          const SizedBox(height: 17),

          LayoutBuilder(
            builder: (context, constraints) {
              final double itemWidth =
                  (constraints.maxWidth - 12) / 2;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: section.features.map((feature) {
                  return SizedBox(
                    width: itemWidth,
                    height: 112,
                    child: Material(
                      color: beige,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          showComingSoon(context, feature.title);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                feature.icon,
                                color: olive,
                                size: 23,
                              ),
                              const SizedBox(height: 9),
                              Text(
                                feature.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: forest,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Expanded(
                                child: Text(
                                  feature.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: forest.withValues(alpha: 0.65),
                                    fontSize: 10,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  // Reusable Section Header
  Widget _buildSectionHeader(ToolkitSection section) {
    return Row(
      children: [
        Container(
          height: 42,
          width: 42,
          decoration: BoxDecoration(
            color: paleGreen,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            section.icon,
            color: olive,
            size: 23,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                section.title,
                style: const TextStyle(
                  color: forest,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                section.subtitle,
                style: TextStyle(
                  color: forest.withValues(alpha: 0.6),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Toolkit Section Model
class ToolkitSection {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<ToolkitFeature> features;

  ToolkitSection({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.features,
  });
}

// Toolkit Feature Model
class ToolkitFeature {
  final String title;
  final String description;
  final IconData icon;

  ToolkitFeature({
    required this.title,
    required this.description,
    required this.icon,
  });
}
