import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Filters for job listing screen.
const List<String> opportunityFilters = ["All", "Remote", "Full-time", "Contract", "High Match"];

/// Sample job listings displayed in the Find Opportunities screen.
final List<Map<String, dynamic>> opportunityJobs = [
  {
    "title": "Junior Flutter Developer",
    "company": "TechStream Solutions",
    "location": "Remote / Mumbai",
    "salary": "₹8L - ₹12L",
    "match": 95,
    "type": "Full-time",
    "logo": Icons.flutter_dash,
    "logoColor": const Color(0xFF02569B),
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
    "logoColor": AppColors.error,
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
    "logoColor": const Color(0xFF3DDC84),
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
    "logoColor": AppColors.secondary,
    "postedTime": "3 days ago",
    "applicants": "32 applicants",
    "isRemote": false,
    "skills": ["Docker", "Kubernetes", "AWS"],
    "description": "Manage cloud infrastructure and deployment pipelines.",
  },
];
