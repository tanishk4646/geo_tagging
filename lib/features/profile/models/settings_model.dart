class SettingsModel {
  bool darkModeEnabled;
  bool notificationsEnabled;
  bool backgroundSync;
  String languageCode;

  SettingsModel({
    this.darkModeEnabled = false,
    this.notificationsEnabled = true,
    this.backgroundSync = true,
    this.languageCode = 'en',
  });

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      darkModeEnabled: json['dark_mode'] ?? false,
      notificationsEnabled: json['notifications_enabled'] ?? true,
      backgroundSync: json['background_sync'] ?? true,
      languageCode: json['language_code'] ?? 'en',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dark_mode': darkModeEnabled,
      'notifications_enabled': notificationsEnabled,
      'background_sync': backgroundSync,
      'language_code': languageCode,
    };
  }

  @override
  String toString() {
    return 'SettingsModel(darkMode: $darkModeEnabled, notifications: $notificationsEnabled, backgroundSync: $backgroundSync, language: $languageCode)';
  }
}
