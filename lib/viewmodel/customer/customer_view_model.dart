import 'package:flutter/foundation.dart';
import '../../model/customer/customer_models.dart';
import '../../Repository/customer/customer_repository.dart';

/// ViewModel for managing customer state and profile.
class CustomerViewModel extends ChangeNotifier {
  final CustomerRepository? repository;

  CustomerProfile? _profile;
  bool _isLoading = false;

  CustomerViewModel({this.repository});

  CustomerProfile? get profile => _profile;
  bool get isLoading => _isLoading;

  Future<void> fetchProfile() async {
    if (repository == null) return;
    _isLoading = true;
    notifyListeners();
    _profile = await repository!.getCustomerProfile();
    _isLoading = false;
    notifyListeners();
  }
}
