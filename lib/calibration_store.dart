import 'package:shared_preferences/shared_preferences.dart';

/// Persists accelerometer calibration offsets (Lab 6, Task 2).
class CalibrationStore {
  static const _kX = 'offset_x';
  static const _kY = 'offset_y';
  static const _kZ = 'offset_z';

  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static Future<void> save(List<double> offsets) async {
    await _prefs.setDouble(_kX, offsets[0]);
    await _prefs.setDouble(_kY, offsets[1]);
    await _prefs.setDouble(_kZ, offsets[2]);
  }

  /// Returns [x, y, z] offsets; zeros if never calibrated.
  static Future<List<double>> load() async {
    return [
      await _prefs.getDouble(_kX) ?? 0.0,
      await _prefs.getDouble(_kY) ?? 0.0,
      await _prefs.getDouble(_kZ) ?? 0.0,
    ];
  }
}
