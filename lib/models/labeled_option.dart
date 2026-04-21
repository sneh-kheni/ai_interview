import 'package:flutter/material.dart';

/// A selectable option (job role or interview round) with display properties.
class LabeledOption {
  final String title;
  final IconData icon;
  final Color color;

  const LabeledOption({
    required this.title,
    required this.icon,
    required this.color,
  });
}
