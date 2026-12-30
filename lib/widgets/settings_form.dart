import 'package:flutter/material.dart';

import '../services/settings_helper.dart';

class SettingsForm extends StatefulWidget {
  const SettingsForm({
    super.key,
    required this.initialThresholds,
    required this.onSave,
  });

  final Map<String, Map<String, double>> initialThresholds;
  final Future<void> Function(String type, double warning, double danger)
      onSave;

  @override
  State<SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<SettingsForm> {
  late final Map<String, TextEditingController> _warning;
  late final Map<String, TextEditingController> _danger;

  @override
  void initState() {
    super.initState();
    _warning = {
      for (final type in SettingsHelper.sensorTypes)
        type: TextEditingController(
          text: widget.initialThresholds[type]?['warning']?.toString() ?? '',
        ),
    };
    _danger = {
      for (final type in SettingsHelper.sensorTypes)
        type: TextEditingController(
          text: widget.initialThresholds[type]?['danger']?.toString() ?? '',
        ),
    };
  }

  @override
  void dispose() {
    for (final controller in _warning.values) {
      controller.dispose();
    }
    for (final controller in _danger.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final values = <String, (double, double)>{};
    for (final type in SettingsHelper.sensorTypes) {
      final warning = double.tryParse(_warning[type]!.text.trim());
      final danger = double.tryParse(_danger[type]!.text.trim());
      if (warning == null ||
          danger == null ||
          !warning.isFinite ||
          !danger.isFinite ||
          warning < 0 ||
          danger <= warning) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Nilai ambang $type tidak valid')),
        );
        return;
      }
      values[type] = (warning, danger);
    }
    try {
      for (final entry in values.entries) {
        await widget.onSave(entry.key, entry.value.$1, entry.value.$2);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pengaturan gagal disimpan')));
      }
      return;
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ambang batas berhasil disimpan')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Atur ambang status sensor. Nilai di bawah Waspada dianggap Aman.',
        ),
        const SizedBox(height: 16),
        ...SettingsHelper.sensorTypes.map(
          (type) => Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(type, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _warning[type],
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        const InputDecoration(labelText: 'Ambang Waspada'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _danger[type],
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        const InputDecoration(labelText: 'Ambang Siaga'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.save),
          label: const Text('Simpan Semua Pengaturan'),
        ),
      ],
    );
  }
}
