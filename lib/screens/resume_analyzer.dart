import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'package:file_picker/file_picker.dart';
import '../services/ai_service.dart';
import '../services/resume_service.dart';

class ResumeAnalyzerScreen extends StatefulWidget {
  const ResumeAnalyzerScreen({super.key});

  @override
  State<ResumeAnalyzerScreen> createState() => _ResumeAnalyzerScreenState();
}

class _ResumeAnalyzerScreenState extends State<ResumeAnalyzerScreen> {
  // ── API Keys handled in Services ───────────────────────────────────────────

  bool _isAnalyzing = false;
  String _statusMessage = "";
  String _errorMessage = "";
  bool _parsedDataAvailable = false;

  String name = "Not Found";
  String email = "Not Found";
  String phone = "Not Found";
  String summary = "";
  List<String> skillsList = [];
  List<String> experienceList = [];
  List<String> educationList = [];

  // ── Main flow ──────────────────────────────────────────────────────────────
  Future<void> _uploadAndAnalyze() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx'],
      withData: false,
    );

    if (result == null || result.files.single.path == null) return;

    setState(() {
      _isAnalyzing = true;
      _errorMessage = "";
      _parsedDataAvailable = false;
      skillsList.clear();
      experienceList.clear();
      educationList.clear();
      name = "Not Found";
      email = "Not Found";
      phone = "Not Found";
      summary = "";
      _statusMessage = "Uploading resume...";
    });

    try {
      // STEP 1: Affinda reads PDF/DOCX → returns rawText ────────────────────
      final String? rawText = await ResumeService.extractTextFromAffinda(result.files.single.path!);
      
      if (rawText == null || rawText.isEmpty) {
        throw Exception("Failed to extract text from document.");
      }

      // STEP 2: Groq Llama-3 parses rawText → structured JSON ───────────────
      setState(() => _statusMessage = "AI analyzing resume...");
      final parsedData = await AiService.parseResumeWithLLM(rawText);

      if (parsedData == null) {
        throw Exception("Failed to parse resume data.");
      }

      String safeStr(dynamic v) =>
          (v == null || v.toString().trim().isEmpty) ? "Not Found" : v.toString();

      List<String> safeList(dynamic v) {
        if (v == null) return [];
        if (v is List) {
          return v.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
        }
        return [];
      }

      if (mounted) {
        setState(() {
          name              = safeStr(parsedData['name']);
          email             = safeStr(parsedData['email']);
          phone             = safeStr(parsedData['phone']);
          summary           = safeStr(parsedData['summary']);
          skillsList        = safeList(parsedData['skills']);
          experienceList    = safeList(parsedData['experience']?.map((e) => "${e['title']} at ${e['company']} (${e['duration']})\n${e['description']}").toList());
          educationList     = safeList(parsedData['education']?.map((e) => "${e['degree']}, ${e['institution']} (${e['year']})").toList());
          _isAnalyzing      = false;
          _parsedDataAvailable = true;
          _statusMessage    = "";
        });
      }

    } catch (e) {
      debugPrint("ResumeAnalyzer error: $e");
      if (mounted) {
        setState(() {
          _errorMessage = "Error: ${e.toString()}";
          _isAnalyzing = false;
          _statusMessage = "";
        });
      }
    }
  }



  // ═══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ═══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceVariant,
      appBar: AppBar(
        title: const Text(
          "Resume Analyzer",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildUploadCard(),
            if (_isAnalyzing) _buildLoadingIndicator(),
            if (_errorMessage.isNotEmpty) _buildErrorBox(),
            if (!_isAnalyzing && _parsedDataAvailable) _buildResultUI(),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.file_copy_rounded,
              size: 48,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "AI Resume Analyzer",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            "Affinda extracts · Groq Llama-3 analyzes",
            style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
          ),
          const SizedBox(height: 4),
          Text(
            "Supports PDF, DOCX",
            style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isAnalyzing ? null : _uploadAndAnalyze,
              icon: const Icon(Icons.upload_file, color: Colors.white),
              label: const Text(
                "Select Resume",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: Colors.grey.shade300,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 16),
          Text(
            _statusMessage,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(top: 20),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _errorMessage,
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),

        const Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.success, size: 28),
            SizedBox(width: 10),
            Text(
              "Analysis Complete",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 20),

        _sectionHeader(Icons.person_outline, "Contact Information"),
        const SizedBox(height: 12),
        _infoTile(Icons.badge_outlined, "Name", name),
        _infoTile(Icons.email_outlined, "Email", email),
        _infoTile(Icons.phone_outlined, "Phone", phone),

        if (summary.isNotEmpty && summary != "Not Found") ...[
          const SizedBox(height: 24),
          _sectionHeader(Icons.article_outlined, "Professional Summary"),
          const SizedBox(height: 12),
          _textBlock(summary),
        ],

        if (experienceList.isNotEmpty) ...[
          const SizedBox(height: 24),
          _sectionHeader(Icons.work_outline, "Work Experience"),
          const SizedBox(height: 12),
          ...experienceList.map((e) => _listTile(e)),
        ],

        if (educationList.isNotEmpty) ...[
          const SizedBox(height: 24),
          _sectionHeader(Icons.school_outlined, "Education"),
          const SizedBox(height: 12),
          ...educationList.map((e) => _listTile(e)),
        ],

        const SizedBox(height: 24),
        _sectionHeader(Icons.bolt_outlined, "Skills (${skillsList.length})"),
        const SizedBox(height: 12),
        skillsList.isEmpty
            ? _textBlock("No skills found in resume")
            : Wrap(
          spacing: 8,
          runSpacing: 8,
          children: skillsList
              .map(
                (s) => Chip(
              label: Text(s),
              backgroundColor:
              AppColors.primary.withValues(alpha: 0.1),
              side: BorderSide.none,
              labelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          )
              .toList(),
        ),

        const SizedBox(height: 40),
      ],
    );
  }

  Widget _sectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _infoTile(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _listTile(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _textBlock(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
          ),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(
            fontSize: 14, height: 1.6, color: Colors.black87),
      ),
    );
  }
}