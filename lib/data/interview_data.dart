import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum Difficulty { beginner, intermediate, advanced }
enum QuestionTag { mustKnow, frequentlyAsked, highImpact, normal }

class DSQuestion {
  final String question;
  final String shortAnswer;
  final String deepExplanation;
  final List<String> followUps;
  final String? howToAnswer;
  final String? commonMistake;
  final Difficulty difficulty;
  final QuestionTag tag;
  bool isReviewed;

  DSQuestion({
    required this.question,
    required this.shortAnswer,
    required this.deepExplanation,
    required this.followUps,
    this.howToAnswer,
    this.commonMistake,
    this.difficulty = Difficulty.intermediate,
    this.tag = QuestionTag.normal,
    this.isReviewed = false,
  });
}

class DSTopicSection {
  final String title;
  final String subtitle;
  final String emoji;
  final Color color;
  final List<DSQuestion> questions;

  const DSTopicSection({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.color,
    required this.questions,
  });

  int get reviewedCount => questions.where((q) => q.isReviewed).length;
}

// ═══════════════════════════════════════════════════════════════════════════════
// KNOWLEDGE BASE (Replace your technicalQuestions Map with this)
// ═══════════════════════════════════════════════════════════════════════════════

final List<DSTopicSection> dsTopics = [
  DSTopicSection(
    title: "Python for Data Science",
    subtitle: "Core syntax, Pandas, NumPy, OOP",
    emoji: "🐍",
    color: AppColors.info,
    questions: [
      DSQuestion(
        question: "Difference between a Python list and a NumPy array?",
        shortAnswer: "NumPy arrays are homogeneous and memory-efficient. Python lists are heterogeneous and slower for numerical computation.",
        deepExplanation: "NumPy arrays use contiguous memory blocks and C-level vectorized operations, making them 100x faster for large datasets.",
        followUps: ["What is broadcasting?", "When use a list over an array?"],
        commonMistake: "Using loops instead of vectorized operations.",
        difficulty: Difficulty.beginner,
        tag: QuestionTag.frequentlyAsked,
      ),
    ],
  ),
  DSTopicSection(
    title: "Machine Learning",
    subtitle: "Regression, Tuning, & Overfitting",
    emoji: "🤖",
    color: AppColors.success,
    questions: [],
  ),
];