/// An interview entry on the interviewer dashboard.
class Interview {
  final String id;
  final String intervieweeName;
  final String phone;
  final String date;
  final String time;
  final String role;
  final String experience;
  final String status;
  final int? rating;

  const Interview({
    required this.id,
    required this.intervieweeName,
    required this.phone,
    required this.date,
    required this.time,
    required this.role,
    required this.experience,
    required this.status,
    this.rating,
  });
}
