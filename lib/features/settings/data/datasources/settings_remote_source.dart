abstract class SettingsRemoteSource {
  Future<Map<String, dynamic>> loadSettings(String userId);
  Future<void> saveSettings(String userId, Map<String, dynamic> settings);
}
