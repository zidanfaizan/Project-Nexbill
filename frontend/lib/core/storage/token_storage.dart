import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  static const _tokenKey = 'nexbill_auth_token';
  static const _userKey = 'nexbill_user_data';

  /// Menyimpan token autentikasi Sanctum
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  /// Mengambil token aktif
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  /// Menghapus token saat logout
  static Future<void> clearToken() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
  }

  /// Memeriksa apakah token ada
  static Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
