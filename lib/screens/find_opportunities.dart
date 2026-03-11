import 'package:flutter/material.dart';

class FindOpportunitiesScreen extends StatefulWidget {
  const FindOpportunitiesScreen({super.key});

  @override
  State<FindOpportunitiesScreen> createState() => _FindOpportunitiesScreenState();
}

class _FindOpportunitiesScreenState extends State<FindOpportunitiesScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController(text: "Flutter Developer");
  String selectedFilter = "All";
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  Set<int> savedJobs = {};

  final List<String> filters = ["All", "Remote", "Full-time", "Contract", "High Match"];

  final List<Map<String, dynamic>> jobs = [
    {
      "title": "Junior Flutter Developer",
      "company": "TechStream Solutions",
      "location": "Remote / Mumbai",
      "salary": "₹8L - ₹12L",
      "match": 95,
      "type": "Full-time",
      "logo": Icons.flutter_dash,
      "logoColor": Color(0xFF02569B),
      "postedTime": "2 days ago",
      "applicants": "24 applicants",
      "isRemote": true,
      "skills": ["Flutter", "Dart", "Firebase"],
      "description": "We're looking for a passionate Flutter developer to join our growing team.",
    },
    {
      "title": "App Publishing Specialist",
      "company": "Global Media House",
      "location": "Surat, India",
      "salary": "₹5L - ₹7L",
      "match": 88,
      "type": "Contract",
      "logo": Icons.publish,
      "logoColor": Color(0xFFEF4444),
      "postedTime": "5 days ago",
      "applicants": "18 applicants",
      "isRemote": false,
      "skills": ["Play Store", "App Store", "CI/CD"],
      "description": "Handle end-to-end app publishing and deployment processes.",
    },
    {
      "title": "Android (Kotlin) Engineer",
      "company": "Fintech Pro",
      "location": "Remote",
      "salary": "₹15L - ₹20L",
      "match": 82,
      "type": "Full-time",
      "logo": Icons.android,
      "logoColor": Color(0xFF3DDC84),
      "postedTime": "1 week ago",
      "applicants": "45 applicants",
      "isRemote": true,
      "skills": ["Kotlin", "MVVM", "Jetpack Compose"],
      "description": "Build scalable financial applications with modern Android architecture.",
    },
    {
      "title": "Web Deployment Specialist",
      "company": "Netlyf Systems",
      "location": "Bangalore",
      "salary": "₹10L - ₹14L",
      "match": 75,
      "type": "Full-time",
      "logo": Icons.cloud_upload,
      "logoColor": Color(0xFF8B5CF6),
      "postedTime": "3 days ago",
      "applicants": "32 applicants",
      "isRemote": false,
      "skills": ["Docker", "Kubernetes", "AWS"],
      "description": "Manage cloud infrastructure and deployment pipelines.",
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> getFilteredJobs() {
    if (selectedFilter == "All") return jobs;
    if (selectedFilter == "Remote") return jobs.where((j) => j["isRemote"] == true).toList();
    if (selectedFilter == "High Match") return jobs.where((j) => j["match"] >= 85).toList();
    return jobs.where((j) => j["type"] == selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredJobs = getFilteredJobs();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F2EF),
      body: CustomScrollView(
        slivers: [
          // LinkedIn-style App Bar
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFE5E5E5), width: 1),
                  ),
                ),
                padding: const EdgeInsets.only(top: 60),
                child: Column(
                  children: [
                    const Text(
                      "Find Opportunities",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF000000),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${filteredJobs.length} jobs match your profile",
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(
                color: const Color(0xFFE5E5E5),
                height: 1,
              ),
            ),
          ),

          // Search Bar
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF3F8),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Search by job title, skill, or company",
                    hintStyle: const TextStyle(
                      color: Color(0xFF666666),
                      fontSize: 14,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF666666),
                      size: 20,
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(
                        Icons.tune,
                        color: Color(0xFF0A66C2),
                        size: 20,
                      ),
                      onPressed: () {},
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
          ),

          // Filters
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: filters.map((filter) {
                    bool isSelected = selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(filter),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() => selectedFilter = filter);
                        },
                        backgroundColor: Colors.white,
                        selectedColor: const Color(0xFF0A66C2).withValues(alpha: 0.1),
                        labelStyle: TextStyle(
                          color: isSelected ? const Color(0xFF0A66C2) : const Color(0xFF666666),
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          fontSize: 14,
                        ),
                        side: BorderSide(
                          color: isSelected ? const Color(0xFF0A66C2) : const Color(0xFFE5E5E5),
                          width: isSelected ? 2 : 1,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),

          // Divider
          SliverToBoxAdapter(
            child: Container(
              height: 8,
              color: const Color(0xFFF3F2EF),
            ),
          ),

          // Job Cards
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: _buildLinkedInJobCard(filteredJobs[index], index),
                  );
                },
                childCount: filteredJobs.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkedInJobCard(Map<String, dynamic> job, int index) {
    final isSaved = savedJobs.contains(index);
    final matchPercentage = job["match"] as int;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE5E5E5), width: 1),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showJobDetails(job, index),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Company Logo
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: (job["logoColor"] as Color).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Icon(
                        job["logo"] as IconData,
                        color: job["logoColor"] as Color,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Job Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            job["title"] as String,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0A66C2),
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            job["company"] as String,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF000000),
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            job["location"] as String,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF666666),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              if (job["isRemote"] == true)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF057642).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Icon(
                                        Icons.home_work,
                                        size: 12,
                                        color: Color(0xFF057642),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        "Remote",
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF057642),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF666666).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  job["type"] as String,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF666666),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Bookmark Icon
                    IconButton(
                      onPressed: () {
                        setState(() {
                          if (isSaved) {
                            savedJobs.remove(index);
                          } else {
                            savedJobs.add(index);
                          }
                        });
                      },
                      icon: Icon(
                        isSaved ? Icons.bookmark : Icons.bookmark_border,
                        color: isSaved ? const Color(0xFF0A66C2) : const Color(0xFF666666),
                        size: 24,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Match Score Bar
                if (matchPercentage >= 75)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDFF0D8),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified,
                          color: Color(0xFF057642),
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF057642),
                              ),
                              children: [
                                TextSpan(
                                  text: "$matchPercentage% match ",
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                const TextSpan(
                                  text: "with your profile",
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                if (matchPercentage >= 75) const SizedBox(height: 12),

                // Skills
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: (job["skills"] as List<String>).map((skill) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F2EF),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        skill,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF000000),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 12),

                // Salary and Metadata
                Row(
                  children: [
                    const Icon(
                      Icons.attach_money,
                      size: 16,
                      color: Color(0xFF666666),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      job["salary"] as String,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF000000),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Icon(
                      Icons.schedule,
                      size: 14,
                      color: Color(0xFF666666),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      job["postedTime"] as String,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Applicants Count
                Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE5E5E5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 12,
                        color: Color(0xFF666666),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      job["applicants"] as String,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _showJobDetails(job, index),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF0A66C2),
                          side: const BorderSide(color: Color(0xFF0A66C2), width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        child: const Text(
                          "View details",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Application started for ${job["title"]}'),
                              backgroundColor: const Color(0xFF057642),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0A66C2),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        child: const Text(
                          "Apply now",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showJobDetails(Map<String, dynamic> job, int index) {
    final isSaved = savedJobs.contains(index);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            children: [
              // Handle Bar
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E5E5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Company Logo & Title
                      Row(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: (job["logoColor"] as Color).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              job["logo"] as IconData,
                              color: job["logoColor"] as Color,
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  job["title"] as String,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF000000),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  job["company"] as String,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                if (isSaved) {
                                  savedJobs.remove(index);
                                } else {
                                  savedJobs.add(index);
                                }
                              });
                              Navigator.pop(context);
                            },
                            icon: Icon(
                              isSaved ? Icons.bookmark : Icons.bookmark_border,
                              color: const Color(0xFF0A66C2),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Job Details
                      _buildDetailRow(Icons.location_on, job["location"] as String),
                      _buildDetailRow(Icons.work_outline, job["type"] as String),
                      _buildDetailRow(Icons.attach_money, job["salary"] as String),
                      _buildDetailRow(Icons.schedule, "Posted ${job["postedTime"]}"),
                      _buildDetailRow(Icons.people_outline, job["applicants"] as String),

                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 20),

                      // About the job
                      const Text(
                        "About the job",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF000000),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        job["description"] as String,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xFF000000),
                          height: 1.6,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Skills
                      const Text(
                        "Skills",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF000000),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: (job["skills"] as List<String>).map((skill) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A66C2).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFF0A66C2).withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              skill,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF0A66C2),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 32),

                      // Apply Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Application submitted for ${job["title"]}'),
                                backgroundColor: const Color(0xFF057642),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0A66C2),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: const Text(
                            "Apply now",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: const Color(0xFF666666),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF000000),
              ),
            ),
          ),
        ],
      ),
    );
  }
}