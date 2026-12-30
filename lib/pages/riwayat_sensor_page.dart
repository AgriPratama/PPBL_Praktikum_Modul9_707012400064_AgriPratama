import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../cubits/sensor_cubit.dart';
import '../models/pembacaan_sensor.dart';
import '../widgets/reading_form.dart';
import '../widgets/sensor_status_chip.dart';

class RiwayatSensorPage extends StatelessWidget {
  const RiwayatSensorPage({super.key});

  void _edit(BuildContext context, PembacaanSensor reading) {
    final cubit = context.read<SensorCubit>();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Koreksi Pembacaan'),
        content: ReadingForm(
          initialReading: reading,
          onSubmit: cubit.saveReading,
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, PembacaanSensor reading) async {
    final cubit = context.read<SensorCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Hapus pembacaan?'),
        content: Text(
            '${reading.jenisSensor} • ${reading.lokasiPos} • ${reading.nilai}'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (confirmed != true) return;
    final deleted = await cubit.deleteReading(reading.id);
    if (messenger.mounted) {
      messenger.showSnackBar(SnackBar(
          content:
              Text(deleted ? 'Riwayat dihapus' : 'Gagal menghapus riwayat')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Sensor'),
        actions: [
          BlocBuilder<SensorCubit, SensorState>(
            builder: (context, state) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: SensorStatusChip(
                  status:
                      context.read<SensorCubit>().overallStatus(state.readings),
                ),
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<SensorCubit, SensorState>(
        builder: (context, state) {
          if (state.readings.isEmpty) {
            return const Center(child: Text('Belum ada riwayat sensor.'));
          }
          final cubit = context.read<SensorCubit>();
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: state.readings.length,
            itemBuilder: (context, index) {
              final reading = state.readings[index];
              return Dismissible(
                key: ValueKey(reading.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.only(right: 24),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (_) async {
                  await _delete(context, reading);
                  return false;
                },
                child: Card(
                  child: ListTile(
                    title: Text(reading.jenisSensor),
                    subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nilai: ${reading.nilai}\n'
                            'Lokasi: ${reading.lokasiPos}\n'
                            'Waktu: ${DateFormat('dd MMM yyyy, HH:mm').format(reading.waktu)}',
                          ),
                          SensorStatusChip(status: cubit.statusFor(reading))
                        ]),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                            tooltip: 'Hapus',
                            onPressed: () => _delete(context, reading),
                            icon: const Icon(Icons.delete_outline)),
                        IconButton(
                          tooltip: 'Koreksi',
                          onPressed: () => _edit(context, reading),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
