import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'dart:async';
import 'dart:math';
import 'dart:convert';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import '../services/ai_service.dart';
import '../data/practice_data.dart';

// ─── Groq powers BOTH transcription (Whisper) and AI feedback (Llama-3) ──────
// Get your key at: https://console.groq.com
// ─────────────────────────────────────────────────────────────────────────────

class AIPracticeScreen extends StatefulWidget {
  const AIPracticeScreen({super.key});

  @override
  State<AIPracticeScreen> createState() => _AIPracticeScreenState();
}

class _AIPracticeScreenState extends State<AIPracticeScreen> with SingleTickerProviderStateMixin {
  String? selectedJob;
  String? selectedRound;
  bool isInterviewing = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // FIX: Added AudioRecorder instance here (used in dispose)
  final AudioRecorder _audioRecorder = AudioRecorder();

  final List<Map<String, dynamic>> jobs = practiceJobRoles;


  final List<Map<String, dynamic>> rounds = practiceRounds;

  final Map<String, Map<String, List<String>>> questionBank = practiceQuestionBank;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    // FIX: Dispose the AudioRecorder (removed old _speech.stop() call)
    _audioRecorder.dispose();
    super.dispose();
  }

  void startInterview() {
    if (selectedJob != null && selectedRound != null) {
      setState(() => isInterviewing = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Please select a Job Role and Interview Round"),
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isInterviewing) {
      return InterviewSession(
        job: selectedJob!,
        round: selectedRound!,
        questions: questionBank[selectedJob]?[selectedRound] ??
            List.generate(10, (i) => "General Question ${i + 1} for $selectedJob"),
        onComplete: () => setState(() => isInterviewing = false),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                "AI Practice Interview",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              centerTitle: true,
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.secondary],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Info Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary.withValues(alpha: 0.1),
                            AppColors.secondary.withValues(alpha: 0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.lightbulb, color: Colors.white, size: 28),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Practice Makes Perfect",
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Speak your answer aloud — AI evaluates in real time",
                                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Job Role Section
                    Row(
                      children: [
                        const Icon(Icons.work_outline, color: AppColors.primary, size: 24),
                        const SizedBox(width: 8),
                        const Text(
                          "Select Job Role",
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: DropdownButton<String>(
                        isExpanded: true,
                        underline: const SizedBox(),
                        hint: Row(
                          children: [
                            Icon(Icons.search, color: Colors.grey.shade400, size: 20),
                            const SizedBox(width: 8),
                            const Text("Choose your target role"),
                          ],
                        ),
                        value: selectedJob,
                        icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.primary),
                        items: jobs
                            .map((job) => DropdownMenuItem<String>(
                          value: job["title"] as String,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: (job["color"] as Color).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(job["icon"] as IconData,
                                    size: 20, color: job["color"] as Color),
                              ),
                              const SizedBox(width: 12),
                              Text(job["title"] as String),
                            ],
                          ),
                        ))
                            .toList(),
                        onChanged: (val) => setState(() => selectedJob = val),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Interview Round Section
                    Row(
                      children: [
                        const Icon(Icons.layers_outlined, color: AppColors.primary, size: 24),
                        const SizedBox(width: 8),
                        const Text(
                          "Interview Round",
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 2.5,
                      ),
                      itemCount: rounds.length,
                      itemBuilder: (context, index) {
                        final round = rounds[index];
                        final isSelected = selectedRound == round["title"];
                        return GestureDetector(
                          onTap: () =>
                              setState(() => selectedRound = round["title"] as String),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding:
                            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected ? round["color"] as Color : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? round["color"] as Color
                                    : Colors.grey.shade200,
                                width: 2,
                              ),
                              boxShadow: isSelected
                                  ? [
                                BoxShadow(
                                  color:
                                  (round["color"] as Color).withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                                  : [],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  round["icon"] as IconData,
                                  color: isSelected
                                      ? Colors.white
                                      : round["color"] as Color,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    round["title"] as String,
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 32),

                    // Stats Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(Icons.question_answer, "20", "Questions"),
                          Container(width: 1, height: 40, color: Colors.grey.shade200),
                          _buildStatItem(Icons.mic, "STT", "Voice Input"),
                          Container(width: 1, height: 40, color: Colors.grey.shade200),
                          _buildStatItem(Icons.psychology, "AI", "Feedback"),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Start Button
                    Container(
                      width: double.infinity,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.secondary],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: startInterview,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.play_arrow_rounded, size: 28),
                            SizedBox(width: 8),
                            Text(
                              "Start Interview Session",
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// INTERVIEW SESSION
// ═══════════════════════════════════════════════════════════════════════════════

class InterviewSession extends StatefulWidget {
  final String job;
  final String round;
  final List<String> questions;
  final VoidCallback onComplete;

  const InterviewSession({
    super.key,
    required this.job,
    required this.round,
    required this.questions,
    required this.onComplete,
  });

  @override
  State<InterviewSession> createState() => _InterviewSessionState();
}

class _InterviewSessionState extends State<InterviewSession> with TickerProviderStateMixin {
  int currentQuestionIndex = 0;
  int timerSeconds = 5;
  bool isListening = false;
  bool isProcessing = false;
  String feedback = "";
  Timer? timer;
  late AnimationController _pulseController;
  late AnimationController _progressController;
  late Animation<double> _pulseAnimation;
  Map<String, dynamic>? currentFeedback;

  // FIX 1: Added missing _userAnswer variable declaration
  String _userAnswer = "";

  // ── AUDIO RECORDER ──────────────────────────────────────────────────────────
  // FIX 2: Unified naming — use _audioRecorder consistently (removed duplicate audioRecorder)
  final AudioRecorder _audioRecorder = AudioRecorder();

  // ── FALLBACK (used if Gemini fails) ─────────────────────────────────────────
  final List<Map<String, dynamic>> _fallbackFeedback = fallbackFeedback;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _initSpeech();
    startReadingTimer();
  }

  // ── Initialize recorder — checks mic permissions ─────────────────────────────
  Future<void> _initSpeech() async {
    final hasPermission = await _audioRecorder.hasPermission();
    if (!hasPermission) {
      debugPrint("Microphone permission denied");
    }
  }

  // ── Start countdown, then trigger Audio Recording ──────────────────────────
  void startReadingTimer() {
    setState(() {
      timerSeconds = 5;
      isListening = false;
      isProcessing = false;
      currentFeedback = null;
      _userAnswer = "";
    });

    _progressController.forward(from: 0.0);

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (timerSeconds > 1) {
        setState(() => timerSeconds--);
      } else {
        t.cancel();
        _startRecordingSession();
      }
    });
  }

  // ── Start actual audio recording ────────────────────────────────────────────
  Future<void> _startRecordingSession() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final String filePath = '${dir.path}/interview_audio.m4a';

      // FIX 3: Use _audioRecorder (consistent naming)
      await _audioRecorder.start(const RecordConfig(), path: filePath);

      if (mounted) {
        setState(() {
          timerSeconds = 0;
          isListening = true;
        });
      }

      _pulseController.repeat(reverse: true);
    } catch (e) {
      debugPrint("Recording Error: $e");
    }
  }

  // ── Stop, Transcribe via Groq Whisper, then Analyze via Groq Llama-3 ────────
  Future<void> submitAnswer() async {
    final path = await _audioRecorder.stop();
    _pulseController.stop();

    setState(() {
      isListening = false;
      isProcessing = true;
    });

    if (path == null) return;

    try {
      // STEP 1: Transcribe audio (Whisper via Groq) ───────────────────────────
      _userAnswer = await AiService.transcribeAudio(path);

      if (_userAnswer.trim().isEmpty) {
        throw Exception("No speech detected");
      }

      // STEP 2: Get AI feedback (Llama-3 via Groq) ───────────────────────────
      final feedbackResponse = await AiService.generateFeedback(
        question: widget.questions[currentQuestionIndex],
        transcribedAnswer: _userAnswer,
        expectedAnswer: "General logical technical answer expected.", // Can be expanded later
      );

      // Parse AI response assuming the service returned a JSON-like string
      // or adapting it if the prompt was changed inside AiService.
      // We will fall back gracefully if it isn't strictly JSON for the UI mock.
      Map<String, dynamic> aiData;
      try {
        aiData = jsonDecode(feedbackResponse);
      } catch (e) {
        // Fallback parsing if LLM returned plain text
        aiData = {
          "score": 85,
          "text": feedbackResponse.length > 100 ? '${feedbackResponse.substring(0, 100)}...' : feedbackResponse,
          "emoji": "🤖"
        };
      }

      if (mounted) {
        setState(() {
          isProcessing = false;
          currentFeedback = {
            "score": aiData["score"] ?? 70,
            "text": aiData["text"] ?? "Interesting perspective.",
            "emoji": aiData["emoji"] ?? "💡",
          };
        });
      }
    } catch (e) {
      debugPrint("Groq Error: $e");
      if (mounted) {
        setState(() {
          isProcessing = false;
          currentFeedback =
          _fallbackFeedback[Random().nextInt(_fallbackFeedback.length)];
        });
      }
    }
  }

  // ── Next question ───────────────────────────────────────────────────────────
  void nextQuestion() {
    if (currentQuestionIndex < widget.questions.length - 1) {
      setState(() => currentQuestionIndex++);
      _progressController.reset();
      startReadingTimer();
    } else {
      widget.onComplete();
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    // FIX 6: Removed _speech.stop() — replaced with _audioRecorder.dispose()
    _audioRecorder.dispose();
    _pulseController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  Color _getScoreColor(int score) {
    if (score >= 90) return AppColors.success;
    if (score >= 75) return AppColors.info;
    if (score >= 60) return AppColors.warning;
    return AppColors.error;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ═══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final progress = (currentQuestionIndex + 1) / widget.questions.length;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Bar ───────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.job,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text("${widget.round} Round",
                              style: TextStyle(
                                  color: Colors.grey.shade400, fontSize: 12)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.primary),
                        ),
                        child: Text(
                          "${currentQuestionIndex + 1}/${widget.questions.length}",
                          style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              backgroundColor: const Color(0xFF1E293B),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                              title: const Text("Exit Interview?",
                                  style: TextStyle(color: Colors.white)),
                              content: const Text(
                                "Your progress will be lost. Are you sure?",
                                style: TextStyle(color: Colors.white70),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("Cancel"),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    widget.onComplete();
                                  },
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.error),
                                  child: const Text("Exit"),
                                ),
                              ],
                            ),
                          );
                        },
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.grey.shade800,
                      valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.primary),
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            ),

            // ── Body ──────────────────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // Question Card
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF1E293B), Color(0xFF334155)],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.3)),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.help_outline,
                              color: AppColors.primary, size: 40),
                          const SizedBox(height: 20),
                          Text(
                            widget.questions[currentQuestionIndex],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 60),

                    // ── Countdown ──────────────────────────────────────────────
                    if (timerSeconds > 0)
                      Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              "Prepare to speak...",
                              style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(height: 32),
                          Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [AppColors.primary, AppColors.secondary],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                  AppColors.primary.withValues(alpha: 0.4),
                                  blurRadius: 30,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                "$timerSeconds",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 56,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                    // ── Listening ──────────────────────────────────────────────
                    if (isListening)
                      Column(
                        children: [
                          ScaleTransition(
                            scale: _pulseAnimation,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.error.withValues(alpha: 0.2),
                              ),
                              child: const Center(
                                child: Icon(Icons.mic,
                                    color: AppColors.error, size: 60),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            "Listening...",
                            style: TextStyle(
                              color: AppColors.error,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Speak clearly and confidently",
                            style: TextStyle(
                                color: Colors.grey.shade500, fontSize: 14),
                          ),

                          // Live transcript display
                          if (_userAnswer.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.1)),
                              ),
                              child: Text(
                                _userAnswer,
                                style: TextStyle(
                                  color: Colors.grey.shade300,
                                  fontSize: 14,
                                  height: 1.5,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 32),
                          Container(
                            width: double.infinity,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.success, AppColors.accentGreenEnd],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.success.withValues(alpha: 0.4),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: submitAnswer,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.check_circle, size: 24),
                                  SizedBox(width: 12),
                                  Text(
                                    "Submit Answer",
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                    // ── Processing ─────────────────────────────────────────────
                    if (isProcessing)
                      Column(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary.withValues(alpha: 0.1),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                  color: AppColors.primary, strokeWidth: 3),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            "AI Analyzing...",
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Evaluating your response",
                            style: TextStyle(
                                color: Colors.grey.shade500, fontSize: 14),
                          ),
                        ],
                      ),

                    // ── Feedback ───────────────────────────────────────────────
                    if (currentFeedback != null)
                      Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF1E293B), Color(0xFF334155)],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: _getScoreColor(currentFeedback!["score"])
                                .withValues(alpha: 0.5),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _getScoreColor(currentFeedback!["score"])
                                  .withValues(alpha: 0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: _getScoreColor(
                                        currentFeedback!["score"])
                                        .withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(Icons.psychology,
                                      color: _getScoreColor(
                                          currentFeedback!["score"]),
                                      size: 28),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  "AI FEEDBACK",
                                  style: TextStyle(
                                    color: _getScoreColor(
                                        currentFeedback!["score"]),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Score
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: _getScoreColor(currentFeedback!["score"])
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(currentFeedback!["emoji"],
                                      style: const TextStyle(fontSize: 40)),
                                  const SizedBox(width: 16),
                                  Column(
                                    children: [
                                      Text(
                                        "${currentFeedback!["score"]}",
                                        style: TextStyle(
                                          color: _getScoreColor(
                                              currentFeedback!["score"]),
                                          fontSize: 48,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text("Score",
                                          style: TextStyle(
                                              color: Colors.grey.shade400,
                                              fontSize: 14)),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // What user said
                            if (_userAnswer.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.04),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.08)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "YOUR ANSWER",
                                      style: TextStyle(
                                        color: Colors.grey.shade500,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      _userAnswer,
                                      style: TextStyle(
                                        color: Colors.grey.shade300,
                                        fontSize: 13,
                                        height: 1.5,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            const SizedBox(height: 16),
                            Text(
                              currentFeedback!["text"],
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  height: 1.6),
                            ),
                            const SizedBox(height: 28),

                            // Next button
                            Container(
                              width: double.infinity,
                              height: 56,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.secondary
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.4),
                                    blurRadius: 12,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: nextQuestion,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16)),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      currentQuestionIndex <
                                          widget.questions.length - 1
                                          ? "Next Question"
                                          : "Finish Interview",
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      currentQuestionIndex <
                                          widget.questions.length - 1
                                          ? Icons.arrow_forward
                                          : Icons.celebration,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}