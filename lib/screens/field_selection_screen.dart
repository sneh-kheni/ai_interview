import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'questions_library.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// DATA
// ═══════════════════════════════════════════════════════════════════════════════

class _Field {
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final bool available;

  const _Field({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    this.available = false,
  });
}

const List<_Field> _fields = [
  _Field(
    emoji: "📊",
    title: "Data Science",
    subtitle: "ML, Statistics, SQL, Python, Pandas",
    color: AppColors.primary,
    available: true,
  ),
  _Field(
    emoji: "💻",
    title: "Software Engineering",
    subtitle: "DSA, System Design, OS, Networking",
    color: AppColors.info,
  ),
  _Field(
    emoji: "📱",
    title: "Flutter / Mobile",
    subtitle: "Widgets, State, Dart, Platform Channels",
    color: Color(0xFF06B6D4),
  ),
  _Field(
    emoji: "🤖",
    title: "AI / Machine Learning",
    subtitle: "Deep Learning, NLP, CV, MLOps",
    color: AppColors.success,
  ),
  _Field(
    emoji: "🗄️",
    title: "Backend Engineering",
    subtitle: "APIs, Databases, Microservices, Cloud",
    color: AppColors.secondary,
  ),
  _Field(
    emoji: "📦",
    title: "Product Management",
    subtitle: "Roadmap, Metrics, Stakeholders, PRD",
    color: AppColors.warning,
  ),
  _Field(
    emoji: "🎨",
    title: "UX / Product Design",
    subtitle: "Research, Wireframes, Systems, Usability",
    color: AppColors.accentPink,
  ),
  _Field(
    emoji: "📈",
    title: "Business Analyst",
    subtitle: "Requirements, Process, Reporting, SQL",
    color: Color(0xFF14B8A6),
  ),
];

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN
// ═══════════════════════════════════════════════════════════════════════════════

class FieldSelectionScreen extends StatelessWidget {
  const FieldSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: CustomScrollView(
        slivers: [
          // ── App Bar ──────────────────────────────────
          SliverAppBar(
            pinned: true,
            expandedHeight: 120,
            backgroundColor: const Color(0xFF1E1B4B),
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              title: const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Interview Library",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    "Select your field to begin",
                    style: TextStyle(
                      color: Color(0xFFADAFFF),
                      fontSize: 10,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1E1B4B), Color(0xFF312E81)],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -20,
                      top: -20,
                      child: Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Prompt text ──────────────────────────────
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 6),
              child: Text(
                "What field are you preparing for?",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Text(
                "We'll show you a structured, curated question library for your role.",
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF6B7280),
                  height: 1.4,
                ),
              ),
            ),
          ),

          // ── Field Cards ──────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                    (ctx, i) => _FieldCard(field: _fields[i]),
                childCount: _fields.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// FIELD CARD
// ═══════════════════════════════════════════════════════════════════════════════

class _FieldCard extends StatelessWidget {
  final _Field field;
  const _FieldCard({required this.field});

  void _onTap(BuildContext context) {
    if (field.available) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const QuestionsLibraryScreen()),
      );
    } else {
      _showComingSoon(context);
    }
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Text(field.emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 10),
            Text(
              "${field.title} library coming soon!",
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1E1B4B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _onTap(context),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: field.available ? Colors.white : const Color(0xFFFAFAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: field.available
                ? field.color.withValues(alpha: 0.25)
                : const Color(0xFFE5E7EB),
            width: field.available ? 1.5 : 1,
          ),
          boxShadow: field.available
              ? [
            BoxShadow(
              color: field.color.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            )
          ]
              : null,
        ),
        child: Row(
          children: [
            // Emoji container
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: field.available
                    ? field.color.withValues(alpha: 0.1)
                    : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  field.emoji,
                  style: TextStyle(
                    fontSize: 22,
                    color: field.available ? null : null,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        field.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: field.available
                              ? const Color(0xFF111827)
                              : const Color(0xFF9CA3AF),
                          letterSpacing: -0.2,
                        ),
                      ),
                      if (field.available) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: field.color,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Text(
                            "LIVE",
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ] else ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Text(
                            "SOON",
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF9CA3AF),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    field.subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: field.available
                          ? const Color(0xFF6B7280)
                          : const Color(0xFFD1D5DB),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),

            // Arrow
            Icon(
              field.available
                  ? Icons.arrow_forward_ios_rounded
                  : Icons.lock_outline_rounded,
              color: field.available
                  ? field.color.withValues(alpha: 0.6)
                  : const Color(0xFFD1D5DB),
              size: 15,
            ),
          ],
        ),
      ),
    );
  }
}