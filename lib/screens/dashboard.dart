import 'package:flutter/material.dart';
import 'book_interview_screen.dart';
import 'resume_analyzer.dart';
import 'ai_practice.dart';
import 'questions_library.dart';
import 'find_opportunities.dart';
import 'interview_tips.dart';
import 'how_it_works_screen.dart';
import 'menu_screen.dart';
import 'field_selection_screen.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/feature_card.dart';
import '../widgets/stat_item.dart';
import '../widgets/resource_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  int _currentIndex = 0;

  // Get current user data via AuthService
  final user = AuthService().currentUser;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(duration: const Duration(milliseconds: 1000), vsync: this);
    _slideController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // ================= HEADER SECTION =================
                SliverToBoxAdapter(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: AppColors.primaryGradient,
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: _buildHeader(),
                        ),
                        Transform.translate(
                          offset: const Offset(0, 24),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: _buildValuePropositionCard(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 40)),

                // ================= STATS SECTION =================
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _buildProgressDashboard(),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 32)),

                // ================= QUICK ACTIONS HEADER =================
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _buildQuickActionsHeader(),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // ================= FEATURE GRID =================
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.88,
                    ),
                    delegate: SliverChildListDelegate([
                      FeatureCard(
                        title: "Book Mock",
                        subtitle: "Expert interviews",
                        icon: Icons.videocam_rounded,
                        gradient: AppColors.primaryGradient,
                        badge: "Live",
                        badgeColor: AppColors.error,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const BookInterviewScreen())),
                      ),
                      FeatureCard(
                        title: "AI Practice",
                        subtitle: "Real-time feedback",
                        icon: Icons.psychology_rounded,
                        gradient: AppColors.cyanGradient,
                        badge: "AI",
                        badgeColor: AppColors.success,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AIPracticeScreen())),
                      ),
                      FeatureCard(
                        title: "Questions",
                        subtitle: "Study authentic sets",
                        icon: Icons.quiz_rounded,
                        gradient: AppColors.pinkGradient,
                        badge: "Prep",
                        badgeColor: AppColors.warning,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FieldSelectionScreen())),
                      ),
                      FeatureCard(
                        title: "Resume",
                        subtitle: "ATS optimizer",
                        icon: Icons.description_rounded,
                        gradient: AppColors.successGradient,
                        badge: "New",
                        badgeColor: AppColors.secondary,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ResumeAnalyzerScreen())),
                      ),
                    ]),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 32)),

                // ================= RESOURCES SECTION =================
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.school_rounded, color: Color(0xFF6366F1), size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Text("Learning Resources", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        ResourceCard(
                          icon: Icons.tips_and_updates_rounded,
                          title: "Interview Tips",
                          subtitle: "Expert strategies to ace your interview",
                          color: AppColors.warning,
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const InterviewTipsScreen())),
                        ),
                        const SizedBox(height: 12),
                        ResourceCard(
                          icon: Icons.work_outline,
                          title: "Find Opportunities",
                          subtitle: "Discover job openings matching your profile",
                          color: AppColors.secondary,
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FindOpportunitiesScreen())),
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Hello, ${user?.displayName?.split(' ').first ?? 'User'} 👋",
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              const Text("Ready to land your dream job?", style: TextStyle(fontSize: 14, color: Colors.white70)),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MenuScreen())),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.menu_rounded, color: Colors.white, size: 24),
          ),
        ),
      ],
    );
  }

  Widget _buildValuePropositionCard() {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HowItWorksScreen())),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 8),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main Value Proposition
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.videocam_rounded, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Text(
                    "Practice a real interview with an experienced interviewer and get honest feedback",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Session Details
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FE),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _buildDetailRow(Icons.access_time, "30 min", "Real interview"),
                  const SizedBox(height: 12),
                  _buildDetailRow(Icons.feedback_outlined, "15 min", "Feedback & guidance"),
                  const Divider(height: 24, color: Color(0xFFE5E7EB)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.currency_rupee, color: Color(0xFF10B981), size: 18),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            "Price",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const Text(
                        "₹280",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // CTA Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const BookInterviewScreen()),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Book Now",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            // How it works link
            Center(
              child: TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HowItWorksScreen()),
                ),
                icon: const Icon(Icons.info_outline, size: 16, color: Color(0xFF6366F1)),
                label: const Text(
                  "How the interview works",
                  style: TextStyle(
                    color: Color(0xFF6366F1),
                    fontSize: 13,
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

  Widget _buildDetailRow(IconData icon, String duration, String description) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF6366F1).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFF6366F1), size: 18),
        ),
        const SizedBox(width: 12),
        Text(
          duration,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            description,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressDashboard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          StatItem(value: "12", label: "Mocks", icon: Icons.videocam, color: AppColors.primary),
          StatItem(value: "78%", label: "Score", icon: Icons.auto_awesome, color: AppColors.success),
          StatItem(value: "156", label: "Questions", icon: Icons.quiz, color: AppColors.warning),
        ],
      ),
    );
  }

  Widget _buildQuickActionsHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("Quick Actions", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.warning, AppColors.error]),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            children: [
              Text("🔥", style: TextStyle(fontSize: 12)),
              SizedBox(width: 4),
              Text("3 day streak", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          )
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home_filled, "Home", 0),
              _buildNavItem(Icons.videocam_rounded, "Mock", 1),
              _buildNavItem(Icons.description_rounded, "Resume", 2),
              _buildNavItem(Icons.person_rounded, "Profile", 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isSelected ? AppColors.primary : Colors.grey.shade400, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.primary : Colors.grey.shade400,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
  // Inside _DashboardScreenState

  Widget _buildFeatureGrid() {
    final List<Map<String, dynamic>> modules = [
      {"title": "Book Mock", "subtitle": "Real Interviewer", "icon": Icons.videocam, "color": AppColors.primary, "screen": const BookInterviewScreen()},
      {"title": "Study Mode", "subtitle": "Knowledge Base", "icon": Icons.menu_book_rounded, "color": AppColors.success, "screen": const QuestionsLibraryScreen()},
      {"title": "AI Practice", "subtitle": "Timed Simulation", "icon": Icons.psychology, "color": AppColors.warning, "screen": const AIPracticeScreen()},
      {"title": "Analyzer", "subtitle": "Resume Score", "icon": Icons.description, "color": AppColors.accentPink, "screen": const ResumeAnalyzerScreen()},
    ];

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 1.1,
        ),
        delegate: SliverChildBuilderDelegate(
              (context, index) => _buildModuleCard(modules[index]),
          childCount: modules.length,
        ),
      ),
    );
  }

  Widget _buildModuleCard(Map<String, dynamic> mod) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => mod['screen'])),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: mod['color'].withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(mod['icon'], color: mod['color'], size: 24),
            ),
            const Spacer(),
            Text(mod['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            Text(mod['subtitle'], style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}