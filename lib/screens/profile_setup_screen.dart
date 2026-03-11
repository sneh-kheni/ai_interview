import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dashboard.dart';
import 'interviewer_dashboard_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  final String userId;
  const ProfileSetupScreen({super.key, required this.userId});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  String _selectedUserType = "Interviewee"; // NEW
  String _selectedJob = "Software Engineer";
  String _selectedExperience = "Entry Level";
  bool _isLoading = false;

  final List<String> _userTypes = ["Interviewee", "Interviewer"]; // NEW

  final List<String> _jobs = [
    "Software Engineer", "Product Manager", "Data Scientist",
    "UI/UX Designer", "Marketing Specialist", "Business Analyst",
    "DevOps Engineer", "QA Engineer",
  ];

  final List<String> _experienceLevels = [
    "Entry Level", "1-2 years", "3-5 years", "5+ years", "Senior"
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your full name")),
      );
      return;
    }

    if (_phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your phone number")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Update Auth Display Name
      await FirebaseAuth.instance.currentUser?.updateDisplayName(_nameController.text.trim());

      // 2. Save Profile to Firestore
      await FirebaseFirestore.instance.collection('users').doc(widget.userId).set({
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'userType': _selectedUserType, // NEW: interviewer or interviewee
        'jobField': _selectedJob,
        'experienceLevel': _selectedExperience,
        'email': FirebaseAuth.instance.currentUser?.email,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Navigate based on user type
      if (mounted) {
        if (_selectedUserType == "Interviewer") {
          // Route to interviewer dashboard
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const InterviewerDashboardScreen()),
                (route) => false,
          );
        } else {
          // Route to regular dashboard for interviewees
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const DashboardScreen()),
                (route) => false,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error saving profile: ${e.toString()}"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text("Setup Profile 👤", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 10),
              const Text("Let us personalize your interview prep journey.", style: TextStyle(fontSize: 16, color: Colors.grey)),
              const SizedBox(height: 40),
              _buildLabel("I am a"),
              _buildDropdown(
                  value: _selectedUserType,
                  items: _userTypes,
                  icon: Icons.person_outline,
                  onChanged: (val) => setState(() => _selectedUserType = val!)
              ),
              const SizedBox(height: 25),
              _buildLabel("Full Name"),
              _buildTextField(_nameController, "e.g. John Doe", Icons.person),
              const SizedBox(height: 25),
              _buildLabel("Phone Number"),
              _buildTextField(_phoneController, "e.g. +91 98765 43210", Icons.phone, keyboardType: TextInputType.phone),
              const SizedBox(height: 25),
              if (_selectedUserType == "Interviewee") ...[
                _buildLabel("Target Job Field"),
                _buildDropdown(value: _selectedJob, items: _jobs, icon: Icons.work_outline, onChanged: (val) => setState(() => _selectedJob = val!)),
                const SizedBox(height: 25),
                _buildLabel("Experience Level"),
                _buildDropdown(value: _selectedExperience, items: _experienceLevels, icon: Icons.timeline, onChanged: (val) => setState(() => _selectedExperience = val!)),
              ],
              const SizedBox(height: 60),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("Start Prepping", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF374151))),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {TextInputType keyboardType = TextInputType.text}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: AppColors.primary),
        hintText: hint,
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildDropdown({required String value, required List<String> items, required IconData icon, required ValueChanged<String?> onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(16)),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(prefixIcon: Icon(icon, color: AppColors.primary), border: InputBorder.none),
        items: items.map((job) => DropdownMenuItem(value: job, child: Text(job))).toList(),
        onChanged: onChanged,
      ),
    );
  }
}