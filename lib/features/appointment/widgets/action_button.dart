import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../video_call/presentation/video_call_screen.dart';
import '../data/appointment_model.dart';
import 'confirm_cancel.dart';

class ActionButton extends ConsumerWidget {
  final Appointment appointment;

  const ActionButton({
    super.key,
    required this.appointment,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (appointment.status == AppointmentStatus.unconfirmed) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () => confirmCancel(context, ref, appointment.patientId),
          icon: const Icon(Icons.cancel_outlined, color: Colors.red),
          label: const Text('Cancel Appointment', style: TextStyle(color: Colors.red)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.red),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      );
    }

    if (appointment.status == AppointmentStatus.confirmed) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => VideoCallScreen(
                  roomId: appointment.patientId,
                  patientName: appointment.patientName,
                ),
              ),
            );
          },
          icon: const Icon(Icons.videocam_outlined),
          label: const Text('Start Video Call'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}