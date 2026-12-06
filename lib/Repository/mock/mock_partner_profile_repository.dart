import 'dart:async';
import '../partner_profile_repository.dart';

/// Mock implementation of PartnerProfileRepository holding profile photo and logo paths in memory.
class MockPartnerProfileRepository implements PartnerProfileRepository {
  String? _partnerPhotoPath;
  String? _restaurantLogoPath;

  final StreamController<String?> _partnerPhotoController =
      StreamController<String?>.broadcast();
  final StreamController<String?> _restaurantLogoController =
      StreamController<String?>.broadcast();

  @override
  String? get partnerPhotoPath => _partnerPhotoPath;

  @override
  String? get restaurantLogoPath => _restaurantLogoPath;

  @override
  Stream<String?> watchPartnerPhotoPath() {
    Future.microtask(() => _partnerPhotoController.add(_partnerPhotoPath));
    return _partnerPhotoController.stream;
  }

  @override
  Stream<String?> watchRestaurantLogoPath() {
    Future.microtask(() => _restaurantLogoController.add(_restaurantLogoPath));
    return _restaurantLogoController.stream;
  }

  @override
  Future<void> setPartnerPhotoPath(String? path) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _partnerPhotoPath = path;
    if (!_partnerPhotoController.isClosed) {
      _partnerPhotoController.add(_partnerPhotoPath);
    }
  }

  @override
  Future<void> setRestaurantLogoPath(String? path) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _restaurantLogoPath = path;
    if (!_restaurantLogoController.isClosed) {
      _restaurantLogoController.add(_restaurantLogoPath);
    }
  }

  // TODO: Replace in-memory mock repository implementation with ApiPartnerProfileRepository for Flask REST API.
}
