@TestOn('browser')
library;

import 'package:aiot_peringatan_dini_hive/cubits/sensor_cubit.dart';
import 'package:aiot_peringatan_dini_hive/models/pembacaan_sensor.dart';
import 'package:shared_preferences_web/shared_preferences_web.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Chrome: simpan, koreksi, buka kembali, periksa ambang dan hapus',
      () async {
    SharedPreferencesPlugin.registerWith(null);
    final cubit = SensorCubit();
    await cubit.init();
    expect(cubit.state.status, SensorRequestStatus.success);
    final now = DateTime.now();
    const type = 'Curah Hujan';
    final item = PembacaanSensor(
        id: now.millisecondsSinceEpoch,
        jenisSensor: type,
        nilai: 20,
        lokasiPos: 'Uji otomatis',
        waktu: now);
    expect(await cubit.saveReading(item), isTrue);
    expect(cubit.statusFor(cubit.state.readings.single), 'Waspada');
    expect(await cubit.saveReading(item.copyWith(nilai: 45)), isTrue);
    await cubit.saveThreshold(type, warning: 15, danger: 45);
    await Hive.close();
    await (await SharedPreferences.getInstance()).reload();
    await cubit.init();
    final saved = cubit.state.readings.single;
    expect(saved.id, item.id);
    expect(saved.nilai, 45);
    expect(saved.lokasiPos, item.lokasiPos);
    expect(cubit.overallStatus([saved]), 'Siaga');
    expect(await cubit.deleteReading(saved.id), isTrue);
    await Hive.close();
    await cubit.init();
    expect(cubit.state.readings, isEmpty);
    await cubit.close();
    await Hive.close();
  });
}
