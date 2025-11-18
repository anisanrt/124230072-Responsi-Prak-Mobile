import 'package:hive/hive.dart';
import 'package:responsi_prak_mobile/models/user_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const String _userBoxName = 'users';

  Future<Box<User>> openUserBox() async {
    return await Hive.openBox<User>(_userBoxName);
  }

  Future<void> registerUser(
    String username,
    String password,
    String email,
  ) async {
    final userBox = await openUserBox();

    final newUser = User(username: username, email: email, password: password);

    await userBox.put(username, newUser);
  }

  Future<User?> authenticateUser(String username, String password) async {
    final userBox = await openUserBox();
    final User? user = userBox.get(username);

    if (user != null && user.password == password) {
      return user;
    }
    return null;
  }
}
