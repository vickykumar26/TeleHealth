import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/appointment_notifier.dart';


void confirmCancel(BuildContext context, WidgetRef ref, String patientId) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Cancel Appointment'),
      content: const Text('Are you sure you want to cancel this appointment?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('No')),
        TextButton(
          onPressed: () {
            ref.read(appointmentProvider.notifier).cancelAppointment(patientId);
            Navigator.pop(ctx);
          },
          child: const Text('Yes, Cancel'),
        ),
      ],
    ),
  );
}