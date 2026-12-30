import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/pembacaan_sensor.dart';
import '../services/hive_helper.dart';
import '../services/settings_helper.dart';

enum SensorRequestStatus { initial, loading, success, failure }

class SensorState {
  final SensorRequestStatus status;
  final List<PembacaanSensor> readings;
  final Map<String, Map<String, double>> thresholds;
  final String? errorMessage;

  const SensorState({
    this.status = SensorRequestStatus.initial,
    this.readings = const [],
    this.thresholds = const {},
    this.errorMessage,
  });

  SensorState copyWith({
    SensorRequestStatus? status,
    List<PembacaanSensor>? readings,
    Map<String, Map<String, double>>? thresholds,
    String? errorMessage,
  }) {
    return SensorState(
      status: status ?? this.status,
      readings: readings ?? this.readings,
      thresholds: thresholds ?? this.thresholds,
      errorMessage: errorMessage,
    );
  }
}

class SensorCubit extends Cubit<SensorState> {
  SensorCubit({HiveHelper? hive, SettingsHelper? settings})
      : _hive = hive ?? HiveHelper.instance,
        _settings = settings ?? SettingsHelper.instance,
        super(const SensorState());

  final HiveHelper _hive;
  final SettingsHelper _settings;

  Future<void> init() async {
    emit(state.copyWith(status: SensorRequestStatus.loading));
    try {
      await _hive.init();
      final readings = _hive.getAll();
      final thresholds = await _settings.loadThresholds();
      emit(state.copyWith(
        status: SensorRequestStatus.success,
        readings: readings,
        thresholds: thresholds,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: SensorRequestStatus.failure,
        errorMessage: 'Penyimpanan gagal dimuat: $error',
      ));
    }
  }

  Future<void> reload() async {
    emit(state.copyWith(
      status: SensorRequestStatus.success,
      readings: _hive.getAll(),
    ));
  }

  Future<bool> saveReading(PembacaanSensor reading) async {
    try {
      await _hive.save(reading);
      await reload();
      return true;
    } catch (error) {
      emit(state.copyWith(
        status: SensorRequestStatus.failure,
        errorMessage: 'Data gagal disimpan: $error',
      ));
      return false;
    }
  }

  Future<bool> deleteReading(int id) async {
    try {
      await _hive.delete(id);
      await reload();
      return true;
    } catch (error) {
      emit(state.copyWith(
        status: SensorRequestStatus.failure,
        errorMessage: 'Data gagal dihapus: $error',
      ));
      return false;
    }
  }

  Future<void> saveThreshold(
    String type, {
    required double warning,
    required double danger,
  }) async {
    await _settings.saveThreshold(type, warning: warning, danger: danger);
    final thresholds = await _settings.loadThresholds();
    emit(state.copyWith(thresholds: thresholds));
  }

  String statusFor(PembacaanSensor reading) {
    final limits = state.thresholds[reading.jenisSensor] ??
        const {'warning': 20.0, 'danger': 50.0};
    if (reading.nilai >= limits['danger']!) return 'Siaga';
    if (reading.nilai >= limits['warning']!) return 'Waspada';
    return 'Aman';
  }

  String overallStatus(List<PembacaanSensor> readings) {
    if (readings.isEmpty) return "Belum ada data";
    final latest = <String, PembacaanSensor>{};
    for (final reading in readings) {
      latest.putIfAbsent(reading.jenisSensor, () => reading);
    }

    var highest = 0;
    var result = 'Aman';
    for (final reading in latest.values) {
      final current = switch (statusFor(reading)) {
        'Siaga' => 2,
        'Waspada' => 1,
        _ => 0,
      };
      if (current > highest) {
        highest = current;
        result = statusFor(reading);
      }
    }
    return result;
  }
}
