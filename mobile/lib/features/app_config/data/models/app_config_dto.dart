import '../../domain/entities/app_config.dart';

/// Data Transfer Object for App Configuration
class AppConfigDTO {
  final Map<String, dynamic> brandColors;
  final Map<String, dynamic>? gradients;
  final Map<String, dynamic> typography;
  final Map<String, dynamic> featureFlags;
  final Map<String, dynamic>? stripe;
  final Map<String, dynamic>? apple;
  final Map<String, dynamic>? google;
  final Map<String, dynamic>? firebase;
  final Map<String, dynamic> appVersioning;
  final Map<String, dynamic> urls;
  final Map<String, dynamic> config;

  AppConfigDTO({
    required this.brandColors,
    this.gradients,
    required this.typography,
    required this.featureFlags,
    this.stripe,
    this.apple,
    this.google,
    this.firebase,
    required this.appVersioning,
    required this.urls,
    required this.config,
  });

  factory AppConfigDTO.fromJson(Map<String, dynamic> json) {
    return AppConfigDTO(
      brandColors: json['brand_colors'] as Map<String, dynamic>,
      gradients: json['gradients'] as Map<String, dynamic>?,
      typography: json['typography'] as Map<String, dynamic>,
      featureFlags: json['feature_flags'] as Map<String, dynamic>,
      stripe: json['stripe'] as Map<String, dynamic>?,
      apple: json['apple'] as Map<String, dynamic>?,
      google: json['google'] as Map<String, dynamic>?,
      firebase: json['firebase'] as Map<String, dynamic>?,
      appVersioning: json['app_versioning'] as Map<String, dynamic>,
      urls: json['urls'] as Map<String, dynamic>,
      config: json['config'] as Map<String, dynamic>,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'brand_colors': brandColors,
      'gradients': gradients,
      'typography': typography,
      'feature_flags': featureFlags,
      'stripe': stripe,
      'apple': apple,
      'google': google,
      'firebase': firebase,
      'app_versioning': appVersioning,
      'urls': urls,
      'config': config,
    };
  }

  AppConfig toEntity() {
    return AppConfig(
      brandColors: brandColors,
      gradients: gradients,
      typography: typography,
      featureFlags: featureFlags,
      stripe: stripe,
      apple: apple,
      google: google,
      firebase: firebase,
      appVersioning: appVersioning,
      urls: urls,
      config: config,
    );
  }
}

