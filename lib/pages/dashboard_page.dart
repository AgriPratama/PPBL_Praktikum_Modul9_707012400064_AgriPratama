import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../cubits/sensor_cubit.dart';
import '../widgets/reading_form.dart';
import '../widgets/sensor_status_chip.dart';
import 'riwayat_sensor_page.dart';
import 'settings_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  void _showAddDialog(BuildContext context) {
    final cubit = context.read<SensorCubit>();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tambah Pembacaan Sensor'),
        content: ReadingForm(
          onSubmit: cubit.saveReading,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Sensor'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan ambang',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
            icon: const Icon(Icons.tune),
          ),
          IconButton(
            tooltip: 'Riwayat sensor',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RiwayatSensorPage()),
            ),
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Data'),
      ),
      body: BlocBuilder<SensorCubit, SensorState>(
        builder: (context, state) {
          if (state.status == SensorRequestStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.readings.isEmpty) {
            return const Center(
              child: Text('Belum ada data. Tambahkan pembacaan sensor.'),
            );
          }
          final cubit = context.read<SensorCubit>();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.shield)),
                  title: const Text('Status keseluruhan'),
                  trailing: SensorStatusChip(
                    status: cubit.overallStatus(state.readings),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text('Pembacaan terbaru',
                  style: Theme.of(context).textTheme.titleLarge),
              ...state.readings.take(5).map(
                    (reading) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.sensors),
                        title: Text(reading.jenisSensor),
                        subtitle: Text(
                          '${reading.nilai} • ${reading.lokasiPos}\n'
                          '${DateFormat('dd MMM yyyy, HH:mm').format(reading.waktu)}',
                        ),
                        isThreeLine: true,
                        trailing:
                            SensorStatusChip(status: cubit.statusFor(reading)),
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}
