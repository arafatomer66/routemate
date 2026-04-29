import 'package:get_storage/get_storage.dart';

class AuthStorage {
  static const _kToken = 'auth_token';
  static const _kUserId = 'user_id';
  static const _kPhone = 'phone';

  static final _box = GetStorage();

  static Future<void> init() => GetStorage.init();

  static String? get token => _box.read<String>(_kToken);
  static String? get userId => _box.read<String>(_kUserId);
  static String? get phone => _box.read<String>(_kPhone);

  static Future<void> save({
    required String token,
    required String userId,
    required String phone,
  }) async {
    await _box.write(_kToken, token);
    await _box.write(_kUserId, userId);
    await _box.write(_kPhone, phone);
  }

  static Future<void> clear() => _box.erase();
  static bool get isLoggedIn => token != null;
}
