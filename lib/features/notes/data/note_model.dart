class SessionNote {
  final String id;
  final String patientId;
  final String content;
  final DateTime createdAt;

  const SessionNote({
    required this.id,
    required this.patientId,
    required this.content,
    required this.createdAt,
  });
}