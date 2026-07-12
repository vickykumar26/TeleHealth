import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../notes/presentation/notes_screen.dart';
import '../../video_call/presentation/video_call_screen.dart';
import '../application/appointment_notifier.dart';
import '../data/appointment_model.dart';
import '../widgets/action_button.dart';
import '../widgets/info_row.dart';

class AppointmentCard extends ConsumerWidget {
  final Appointment appointment;

  const AppointmentCard({super.key, required this.appointment});

  Color _statusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.confirmed:
        return Colors.green;
      case AppointmentStatus.unconfirmed:
        return Colors.orange;
      case AppointmentStatus.cancelled:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFormatted = DateFormat('dd MMM yyyy, hh:mm a').format(appointment.dateTime);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  appointment.patientName,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(appointment.status).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    appointment.status.label,
                    style: TextStyle(
                      color: _statusColor(appointment.status),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InfoRow(icon: Icons.badge_outlined, label: 'Patient ID', value: appointment.patientId,),
            InfoRow(icon: Icons.cake_outlined, label: 'Age', value: '${appointment.age} years',),
            InfoRow(icon: Icons.phone_outlined, label: 'Phone', value: appointment.phoneNumber,),
            InfoRow(icon: Icons.calendar_today_outlined, label: 'Appointment', value: dateFormatted,),
            const SizedBox(height: 16),
            ActionButton(appointment: appointment),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NotesScreen(
                        patientId: appointment.patientId,
                        patientName: appointment.patientName,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.note_alt_outlined),
                label: const Text('Session Notes'),
              ),
            ),
          ],
        ),
      ),
    );
  }

}