import 'package:flutter/material.dart';

import '../data/questions_data.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 1: TOPIC DASHBOARD
// ═══════════════════════════════════════════════════════════════════════════════

class QuestionsLibraryScreen extends StatelessWidget {
  const QuestionsLibraryScreen({super.key});

  int get _totalQuestions => dsTopics.fold(0, (sum, t) => sum + t.questions.length);
  int get _totalReviewed => dsTopics.fold(0, (sum, t) => sum + t.reviewedCount);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(child: _buildOverallProgress()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                    (ctx, i) => _TopicCard(topic: dsTopics[i]),
                childCount: dsTopics.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 130,
      pinned: true,
      backgroundColor: const Color(0xFF1E1B4B),
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        title: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "DS Interview Library",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18,
                letterSpacing: -0.3,
              ),
            ),
            Text(
              "Study Mode · Not a question dump",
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
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
              ),
              Positioned(
                right: 40,
                bottom: 20,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.04),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverallProgress() {
    final percent = _totalQuestions == 0 ? 0.0 : _totalReviewed / _totalQuestions;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Overall Progress",
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: Color(0xFF111827),
                ),
              ),
              Text(
                "$_totalReviewed / $_totalQuestions reviewed",
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              backgroundColor: const Color(0xFFF3F4F6),
              valueColor: const AlwaysStoppedAnimation(Color(0xFF6366F1)),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "${(percent * 100).toStringAsFixed(0)}% complete · ${_totalQuestions - _totalReviewed} questions remaining",
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF9CA3AF),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  final DSTopicSection topic;
  const _TopicCard({required this.topic});

  @override
  Widget build(BuildContext context) {
    final progress = topic.questions.isEmpty
        ? 0.0
        : topic.reviewedCount / topic.questions.length;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => _QuestionListScreen(topic: topic),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            // Emoji icon
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: topic.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(topic.emoji, style: const TextStyle(fontSize: 24)),
              ),
            ),
            const SizedBox(width: 16),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    topic.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: Color(0xFF111827),
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    topic.subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _QuestionCountBadge(count: topic.questions.length, color: topic.color),
                      const SizedBox(width: 8),
                      if (topic.reviewedCount > 0)
                        Text(
                          "${topic.reviewedCount} reviewed",
                          style: TextStyle(
                            fontSize: 11,
                            color: topic.color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  if (progress > 0) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: const Color(0xFFF3F4F6),
                        valueColor: AlwaysStoppedAnimation(topic.color),
                        minHeight: 3,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.grey.shade300,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionCountBadge extends StatelessWidget {
  final int count;
  final Color color;
  const _QuestionCountBadge({required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        "$count Questions",
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 2: QUESTION LIST
// ═══════════════════════════════════════════════════════════════════════════════

class _QuestionListScreen extends StatefulWidget {
  final DSTopicSection topic;
  const _QuestionListScreen({required this.topic});

  @override
  State<_QuestionListScreen> createState() => _QuestionListScreenState();
}

class _QuestionListScreenState extends State<_QuestionListScreen> {
  String _search = "";
  Difficulty? _filterDifficulty;
  QuestionTag? _filterTag;
  bool _showFilterPanel = false;

  List<DSQuestion> get _filtered {
    return widget.topic.questions.where((q) {
      final matchSearch = _search.isEmpty ||
          q.question.toLowerCase().contains(_search.toLowerCase());
      final matchDiff = _filterDifficulty == null || q.difficulty == _filterDifficulty;
      final matchTag = _filterTag == null || q.tag == _filterTag;
      return matchSearch && matchDiff && matchTag;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final reviewed = widget.topic.reviewedCount;
    final total = widget.topic.questions.length;
    final progress = total == 0 ? 0.0 : reviewed / total;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: Column(
        children: [
          // ── Header ──────────────────────────────────
          Container(
            color: const Color(0xFF1E1B4B),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back row
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: Colors.white, size: 18),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Text(
                          widget.topic.emoji,
                          style: const TextStyle(fontSize: 20),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.topic.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Progress
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Progress: $reviewed / $total reviewed",
                          style: const TextStyle(
                            color: Color(0xFFADAFFF),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          "${(progress * 100).toStringAsFixed(0)}%",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.white.withValues(alpha: 0.15),
                        valueColor:
                        const AlwaysStoppedAnimation(Color(0xFF818CF8)),
                        minHeight: 5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Search + Filter Bar ──────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F8FC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: TextField(
                      onChanged: (v) => setState(() => _search = v),
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: "Search questions...",
                        hintStyle: const TextStyle(
                            color: Color(0xFF9CA3AF), fontSize: 13),
                        prefixIcon: const Icon(Icons.search,
                            color: Color(0xFF9CA3AF), size: 18),
                        border: InputBorder.none,
                        contentPadding:
                        const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () =>
                      setState(() => _showFilterPanel = !_showFilterPanel),
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: _showFilterPanel
                          ? const Color(0xFF6366F1)
                          : const Color(0xFFF7F8FC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _showFilterPanel
                            ? const Color(0xFF6366F1)
                            : const Color(0xFFE5E7EB),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.tune_rounded,
                            size: 16,
                            color: _showFilterPanel
                                ? Colors.white
                                : const Color(0xFF6B7280)),
                        const SizedBox(width: 4),
                        Text(
                          "Filter",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _showFilterPanel
                                ? Colors.white
                                : const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Filter Panel ─────────────────────────────
          if (_showFilterPanel)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  const SizedBox(height: 12),
                  const Text("Difficulty",
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6B7280),
                          letterSpacing: 0.5)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: [
                      _FilterChip(
                        label: "All",
                        selected: _filterDifficulty == null,
                        color: const Color(0xFF6366F1),
                        onTap: () =>
                            setState(() => _filterDifficulty = null),
                      ),
                      ...Difficulty.values.map((d) => _FilterChip(
                        label: d.label,
                        selected: _filterDifficulty == d,
                        color: d.color,
                        onTap: () =>
                            setState(() => _filterDifficulty = d),
                      )),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text("Tag",
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6B7280),
                          letterSpacing: 0.5)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: [
                      _FilterChip(
                        label: "All",
                        selected: _filterTag == null,
                        color: const Color(0xFF6366F1),
                        onTap: () => setState(() => _filterTag = null),
                      ),
                      _FilterChip(
                        label: "Must Know",
                        selected: _filterTag == QuestionTag.mustKnow,
                        color: const Color(0xFFEF4444),
                        onTap: () => setState(
                                () => _filterTag = QuestionTag.mustKnow),
                      ),
                      _FilterChip(
                        label: "High Impact",
                        selected: _filterTag == QuestionTag.highImpact,
                        color: const Color(0xFF10B981),
                        onTap: () => setState(
                                () => _filterTag = QuestionTag.highImpact),
                      ),
                      _FilterChip(
                        label: "Frequent",
                        selected:
                        _filterTag == QuestionTag.frequentlyAsked,
                        color: const Color(0xFF6366F1),
                        onTap: () => setState(() =>
                        _filterTag = QuestionTag.frequentlyAsked),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // ── Question List ────────────────────────────
          Expanded(
            child: filtered.isEmpty
                ? _buildEmpty()
                : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              itemCount: filtered.length,
              itemBuilder: (ctx, i) => _QuestionCard(
                question: filtered[i],
                number: i + 1,
                topicColor: widget.topic.color,
                onReviewToggle: () => setState(() {
                  filtered[i].isReviewed = !filtered[i].isReviewed;
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded, size: 40, color: Colors.grey.shade300),
          const SizedBox(height: 10),
          Text("No questions match",
              style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 14,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text("Try adjusting your search or filters",
              style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color : const Color(0xFFF7F8FC),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected ? color : const Color(0xFFE5E7EB)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : const Color(0xFF6B7280),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 3: EXPANDABLE QUESTION CARD
// ═══════════════════════════════════════════════════════════════════════════════

class _QuestionCard extends StatefulWidget {
  final DSQuestion question;
  final int number;
  final Color topicColor;
  final VoidCallback onReviewToggle;

  const _QuestionCard({
    required this.question,
    required this.number,
    required this.topicColor,
    required this.onReviewToggle,
  });

  @override
  State<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<_QuestionCard>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  bool _deepExpanded = false;
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 280));
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _expanded = !_expanded;
      if (!_expanded) _deepExpanded = false;
    });
    _expanded ? _ctrl.forward() : _ctrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final reviewed = q.isReviewed;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: reviewed
              ? const Color(0xFF10B981).withValues(alpha: 0.3)
              : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Collapsed Header ──────────────────────────
          InkWell(
            onTap: _toggle,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badges row
                  Row(
                    children: [
                      _DifficultyBadge(difficulty: q.difficulty),
                      if (q.tag != QuestionTag.normal) ...[
                        const SizedBox(width: 6),
                        _TagBadge(tag: q.tag),
                      ],
                      const Spacer(),
                      if (reviewed)
                        const Icon(Icons.check_circle_rounded,
                            color: Color(0xFF10B981), size: 16),
                      const SizedBox(width: 6),
                      AnimatedRotation(
                        turns: _expanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 280),
                        child: Icon(Icons.keyboard_arrow_down_rounded,
                            color: Colors.grey.shade400, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Question text
                  Text(
                    q.question,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                      height: 1.4,
                      letterSpacing: -0.1,
                    ),
                  ),
                  // Preview of short answer
                  if (!_expanded) ...[
                    const SizedBox(height: 6),
                    Text(
                      q.shortAnswer,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9CA3AF),
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // ── Expanded Content ──────────────────────────
          SizeTransition(
            sizeFactor: _anim,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(height: 1, color: Color(0xFFF3F4F6)),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Short Answer
                      _SectionBlock(
                        label: "Short Interview Answer",
                        labelColor: widget.topicColor,
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: widget.topicColor.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: widget.topicColor.withValues(alpha: 0.15)),
                          ),
                          child: Text(
                            q.shortAnswer,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF374151),
                              height: 1.6,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Deep Explanation (collapsible)
                      GestureDetector(
                        onTap: () =>
                            setState(() => _deepExpanded = !_deepExpanded),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F8FC),
                            borderRadius: BorderRadius.circular(10),
                            border:
                            Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.auto_stories_rounded,
                                  size: 16, color: Color(0xFF6B7280)),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  "Deep Explanation",
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF374151),
                                  ),
                                ),
                              ),
                              Icon(
                                _deepExpanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                color: const Color(0xFF9CA3AF),
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ),

                      if (_deepExpanded) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F8FC),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            q.deepExplanation,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF4B5563),
                              height: 1.7,
                            ),
                          ),
                        ),
                      ],

                      // How to Answer
                      if (q.howToAnswer != null) ...[
                        const SizedBox(height: 12),
                        _InfoBox(
                          icon: Icons.tips_and_updates_rounded,
                          label: "How to Answer",
                          text: q.howToAnswer!,
                          bg: const Color(0xFFF0FDF4),
                          border: const Color(0xFFBBF7D0),
                          iconColor: const Color(0xFF10B981),
                          textColor: const Color(0xFF166534),
                        ),
                      ],

                      // Common Mistake
                      if (q.commonMistake != null) ...[
                        const SizedBox(height: 12),
                        _InfoBox(
                          icon: Icons.warning_amber_rounded,
                          label: "Common Mistake",
                          text: q.commonMistake!,
                          bg: const Color(0xFFFEF2F2),
                          border: const Color(0xFFFECACA),
                          iconColor: const Color(0xFFEF4444),
                          textColor: const Color(0xFF7F1D1D),
                        ),
                      ],

                      // Interviewer Insight
                      if (q.interviewerInsight != null) ...[
                        const SizedBox(height: 12),
                        _InfoBox(
                          icon: Icons.lightbulb_outline_rounded,
                          label: "Interviewer Insight",
                          text: q.interviewerInsight!,
                          bg: const Color(0xFFFFFBEB),
                          border: const Color(0xFFFDE68A),
                          iconColor: const Color(0xFFF59E0B),
                          textColor: const Color(0xFF78350F),
                        ),
                      ],

                      // Follow-ups
                      const SizedBox(height: 16),
                      _SectionBlock(
                        label: "Likely Follow-Up Questions",
                        labelColor: const Color(0xFF6B7280),
                        child: Column(
                          children: q.followUps
                              .map((f) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(top: 5),
                                  width: 5,
                                  height: 5,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFFD1D5DB),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    f,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF4B5563),
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ))
                              .toList(),
                        ),
                      ),

                      // Mark as reviewed
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: widget.onReviewToggle,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: q.isReviewed
                                ? const Color(0xFF10B981)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: q.isReviewed
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFE5E7EB),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                q.isReviewed
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: q.isReviewed
                                    ? Colors.white
                                    : const Color(0xFF9CA3AF),
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                q.isReviewed
                                    ? "Marked as Reviewed"
                                    : "Mark as Reviewed",
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: q.isReviewed
                                      ? Colors.white
                                      : const Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SHARED SMALL WIDGETS
// ═══════════════════════════════════════════════════════════════════════════════

class _DifficultyBadge extends StatelessWidget {
  final Difficulty difficulty;
  const _DifficultyBadge({required this.difficulty});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: difficulty.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        difficulty.label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: difficulty.color,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _TagBadge extends StatelessWidget {
  final QuestionTag tag;
  const _TagBadge({required this.tag});

  @override
  Widget build(BuildContext context) {
    if (tag == QuestionTag.normal) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tag.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        tag.label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: tag.color,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _SectionBlock extends StatelessWidget {
  final String label;
  final Color labelColor;
  final Widget child;

  const _SectionBlock({
    required this.label,
    required this.labelColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: labelColor,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class _InfoBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String text;
  final Color bg;
  final Color border;
  final Color iconColor;
  final Color textColor;

  const _InfoBox({
    required this.icon,
    required this.label,
    required this.text,
    required this.bg,
    required this.border,
    required this.iconColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 15),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: iconColor,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 13,
                    color: textColor,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}