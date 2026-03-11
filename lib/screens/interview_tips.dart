import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class InterviewTipsScreen extends StatelessWidget {
  const InterviewTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceVariant,
      appBar: AppBar(
        title: const Text("Interview Pro Tips", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildHeroSection(),
          const SizedBox(height: 32),
          const Text("Essential Strategies", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildTipCard(
            Icons.star_rounded,
            "Master the STAR Method",
            "Structure your answers: Situation, Task, Action, and Result to show impact.",
            AppColors.primary,
          ),
          _buildTipCard(
            Icons.visibility_rounded,
            "Mind Your Body Language",
            "Maintain eye contact and sit upright to project confidence and engagement.",
            AppColors.success,
          ),
          _buildTipCard(
            Icons.record_voice_over_rounded,
            "The 2-Minute Rule",
            "Keep your answers between 90 seconds and 2 minutes to stay concise and relevant.",
            AppColors.warning,
          ),
          _buildTipCard(
            Icons.question_answer_rounded,
            "Ask Smart Questions",
            "Always prepare 3 questions for the interviewer to show your interest in the role.",
            AppColors.accentPink,
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1E293B), Color(0xFF334155)]),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Crush Your Interview", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text("Proven techniques used by top candidates at Google and Meta.", style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          Icon(Icons.auto_awesome, color: Colors.amber, size: 40),
        ],
      ),
    );
  }

  Widget _buildTipCard(IconData icon, String title, String description, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.1),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 12),
          Text(description, style: const TextStyle(color: Colors.grey, height: 1.5, fontSize: 14)),
        ],
      ),
    );
  }
}