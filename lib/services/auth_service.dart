import 'package:hive/hive.dart';
import '../models/user_model.dart';

class AuthService {
  final Box _box = Hive.box('users');

  Future<void> register(User user) async {
    // store by username
    await _box.put(user.username, user.toJson());
  }

  User? getUser(String username) {
    final data = _box.get(username);
    if (data == null) return null;
    return User.fromJson(Map<String, dynamic>.from(data));
  }
}
