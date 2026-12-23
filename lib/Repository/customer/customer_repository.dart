import 'dart:async';
import '../../model/customer/customer_models.dart';

/// Abstract interface for Customer Repository.
abstract class CustomerRepository {
  Future<CustomerProfile?> getCustomerProfile();
  Future<void> updateCustomerProfile(CustomerProfile profile);
}
