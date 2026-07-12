enum AppointmentStatus { confirmed, unconfirmed, cancelled }

extension AppointmentStatusX on AppointmentStatus {
  String get label {
    switch (this) {
      case AppointmentStatus.confirmed:
        return 'Confirmed';
      case AppointmentStatus.unconfirmed:
        return 'Unconfirmed';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class Appointment {
  final String patientName;
  final String patientId;
  final int age;
  final String phoneNumber;
  final DateTime dateTime;
  final AppointmentStatus status;

  const Appointment({
    required this.patientName,
    required this.patientId,
    required this.age,
    required this.phoneNumber,
    required this.dateTime,
    required this.status,
  });

  Appointment copyWith({AppointmentStatus? status}) {
    return Appointment(
      patientName: patientName,
      patientId: patientId,
      age: age,
      phoneNumber: phoneNumber,
      dateTime: dateTime,
      status: status ?? this.status,
    );
  }
}