import 'package:hive/hive.dart';
import '../models/user_model.dart';

class AuthService {
  final Box _box = Hive.box('users');

  Future<void> register(User user) async {
    await _box.put(user.username, user);
  }

  User? getUser(String username) {
    final dynamic data = _box.get(username);
    return data is User ? data : null;
  }
}
