import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';

class AiService {
  static final String _groqApiKey = dotenv.env['GROQ_API_KEY'] ?? '';

  /// Transcribes audio using Groq's Whisper model
  static Future<String> transcribeAudio(String filePath) async {
    if (_groqApiKey.isEmpty) {
      throw Exception("Groq API key not found in .env");
    }

    debugPrint('Starting transcription for: $filePath');
    final uri = Uri.parse('https://api.groq.com/openai/v1/audio/transcriptions');
    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer $_groqApiKey'
      ..fields['model'] = 'whisper-large-v3-turbo'
      ..fields['response_format'] = 'json';
      
    request.files.add(await http.MultipartFile.fromPath('file', filePath));

    try {
      final response = await request.send();
      final responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final Map<String, dynamic> result = jsonDecode(responseData);
        debugPrint('Transcription successful');
        return result['text'] ?? '';
      } else {
        debugPrint('Transcription error: ${response.statusCode} - $responseData');
        throw Exception('Transcription failed: $responseData');
      }
    } catch (e) {
      debugPrint('Network error during transcription: $e');
      throw Exception('Network error: $e');
    }
  }

  /// Generates feedback via Chat Completions (LLaMA-3)
  static Future<String> generateFeedback({
    required String question,
    required String transcribedAnswer, 
    required String expectedAnswer,
  }) async {
    if (_groqApiKey.isEmpty) {
      throw Exception("Groq API key not found in .env");
    }

    final uri = Uri.parse('https://api.groq.com/openai/v1/chat/completions');
    
    final systemPrompt = """
You are an expert technical interviewer evaluating a candidate's answer.
Question: "$question"
Expected Answer Key Points: "$expectedAnswer"

Evaluate the user's spoken answer: "$transcribedAnswer"

Provide constructive feedback focusing on:
1. Accuracy: Did they cover the main points?
2. Clarity: Was the explanation clear?
3. Missing Points: What did they miss from the expected answer?

Keep your response concise, encouraging, and formatted with bullet points.
""";

    try {
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $_groqApiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'llama3-8b-8192',
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': 'Please provide feedback on my answer.'}
          ],
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        debugPrint('Groq API Error: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to generate feedback');
      }
    } catch (e) {
      debugPrint('Network error during feedback generation: $e');
      throw Exception('Network error: $e');
    }
  }

  /// Parses raw resume text into JSON
  static Future<Map<String, dynamic>?> parseResumeWithLLM(String rawText) async {
    if (_groqApiKey.isEmpty) {
      debugPrint('Groq API key missing for parsing.');
      return null;
    }

    final prompt = """
Extract the following information from the resume text and format it STRICTLY as a JSON object.
Do not include any markdown formatting, headers, or conversational text. JUST the JSON.

Required JSON Structure:
{
  "name": "Full Name",
  "email": "Email Address",
  "phone": "Phone Number",
  "summary": "Brief professional summary (3-4 sentences)",
  "skills": ["Skill 1", "Skill 2", "..."],
  "experience": [
    {
      "title": "Job Title",
      "company": "Company Name",
      "duration": "Start Date - End Date",
      "description": "Brief description of role"
    }
  ],
  "education": [
    {
      "degree": "Degree Name",
      "institution": "University/School",
      "year": "Graduation Year"
    }
  ]
}

Resume Text:
$rawText
""";

    try {
      debugPrint('Calling Groq to parse resume text (length: ${rawText.length})...');
      final response = await http.post(
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
        headers: {
          'Authorization': 'Bearer $_groqApiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'llama3-8b-8192',
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
          'temperature': 0.1, // Low temp for more deterministic parsing
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String content = data['choices'][0]['message']['content'];
        
        // Clean up markdown code blocks if the LLM adds them despite instructions
        content = content.replaceAll('```json', '').replaceAll('```', '').trim();
        
        return jsonDecode(content);
      } else {
        debugPrint('Groq Parsing Error: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Error parsing with LLM: $e');
      return null;
    }
  }
}
