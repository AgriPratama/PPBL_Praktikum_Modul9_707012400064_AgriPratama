import 'package:hive_flutter/hive_flutter.dart';

import '../models/pembacaan_sensor.dart';

class HiveHelper {
  HiveHelper._internal();

  static final HiveHelper instance = HiveHelper._internal();
  static const boxName = 'pembacaanSensorBox';
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized && Hive.isBoxOpen(boxName)) return;
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(PembacaanSensorAdapter());
    }
    await Hive.openBox<PembacaanSensor>(boxName);
    _initialized = true;
  }

  Box<PembacaanSensor> get box => Hive.box<PembacaanSensor>(boxName);

  List<PembacaanSensor> getAll() {
    final data = box.values.toList();
    data.sort((a, b) => b.waktu.compareTo(a.waktu));
    return data;
  }

  // Hive membatasi kunci integer hingga 32 bit. Pertahankan kunci lama.
  Object _key(int id) =>
      id <= 0xffffffff && box.containsKey(id) ? id : id.toString();

  Future<void> save(PembacaanSensor reading) =>
      box.put(_key(reading.id), reading);

  Future<void> delete(int id) => box.delete(_key(id));
}
