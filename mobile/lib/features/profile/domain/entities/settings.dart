/// App settings entity (Domain layer)
class AppSettings {
  final String userId;
  final String language;
  final String theme;
  final bool darkMode;
  final bool biometricEnabled;
  final bool analyticsEnabled;
  final Map<String, dynamic>? customSettings;
  final DateTime? updatedAt;
  
  const AppSettings({
    required this.userId,
    this.language = 'en',
    this.theme = 'system',
    this.darkMode = false,
    this.biometricEnabled = false,
    this.analyticsEnabled = true,
    this.customSettings,
    this.updatedAt,
  });
  
  /// Create default settings
  factory AppSettings.defaults(String userId) {
    return AppSettings(
      userId: userId,
      language: 'en',
      theme: 'system',
      darkMode: false,
      biometricEnabled: false,
      analyticsEnabled: true,
    );
  }
  
  /// Copy with method for immutability
  AppSettings copyWith({
    String? language,
    String? theme,
    bool? darkMode,
    bool? biometricEnabled,
    bool? analyticsEnabled,
    Map<String, dynamic>? customSettings,
  }) {
    return AppSettings(
      userId: userId,
      language: language ?? this.language,
      theme: theme ?? this.theme,
      darkMode: darkMode ?? this.darkMode,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      customSettings: customSettings ?? this.customSettings,
      updatedAt: DateTime.now(),
    );
  }
}

