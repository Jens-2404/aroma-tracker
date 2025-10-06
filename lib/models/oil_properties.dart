import 'package:freezed_annotation/freezed_annotation.dart';

part 'oil_properties.freezed.dart';
part 'oil_properties.g.dart';

/// Scent note type
enum ScentNote {
  @JsonValue('top')
  top,
  @JsonValue('middle')
  middle,
  @JsonValue('base')
  base,
}

/// Therapeutic property
enum TherapeuticProperty {
  @JsonValue('calming')
  calming,
  @JsonValue('energizing')
  energizing,
  @JsonValue('focusing')
  focusing,
  @JsonValue('uplifting')
  uplifting,
  @JsonValue('grounding')
  grounding,
  @JsonValue('purifying')
  purifying,
  @JsonValue('soothing')
  soothing,
  @JsonValue('balancing')
  balancing,
  @JsonValue('refreshing')
  refreshing,
  @JsonValue('warming')
  warming,
}

/// Oil Properties (Master data for essential oils)
@freezed
class OilProperties with _$OilProperties {
  const OilProperties._();

  const factory OilProperties({
    required String id,
    required String commonName,
    required String botanicalName,
    required String origin,
    required ScentNote scentNote,
    required String scentDescription,
    @Default([]) List<TherapeuticProperty> therapeuticProperties,
    @Default([]) List<String> benefits,
    @Default([]) List<String> safetyWarnings,
    @Default([]) List<String> contraindications,
    @Default([]) List<String> blendsWellWith,
    String? dilutionRecommendation,
    int? shelfLifeSealedMonths,
    int? shelfLifeOpenMonths,
    String? extractionMethod,
    String? aromaStrength, // e.g., "strong", "medium", "subtle"
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _OilProperties;

  factory OilProperties.fromJson(Map<String, dynamic> json) =>
      _$OilPropertiesFromJson(json);

  /// Get recommended shelf life for sealed oil in days
  int get shelfLifeSealedDays {
    if (shelfLifeSealedMonths != null) {
      return shelfLifeSealedMonths! * 30;
    }
    return 912; // Default 2.5 years
  }

  /// Get recommended shelf life for open oil in days
  int get shelfLifeOpenDays {
    if (shelfLifeOpenMonths != null) {
      return shelfLifeOpenMonths! * 30;
    }
    return 365; // Default 12 months
  }
}
