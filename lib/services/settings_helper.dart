import 'package:shared_preferences/shared_preferences.dart';

class SettingsHelper {
  SettingsHelper._internal();

  static final SettingsHelper instance = SettingsHelper._internal();

  static const sensorTypes = [
    'Ketinggian Air',
    'Pergeseran Tanah',
    'Curah Hujan',
  ];

  String _key(String type, String level) {
    return '${type.toLowerCase().replaceAll(' ', '_')}_$level';
  }

  Future<Map<String, Map<String, double>>> loadThresholds() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      for (final type in sensorTypes)
        type: {
          'warning': prefs.getDouble(_key(type, 'warning')) ??
              _default(type, 'warning'),
          'danger':
              prefs.getDouble(_key(type, 'danger')) ?? _default(type, 'danger'),
        },
    };
  }

  Future<void> saveThreshold(
    String type, {
    required double warning,
    required double danger,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setDouble(_key(type, 'warning'), warning) ||
        !await prefs.setDouble(_key(type, 'danger'), danger)) {
      throw StateError('Gagal menyimpan ambang');
    }
  }

  double _default(String type, String level) {
    if (type == 'Ketinggian Air') return level == 'warning' ? 50 : 80;
    if (type == 'Pergeseran Tanah') return level == 'warning' ? 5 : 10;
    return level == 'warning' ? 20 : 50;
  }
}
