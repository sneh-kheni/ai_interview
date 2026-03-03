import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

class ResumeAnalyzerScreen extends StatefulWidget {
  const ResumeAnalyzerScreen({super.key});

  @override
  State<ResumeAnalyzerScreen> createState() => _ResumeAnalyzerScreenState();
}

class _ResumeAnalyzerScreenState extends State<ResumeAnalyzerScreen> {
  // ── API Keys ───────────────────────────────────────────────────────────────
  final String _groqApiKey  = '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';
  final String _affindaKey  = 'aff_fce566f460b5b981c64e857b4b2b7d3d60507bd9';
  final String _workspaceId = 'GTxfcZEL';
  // ──────────────────────────────────────────────────────────────────────────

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
      final String rawText = await _extractTextWithAffinda(
        result.files.single.path!,
        result.files.single.name,
      );

      // STEP 2: Groq Llama-3 parses rawText → structured JSON ───────────────
      setState(() => _statusMessage = "AI analyzing resume...");
      await _analyzeWithGroq(rawText);

    } catch (e) {
      debugPrint("ResumeAnalyzer error: $e");
      setState(() {
        _errorMessage = "Error: ${e.toString()}";
        _isAnalyzing = false;
        _statusMessage = "";
      });
    }
  }

  // ── STEP 1: Upload to Affinda, return rawText ──────────────────────────────
  Future<String> _extractTextWithAffinda(
      String filePath, String fileName) async {
    setState(() => _statusMessage = "Reading file contents...");

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('https://api.affinda.com/v3/documents'),
    );

    request.headers.addAll({
      'Authorization': 'Bearer $_affindaKey',
      'Accept': 'application/json',
    });

    request.fields['workspace'] = _workspaceId;
    request.fields['wait'] = 'true';

    request.files.add(await http.MultipartFile.fromPath(
      'file',
      filePath,
      filename: fileName,
    ));

    final response = await request.send();
    final body = await response.stream.bytesToString();

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Affinda HTTP ${response.statusCode}: $body");
    }

    final decoded = json.decode(body);

    // doc = top-level response object
    // data = the inner 'data' block confirmed present by debug
    final doc  = decoded is List ? decoded[0] : decoded as Map<String, dynamic>;
    final data = (doc['data'] as Map<String, dynamic>?) ?? doc;

    // Priority 1: rawText — confirmed present in your Affinda account ─────
    String rawText = data['rawText']?.toString() ?? "";

    // Priority 2: meta.pages (for accounts that populate this) ────────────
    if (rawText.trim().isEmpty) {
      try {
        final pages = doc['meta']?['pages'] as List?;
        if (pages != null && pages.isNotEmpty) {
          rawText = pages
              .map((p) => p['text']?.toString() ?? '')
              .join('\n');
        }
      } catch (_) {}
    }

    // Priority 3: reconstruct from structured fields ───────────────────────
    if (rawText.trim().isEmpty) {
      rawText = _reconstructFromAffindaData(data);
    }

    if (rawText.trim().isEmpty) {
      throw Exception("Could not extract text from file. Try a different file.");
    }

    return rawText;
  }

  // ── Reconstruct readable text from Affinda structured fields ──────────────
  String _reconstructFromAffindaData(Map<String, dynamic> d) {
    final buffer = StringBuffer();

    final cName = d['candidateName'];
    if (cName is Map) {
      buffer.writeln(
          '${cName['firstName'] ?? ''} ${cName['familyName'] ?? ''}'.trim());
    }

    final emailData = d['email'];
    if (emailData is List && emailData.isNotEmpty) {
      buffer.writeln('Email: ${emailData[0]}');
    } else if (emailData is String) {
      buffer.writeln('Email: $emailData');
    }

    final phoneData = d['phoneNumber'];
    if (phoneData is List && phoneData.isNotEmpty) {
      final p = phoneData[0];
      buffer.writeln(
          'Phone: ${p is Map ? (p['formattedNumber'] ?? p['rawText'] ?? '') : p}');
    }

    final sum = d['summary'] ?? d['objective'];
    if (sum != null) buffer.writeln('\nSummary:\n$sum');

    final work = d['workExperience'] ?? d['experience'];
    if (work is List) {
      buffer.writeln('\nWork Experience:');
      for (var w in work) {
        if (w is Map) {
          buffer.writeln(
              '${w['jobTitle'] ?? ''} at ${w['organization'] ?? ''} '
                  '(${w['dates']?['startDate'] ?? ''} - '
                  '${w['dates']?['endDate'] ?? 'Present'})');
          if (w['jobDescription'] != null) buffer.writeln(w['jobDescription']);
        }
      }
    }

    final edu = d['education'];
    if (edu is List) {
      buffer.writeln('\nEducation:');
      for (var e in edu) {
        if (e is Map) {
          buffer.writeln(
              '${e['accreditation']?['education'] ?? e['degree'] ?? ''} '
                  'at ${e['organization'] ?? ''} '
                  '(${e['dates']?['completionDate'] ?? ''})');
        }
      }
    }

    final skills = d['skill'];
    if (skills is List) {
      buffer.writeln('\nSkills:');
      for (var s in skills) {
        if (s is Map) buffer.writeln(s['name'] ?? '');
        if (s is String) buffer.writeln(s);
      }
    }

    return buffer.toString();
  }

  // ── STEP 2: Groq Llama-3 → structured JSON ────────────────────────────────
  Future<void> _analyzeWithGroq(String resumeText) async {
    final response = await http.post(
      Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
      headers: {
        'Authorization': 'Bearer $_groqApiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "model": "llama-3.3-70b-versatile",
        "messages": [
          {
            "role": "system",
            "content":
            "You are an expert resume parser. Extract structured information "
                "from the resume text. Return ONLY valid JSON with exactly these keys:\n"
                "- name (string): full name\n"
                "- email (string): email address\n"
                "- phone (string): phone number\n"
                "- summary (string): professional summary or objective, 2-4 sentences\n"
                "- skills (array of strings): all technical and soft skills\n"
                "- experience (array of strings): each job as one string — "
                "'Job Title at Company (Start - End)'\n"
                "- education (array of strings): each degree as one string — "
                "'Degree, Institution (Year)'\n"
                "If a field is not found use empty string or empty array. "
                "No explanation outside the JSON.",
          },
          {
            "role": "user",
            "content": "Parse this resume:\n\n$resumeText",
          }
        ],
        "response_format": {"type": "json_object"},
        "max_tokens": 2000,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
          "Groq API error ${response.statusCode}: ${response.body}");
    }

    final chatData = jsonDecode(response.body);
    final Map<String, dynamic> parsed =
    jsonDecode(chatData['choices'][0]['message']['content']);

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
        name              = safeStr(parsed['name']);
        email             = safeStr(parsed['email']);
        phone             = safeStr(parsed['phone']);
        summary           = safeStr(parsed['summary']);
        skillsList        = safeList(parsed['skills']);
        experienceList    = safeList(parsed['experience']);
        educationList     = safeList(parsed['education']);
        _isAnalyzing      = false;
        _parsedDataAvailable = true;
        _statusMessage    = "";
      });
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ═══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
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
              color: const Color(0xFF6366F1).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.file_copy_rounded,
              size: 48,
              color: Color(0xFF6366F1),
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
                backgroundColor: const Color(0xFF6366F1),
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
          const CircularProgressIndicator(color: Color(0xFF6366F1)),
          const SizedBox(height: 16),
          Text(
            _statusMessage,
            style: const TextStyle(
              color: Color(0xFF6366F1),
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
            Icon(Icons.check_circle, color: Color(0xFF10B981), size: 28),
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
              const Color(0xFF6366F1).withValues(alpha: 0.1),
              side: BorderSide.none,
              labelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF6366F1),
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
        Icon(icon, color: const Color(0xFF6366F1), size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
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
          Icon(icon, color: const Color(0xFF6366F1), size: 20),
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
                color: Color(0xFF6366F1),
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