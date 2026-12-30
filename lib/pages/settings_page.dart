import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/sensor_cubit.dart';
import '../widgets/settings_form.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan Ambang Batas')),
      body: BlocBuilder<SensorCubit, SensorState>(
        builder: (context, state) {
          if (state.thresholds.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          final cubit = context.read<SensorCubit>();
          return SettingsForm(
            initialThresholds: state.thresholds,
            onSave: (type, warning, danger) => cubit.saveThreshold(
              type,
              warning: warning,
              danger: danger,
            ),
          );
        },
      ),
    );
  }
}
