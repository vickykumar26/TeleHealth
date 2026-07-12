import 'package:flutter_riverpod/legacy.dart';
import '../data/appointment_model.dart';

class AppointmentNotifier extends StateNotifier<List<Appointment>> {
  AppointmentNotifier() : super(_dummyAppointments);

  static final _dummyAppointments = [
    Appointment(
      patientId: 'PT-1042',
      patientName: 'Riya Verma',
      age: 29,
      phoneNumber: '+91 98765 43210',
      dateTime: DateTime.now().add(const Duration(hours: 2)),
      status: AppointmentStatus.confirmed,
    ),
    Appointment(
      patientId: 'PT-1077',
      patientName: 'Karan Mehta',
      age: 41,
      phoneNumber: '+91 91234 56789',
      dateTime: DateTime.now().add(const Duration(hours: 5)),
      status: AppointmentStatus.unconfirmed,
    ),
    Appointment(
      patientId: 'PT-1083',
      patientName: 'Vicky Kumar',
      age: 27,
      phoneNumber: '+91 91934 56609',
      dateTime: DateTime.now().add(const Duration(hours: 5)),
      status: AppointmentStatus.cancelled,
    ),
  ];

  void cancelAppointment(String patientId) {
    state = [
      for (final appointment in state)
        if (appointment.patientId == patientId)
          appointment.copyWith(status: AppointmentStatus.cancelled)
        else
          appointment,
    ];
  }
}

final appointmentProvider = StateNotifierProvider<AppointmentNotifier, List<Appointment>>((ref) {
  return AppointmentNotifier();
});