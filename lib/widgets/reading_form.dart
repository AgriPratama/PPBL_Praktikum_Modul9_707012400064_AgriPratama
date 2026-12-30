import 'package:flutter/material.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/sensor_cubit.dart';
import '../models/pembacaan_sensor.dart';

class ReadingForm extends StatefulWidget {
  const ReadingForm({super.key, required this.onSubmit, this.initialReading});

  final Future<bool> Function(PembacaanSensor reading) onSubmit;
  final PembacaanSensor? initialReading;

  @override
  State<ReadingForm> createState() => _ReadingFormState();
}

class _ReadingFormState extends State<ReadingForm> {
  final _formKey = GlobalKey<FormState>();
  late String _type;
  late final TextEditingController _value;
  late final TextEditingController _location;

  @override
  void initState() {
    super.initState();
    _type = widget.initialReading?.jenisSensor ?? 'Ketinggian Air';
    _value = TextEditingController(
      text: widget.initialReading?.nilai.toString() ?? '',
    );
    _location = TextEditingController(
      text: widget.initialReading?.lokasiPos ?? '',
    );
  }

  @override
  void dispose() {
    _value.dispose();
    _location.dispose();
    super.dispose();
  }

  bool _saving = false;
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final saved = await widget.onSubmit(PembacaanSensor(
      id: widget.initialReading?.id ?? DateTime.now().millisecondsSinceEpoch,
      jenisSensor: _type,
      nilai: double.parse(_value.text.trim()),
      lokasiPos: _location.text.trim(),
      waktu: widget.initialReading?.waktu ?? DateTime.now(),
    ));
    if (!mounted) return;
    if (saved) {
      Navigator.pop(context);
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Jenis sensor'),
              items: const [
                DropdownMenuItem(
                    value: 'Ketinggian Air', child: Text('Ketinggian Air')),
                DropdownMenuItem(
                    value: 'Pergeseran Tanah', child: Text('Pergeseran Tanah')),
                DropdownMenuItem(
                    value: 'Curah Hujan', child: Text('Curah Hujan')),
              ],
              onChanged: (value) => setState(() => _type = value!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _value,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Nilai sensor'),
              validator: (value) {
                final number = double.tryParse(value?.trim() ?? '');
                if (number == null || !number.isFinite) {
                  return 'Masukkan angka yang valid';
                }
                if (number < 0) return 'Nilai tidak boleh negatif';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _location,
              decoration: const InputDecoration(labelText: 'Lokasi pos'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Lokasi wajib diisi'
                  : null,
            ),
            if (context.watch<SensorCubit>().state.errorMessage
                case final String message)
              Text(message,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _submit,
                icon: const Icon(Icons.save),
                label: Text(widget.initialReading == null
                    ? 'Simpan Pembacaan'
                    : 'Simpan Perubahan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
