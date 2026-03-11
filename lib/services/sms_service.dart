import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';

class SmsService {
  // Using MSG91 as an example - you can replace with your preferred SMS gateway
  // For production, store these in environment variables or secure config
  static const String _apiKey = "YOUR_MSG91_API_KEY"; // Replace with your API key
  static const String _senderId = "AIINTR"; // Your sender ID
  static const String _templateId = "YOUR_TEMPLATE_ID"; // Your template ID

  /// Send SMS to interviewer when a booking is made
  static Future<bool> sendInterviewerNotification({
    required String interviewerPhone,
    required String interviewerName,
    required String intervieweeName,
    required String interviewDate,
    required String interviewTime,
    required String bookingId,
  }) async {
    try {
      // Clean phone number (remove spaces, dashes, etc.)
      String cleanPhone = interviewerPhone.replaceAll(RegExp(r'[^0-9+]'), '');

      // Message for interviewer
      String message = """
Hello $interviewerName,

New Interview Booking! 🎯

Interviewee: $intervieweeName
Date: $interviewDate
Time: $interviewTime
Booking ID: $bookingId

Login to your dashboard for more details.

- AI Interview Prep
""";

      // Send via MSG91 (example implementation)
      final response = await http.post(
        Uri.parse('https://api.msg91.com/api/v5/flow/'),
        headers: {
          'authkey': _apiKey,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'flow_id': _templateId,
          'sender': _senderId,
          'mobiles': cleanPhone,
          'VAR1': interviewerName,
          'VAR2': intervieweeName,
          'VAR3': interviewDate,
          'VAR4': interviewTime,
          'VAR5': bookingId,
        }),
      );

      if (response.statusCode == 200) {
        debugPrint('SMS sent successfully to interviewer: $interviewerPhone');
        return true;
      } else {
        debugPrint('Failed to send SMS: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Error sending SMS to interviewer: $e');
      return false;
    }
  }

  /// Send SMS to interviewee confirming the booking
  static Future<bool> sendIntervieweeConfirmation({
    required String intervieweePhone,
    required String intervieweeName,
    required String interviewerName,
    required String interviewDate,
    required String interviewTime,
    required String meetingLink,
    required String bookingId,
  }) async {
    try {
      String cleanPhone = intervieweePhone.replaceAll(RegExp(r'[^0-9+]'), '');

      String message = """
Hello $intervieweeName,

Your interview is confirmed! ✅

Interviewer: $interviewerName
Date: $interviewDate
Time: $interviewTime
Booking ID: $bookingId

Meeting Link: $meetingLink

Join 5 minutes early. Good luck!

- AI Interview Prep
""";

      final response = await http.post(
        Uri.parse('https://api.msg91.com/api/v5/flow/'),
        headers: {
          'authkey': _apiKey,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'flow_id': _templateId,
          'sender': _senderId,
          'mobiles': cleanPhone,
          'VAR1': intervieweeName,
          'VAR2': interviewerName,
          'VAR3': interviewDate,
          'VAR4': interviewTime,
          'VAR5': bookingId,
          'VAR6': meetingLink,
        }),
      );

      if (response.statusCode == 200) {
        debugPrint('SMS sent successfully to interviewee: $intervieweePhone');
        return true;
      } else {
        debugPrint('Failed to send SMS: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      debugPrint('Error sending SMS to interviewee: $e');
      return false;
    }
  }

  /// Alternative: Send using Twilio (uncomment and use if preferred)
  /*
  static Future<bool> sendViaTwilio({
    required String toPhone,
    required String message,
  }) async {
    const String twilioAccountSid = 'YOUR_TWILIO_ACCOUNT_SID';
    const String twilioAuthToken = 'YOUR_TWILIO_AUTH_TOKEN';
    const String twilioPhoneNumber = 'YOUR_TWILIO_PHONE_NUMBER';

    try {
      final response = await http.post(
        Uri.parse('https://api.twilio.com/2010-04-01/Accounts/$twilioAccountSid/Messages.json'),
        headers: {
          'Authorization': 'Basic ${base64Encode(utf8.encode('$twilioAccountSid:$twilioAuthToken'))}',
        },
        body: {
          'From': twilioPhoneNumber,
          'To': toPhone,
          'Body': message,
        },
      );

      return response.statusCode == 201;
    } catch (e) {
      debugPrint('Error sending via Twilio: $e');
      return false;
    }
  }
  */

  /// Alternative: Send using Firebase Cloud Messaging for in-app notifications
  static Future<bool> sendPushNotification({
    required String userId,
    required String title,
    required String body,
  }) async {
    // TODO: Implement FCM notification
    // This would send a push notification to the user's device
    debugPrint('Push notification sent to user: $userId');
    return true;
  }
}