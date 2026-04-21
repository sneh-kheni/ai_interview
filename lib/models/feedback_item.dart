/// A single piece of AI feedback shown after answering a practice question.
class FeedbackItem {
  final String text;
  final int score;
  final String emoji;

  const FeedbackItem({
    required this.text,
    required this.score,
    required this.emoji,
  });
}
