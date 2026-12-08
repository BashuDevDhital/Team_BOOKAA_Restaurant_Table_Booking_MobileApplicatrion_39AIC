/// Abstract repository for Partner profile photo and Restaurant logo persistence.
abstract class PartnerProfileRepository {
  /// Stream of partner photo file path changes.
  Stream<String?> watchPartnerPhotoPath();

  /// Stream of restaurant logo file path changes.
  Stream<String?> watchRestaurantLogoPath();

  /// Current partner profile photo file path.
  String? get partnerPhotoPath;

  /// Current restaurant logo file path.
  String? get restaurantLogoPath;

  /// Update partner photo path.
  Future<void> setPartnerPhotoPath(String? path);

  /// Update restaurant logo path.
  Future<void> setRestaurantLogoPath(String? path);
}
