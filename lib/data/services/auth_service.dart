import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service for managing authentication tokens securely
class AuthService {
  static const _tokenKey = 'jwt_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userIdKey = 'user_id';
  static const _userDataKey = 'user_data';
  static const _userRoleKey = 'user_role';
  static const _membershipDataKey = 'membership_data';
  static const _allMembershipsKey = 'all_memberships';
  static const _rememberMeKey = 'remember_me';
  static const _savedEmailKey = 'saved_email';
  static const _savedPasswordKey = 'saved_password';

  final FlutterSecureStorage _storage;

  // Android options for secure storage - required for release builds
  static const _androidOptions = AndroidOptions(
    encryptedSharedPreferences: true,
  );

  // iOS options for secure storage
  static const _iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock,
  );

  AuthService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage(
          aOptions: _androidOptions,
          iOptions: _iosOptions,
        );

  /// Save JWT token
  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  /// Get JWT token
  Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  /// Save refresh token
  Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: _refreshTokenKey, value: token);
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }

  /// Save user ID
  Future<void> saveUserId(String userId) async {
    await _storage.write(key: _userIdKey, value: userId);
  }

  /// Get user ID
  Future<String?> getUserId() async {
    return await _storage.read(key: _userIdKey);
  }

  /// Save user data as JSON
  Future<void> saveUserData(Map<String, dynamic> userData) async {
    await _storage.write(key: _userDataKey, value: jsonEncode(userData));
  }

  /// Get saved user data
  Future<Map<String, dynamic>?> getUserData() async {
    final data = await _storage.read(key: _userDataKey);
    if (data == null) return null;
    return jsonDecode(data) as Map<String, dynamic>;
  }

  /// Save user role
  Future<void> saveUserRole(String role) async {
    await _storage.write(key: _userRoleKey, value: role);
  }

  /// Get user role
  Future<String?> getUserRole() async {
    return await _storage.read(key: _userRoleKey);
  }

  /// Save membership data as JSON
  Future<void> saveMembershipData(Map<String, dynamic> membershipData) async {
    await _storage.write(key: _membershipDataKey, value: jsonEncode(membershipData));
  }

  /// Get saved membership data
  Future<Map<String, dynamic>?> getMembershipData() async {
    final data = await _storage.read(key: _membershipDataKey);
    if (data == null) return null;
    return jsonDecode(data) as Map<String, dynamic>;
  }

  /// Save all memberships as JSON list
  Future<void> saveAllMemberships(List<Map<String, dynamic>> memberships) async {
    await _storage.write(key: _allMembershipsKey, value: jsonEncode(memberships));
  }

  /// Get all saved memberships
  Future<List<Map<String, dynamic>>?> getAllMemberships() async {
    final data = await _storage.read(key: _allMembershipsKey);
    if (data == null) return null;
    final list = jsonDecode(data) as List;
    return list.map((e) => e as Map<String, dynamic>).toList();
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Save Remember Me preference, email and password
  Future<void> saveRememberMe(bool remember, String? email, String? password) async {
    await _storage.write(key: _rememberMeKey, value: remember.toString());
    if (remember && email != null && email.isNotEmpty) {
      await _storage.write(key: _savedEmailKey, value: email);
      if (password != null && password.isNotEmpty) {
        await _storage.write(key: _savedPasswordKey, value: password);
      }
      print('💾 Remember Me saved: true, Credentials saved');
    } else {
      await _storage.delete(key: _savedEmailKey);
      await _storage.delete(key: _savedPasswordKey);
      print('💾 Remember Me saved: $remember, Credentials cleared');
    }
  }

  /// Get Remember Me preference
  Future<bool> getRememberMe() async {
    final value = await _storage.read(key: _rememberMeKey);
    final result = value == 'true';
    print('📖 Remember Me read: $result');
    return result;
  }

  /// Get saved email for Remember Me
  Future<String?> getSavedEmail() async {
    final rememberMe = await getRememberMe();
    if (!rememberMe) return null;
    return await _storage.read(key: _savedEmailKey);
  }

  /// Get saved password for Remember Me
  Future<String?> getSavedPassword() async {
    final rememberMe = await getRememberMe();
    if (!rememberMe) return null;
    return await _storage.read(key: _savedPasswordKey);
  }

  /// Clear Remember Me data
  Future<void> clearRememberMe() async {
    await _storage.delete(key: _rememberMeKey);
    await _storage.delete(key: _savedEmailKey);
    await _storage.delete(key: _savedPasswordKey);
  }

  /// Clear all auth data (logout)
  /// Note: Remember Me data is NOT cleared on logout
  Future<void> clearAll() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _userDataKey);
    await _storage.delete(key: _userRoleKey);
    await _storage.delete(key: _membershipDataKey);
    await _storage.delete(key: _allMembershipsKey);
  }
}
