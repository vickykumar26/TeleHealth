/*
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:telehealth_app/features/appointment/presentation/appointment_card.dart';
import '../../appointment/application/appointment_notifier.dart';
import '../../auth/application/auth_notifier.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () {
              ref.read(authNotifierProvider.notifier).logout();
            },
          ),
        ],
      ),
      body: Expanded(
        child: Consumer(
          builder: (context, ref, child) {
            final appointments = ref.watch(appointmentProvider);
            return ListView.builder(
              itemCount: appointments.length,
              itemBuilder: (context, index) {
                return AppointmentCard(appointment: appointments[index]);
              },
            );
          },
        ),
      ),
    );
  }
}*/
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:telehealth_app/features/appointment/presentation/appointment_card.dart';
import '../../appointment/application/appointment_notifier.dart';
import '../../auth/application/auth_notifier.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () {
              ref.read(authNotifierProvider.notifier).logout();
            },
          ),
        ],
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final appointments = ref.watch(appointmentProvider);
          return ListView.builder(
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              return AppointmentCard(appointment: appointments[index]);
            },
          );
        },
      ),
    );
  }
}
