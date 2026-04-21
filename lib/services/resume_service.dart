import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';

class ResumeService {
  static final String _affindaApiKey = dotenv.env['AFFINDA_API_KEY'] ?? '';
  static final String _affindaWorkspace = dotenv.env['AFFINDA_WORKSPACE_ID'] ?? '';

  /// Uploads a file to Affinda and extracts its raw text
  static Future<String?> extractTextFromAffinda(String filePath) async {
    if (_affindaApiKey.isEmpty || _affindaWorkspace.isEmpty) {
      debugPrint('Affinda API credentials missing in .env');
      return null;
    }

    try {
      debugPrint('Uploading to Affinda...');
      final uri = Uri.parse('https://api.affinda.com/v3/documents');
      final request = http.MultipartRequest('POST', uri)
        ..headers['Authorization'] = 'Bearer $_affindaApiKey'
        ..fields['workspace'] = _affindaWorkspace
        ..fields['wait'] = 'true'; // Wait for processing to complete
        
      request.files.add(await http.MultipartFile.fromPath('file', filePath));

      final response = await request.send();
      final responseData = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        final result = jsonDecode(responseData);
        String extractedText = '';

        // Safely extract the raw text
        if (result['data'] != null && result['data']['rawText'] != null) {
          extractedText = result['data']['rawText'];
        } 
        
        // Fallback: Reconstruct text from parsed fields if rawText is empty or missing
        if (extractedText.isEmpty) {
          debugPrint('Warning: rawText is empty, attempting to reconstruct from parsed data...');
          extractedText = _reconstructTextFromParsed(result);
        }

        if (extractedText.isEmpty) {
          debugPrint('Error: Could not extract any text from the document.');
          return null;
        }

        debugPrint('Affinda extraction successful. Extracted ${extractedText.length} characters.');
        return extractedText;
      } else {
        debugPrint('Affinda API Error: ${response.statusCode} - $responseData');
        return null;
      }
    } catch (e) {
      debugPrint('Error calling Affinda API: $e');
      return null;
    }
  }

  /// Helper method to reconstruct text from Affinda's parsed JSON if rawText fails
  static String _reconstructTextFromParsed(Map<String, dynamic> result) {
     if (result['data'] == null) return '';
        
        StringBuffer buffer = StringBuffer();
        final data = result['data'];
        
        // Add name
        if (data['name'] != null && data['name']['raw'] != null) {
          buffer.writeln(data['name']['raw']);
        }
        
        // Add contact info
        if (data['emails'] != null) {
          for (var email in data['emails']) {
            if (email['parsed'] != null) buffer.writeln(email['parsed']);
          }
        }
        
        // Add summary
        if (data['summary'] != null) {
          buffer.writeln("\nSummary:");
          buffer.writeln(data['summary']);
        }
        
        // Add skills
        if (data['skills'] != null) {
          buffer.writeln("\nSkills:");
          for (var skill in data['skills']) {
            if (skill['name'] != null) buffer.writeln("- ${skill['name']}");
          }
        }
        
        // Add work experience
        if (data['workExperience'] != null) {
          buffer.writeln("\nExperience:");
          for (var exp in data['workExperience']) {
             if (exp['jobTitle'] != null) buffer.writeln("Title: ${exp['jobTitle']}");
             if (exp['organization'] != null) buffer.writeln("Company: ${exp['organization']}");
             if (exp['jobDescription'] != null) buffer.writeln(exp['jobDescription']);
             buffer.writeln("---");
          }
        }
        
        // Add education
        if (data['education'] != null) {
          buffer.writeln("\nEducation:");
          for (var edu in data['education']) {
             if (edu['organization'] != null) buffer.writeln(edu['organization']);
             if (edu['accreditation'] != null && edu['accreditation']['inputStr'] != null) {
                 buffer.writeln(edu['accreditation']['inputStr']);
             }
          }
        }
        
        return buffer.toString();
  }
}
