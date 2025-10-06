import 'package:freezed_annotation/freezed_annotation.dart';

part 'essential_oil.freezed.dart';
part 'essential_oil.g.dart';

/// Oil status enum
enum OilStatus {
  @JsonValue('sealed')
  sealed,
  @JsonValue('open')
  open,
  @JsonValue('expired')
  expired,
}

/// Expiry status based on remaining shelf life
enum ExpiryStatus {
  good, // > 3 months
  warning, // 1-3 months
  critical, // < 1 month
  expired,
}

/// Oil category
enum OilCategory {
  @JsonValue('citrus')
  citrus,
  @JsonValue('floral')
  floral,
  @JsonValue('woody')
  woody,
  @JsonValue('herbal')
  herbal,
  @JsonValue('spicy')
  spicy,
  @JsonValue('earthy')
  earthy,
  @JsonValue('resinous')
  resinous,
  @JsonValue('minty')
  minty,
}

/// Essential Oil model representing user's oil collection
@freezed
class EssentialOil with _$EssentialOil {
  const EssentialOil._();

  const factory EssentialOil({
    required String id,
    required String userId,
    required String name,
    required String brand,
    required OilCategory category,
    required DateTime purchaseDate,
    DateTime? openDate,
    required OilStatus status,
    double? sizeMl,
    double? price,
    String? purchaseLocation,
    String? batchNumber,
    String? photoUrl,
    @Default([]) List<String> tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _EssentialOil;

  factory EssentialOil.fromJson(Map<String, dynamic> json) =>
      _$EssentialOilFromJson(json);

  /// Calculate expiry date based on oil type and status
  DateTime? get expiryDate {
    if (status == OilStatus.sealed) {
      // Sealed oils: 2-3 years (use 2.5 years average)
      return purchaseDate.add(const Duration(days: 912)); // ~2.5 years
    } else if (status == OilStatus.open && openDate != null) {
      // Open oils depend on category
      if (category == OilCategory.citrus) {
        // Citrus oils: 6 months
        return openDate!.add(const Duration(days: 180));
      } else {
        // Other oils: 12 months
        return openDate!.add(const Duration(days: 365));
      }
    }
    return null;
  }

  /// Get expiry status based on remaining time
  ExpiryStatus get expiryStatus {
    final expiry = expiryDate;
    if (expiry == null) {
      return ExpiryStatus.good;
    }

    final now = DateTime.now();
    if (now.isAfter(expiry)) {
      return ExpiryStatus.expired;
    }

    final daysRemaining = expiry.difference(now).inDays;
    if (daysRemaining < 30) {
      return ExpiryStatus.critical; // < 1 month
    } else if (daysRemaining < 90) {
      return ExpiryStatus.warning; // 1-3 months
    } else {
      return ExpiryStatus.good; // > 3 months
    }
  }

  /// Days until expiry
  int? get daysUntilExpiry {
    final expiry = expiryDate;
    if (expiry == null) return null;
    return expiry.difference(DateTime.now()).inDays;
  }

  /// Check if oil is expired
  bool get isExpired => expiryStatus == ExpiryStatus.expired;

  /// Check if oil needs attention (warning or critical)
  bool get needsAttention =>
      expiryStatus == ExpiryStatus.warning ||
      expiryStatus == ExpiryStatus.critical;
}
