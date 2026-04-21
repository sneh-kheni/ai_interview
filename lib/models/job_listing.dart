import 'package:flutter/material.dart';

/// A job listing displayed in the Find Opportunities screen.
class JobListing {
  final String title;
  final String company;
  final String location;
  final String salary;
  final int match;
  final String type;
  final IconData logo;
  final Color logoColor;
  final String postedTime;
  final String applicants;
  final bool isRemote;
  final List<String> skills;
  final String description;

  const JobListing({
    required this.title,
    required this.company,
    required this.location,
    required this.salary,
    required this.match,
    required this.type,
    required this.logo,
    required this.logoColor,
    required this.postedTime,
    required this.applicants,
    required this.isRemote,
    required this.skills,
    required this.description,
  });
}
