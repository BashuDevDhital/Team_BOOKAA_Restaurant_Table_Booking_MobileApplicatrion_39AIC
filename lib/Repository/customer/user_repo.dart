import 'package:boo_kaa/model/customer/user_model.dart';

abstract class UserRepo {
  Future<String> login(String email, String password);
  Future<void> deleteUser(String id);
  Future<void> updateUser(String id, UserModel model);
  Future<List<UserModel>> getAllUser();
  Future<UserModel> getUserById(String id);
  Future<void> forgetPassword(String email);
  Future<void> signOut();
  Future<String> register(String email, String password);
  Future<void> addUser(String id, UserModel model);
}
