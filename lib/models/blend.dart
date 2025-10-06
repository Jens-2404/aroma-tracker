import 'package:freezed_annotation/freezed_annotation.dart';

part 'blend.freezed.dart';
part 'blend.g.dart';

/// Blend ingredient (oil + drops)
@freezed
class BlendIngredient with _$BlendIngredient {
  const factory BlendIngredient({
    required String oilId,
    required String oilName,
    required int drops,
  }) = _BlendIngredient;

  factory BlendIngredient.fromJson(Map<String, dynamic> json) =>
      _$BlendIngredientFromJson(json);
}

/// Blend purpose/occasion
enum BlendPurpose {
  @JsonValue('relaxation')
  relaxation,
  @JsonValue('energy')
  energy,
  @JsonValue('focus')
  focus,
  @JsonValue('sleep')
  sleep,
  @JsonValue('mood')
  mood,
  @JsonValue('immune')
  immune,
  @JsonValue('cleaning')
  cleaning,
  @JsonValue('meditation')
  meditation,
  @JsonValue('custom')
  custom,
}

/// User-created blend/mixture
@freezed
class Blend with _$Blend {
  const Blend._();

  const factory Blend({
    required String id,
    required String userId,
    required String name,
    String? description,
    required List<BlendIngredient> recipe,
    BlendPurpose? purpose,
    int? rating, // 1-5 stars
    String? notes,
    @Default([]) List<String> photoUrls,
    @Default(0) int usageCount,
    DateTime? lastUsedAt,
    @Default(false) bool isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Blend;

  factory Blend.fromJson(Map<String, dynamic> json) => _$BlendFromJson(json);

  /// Total drops in the blend
  int get totalDrops {
    return recipe.fold(0, (sum, ingredient) => sum + ingredient.drops);
  }

  /// Number of oils in the blend
  int get oilCount => recipe.length;

  /// Check if blend has rating
  bool get hasRating => rating != null && rating! > 0;

  /// Average rating score (0.0 - 5.0)
  double get ratingScore => rating?.toDouble() ?? 0.0;
}
