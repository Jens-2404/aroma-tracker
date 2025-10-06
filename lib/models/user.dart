import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

/// User model
@freezed
class User with _$User {
  const User._();

  const factory User({
    required String id,
    required String email,
    required String name,
    String? photoUrl,
    @Default([]) List<String> favoriteOils,
    @Default([]) List<String> allergies,
    @Default([]) List<String> preferences,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  /// Check if user has allergies
  bool get hasAllergies => allergies.isNotEmpty;

  /// Check if user has preferences
  bool get hasPreferences => preferences.isNotEmpty;
}
