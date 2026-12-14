import 'package:shared_database/shared_database.dart';

class SettingsRepository {
  static const _darkModeKey = 'messenger.dark_mode';

  Future<bool> loadDarkMode() async {
    final value = await SharedDatabase.getPreference(_darkModeKey);
    return value == 'true';
  }

  Future<void> saveDarkMode(bool value) =>
      SharedDatabase.setPreference(_darkModeKey, value.toString());
}