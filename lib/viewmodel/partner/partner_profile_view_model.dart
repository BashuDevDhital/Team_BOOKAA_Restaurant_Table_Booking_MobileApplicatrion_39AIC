import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../../Repository/partner/partner_profile_repository.dart';
import 'orders_view_model.dart';

/// ViewModel managing partner profile photo and restaurant logo uploading/picking with image_picker.
class PartnerProfileViewModel extends ChangeNotifier {
  final PartnerProfileRepository repository;
  final ImagePicker _picker = ImagePicker();

  StreamSubscription<String?>? _partnerPhotoSub;
  StreamSubscription<String?>? _restaurantLogoSub;

  ViewState _state = ViewState.idle;
  ViewState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _partnerPhotoPath;
  String? get partnerPhotoPath => _partnerPhotoPath;

  String? _restaurantLogoPath;
  String? get restaurantLogoPath => _restaurantLogoPath;

  PartnerProfileViewModel({required this.repository}) {
    _initSubscriptions();
  }

  void _initSubscriptions() {
    _partnerPhotoPath = repository.partnerPhotoPath;
    _restaurantLogoPath = repository.restaurantLogoPath;

    _partnerPhotoSub = repository.watchPartnerPhotoPath().listen((path) {
      _partnerPhotoPath = path;
      notifyListeners();
    });

    _restaurantLogoSub = repository.watchRestaurantLogoPath().listen((path) {
      _restaurantLogoPath = path;
      notifyListeners();
    });
  }

  Future<bool> pickPartnerPhoto(ImageSource source) async {
    return _pickAndSaveImage(source, (path) => repository.setPartnerPhotoPath(path));
  }

  Future<bool> removePartnerPhoto() async {
    try {
      _state = ViewState.loading;
      notifyListeners();
      await repository.setPartnerPhotoPath(null);
      _state = ViewState.success;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> pickRestaurantLogo(ImageSource source) async {
    return _pickAndSaveImage(source, (path) => repository.setRestaurantLogoPath(path));
  }

  Future<bool> removeRestaurantLogo() async {
    try {
      _state = ViewState.loading;
      notifyListeners();
      await repository.setRestaurantLogoPath(null);
      _state = ViewState.success;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> _pickAndSaveImage(
      ImageSource source, Future<void> Function(String path) saveAction) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (file == null) return false;

      // Validation 1: Size (Max 5 MB)
      final length = await file.length();
      if (length > 5 * 1024 * 1024) {
        _state = ViewState.error;
        _errorMessage = 'Image file size exceeds the 5 MB limit.';
        notifyListeners();
        return false;
      }

      // Validation 2: Extension (jpg, jpeg, png, webp)
      final ext = file.path.split('.').last.toLowerCase();
      if (ext != 'jpg' && ext != 'jpeg' && ext != 'png' && ext != 'webp') {
        _state = ViewState.error;
        _errorMessage = 'Only JPG, PNG, and WEBP image formats are supported.';
        notifyListeners();
        return false;
      }

      _state = ViewState.loading;
      notifyListeners();

      await saveAction(file.path);

      _state = ViewState.success;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = 'Failed to select image: $e';
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _partnerPhotoSub?.cancel();
    _restaurantLogoSub?.cancel();
    super.dispose();
  }
}
