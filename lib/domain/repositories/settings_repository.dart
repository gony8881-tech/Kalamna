import '../entities/user_settings.dart';

abstract interface class SettingsRepository {
  Future<UserSettings> loadSettings();
  Future<void> saveSettings(UserSettings settings);
}
