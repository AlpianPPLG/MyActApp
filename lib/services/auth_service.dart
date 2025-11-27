import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/api_config.dart';
import '../constants/app_constants.dart';
import '../models/user_model.dart';
import 'api_client.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Register
  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    String? fullName,
  }) async {
    final response = await _apiClient.post(
      ApiConfig.register,
      data: {
        'username': username,
        'email': email,
        'password': password,
        'full_name': fullName,
      },
    );

    if (response.data['success'] == true) {
      return response.data;
    } else {
      throw response.data['message'] ?? 'Registration failed';
    }
  }

  // Login
  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    final response = await _apiClient.post(
      ApiConfig.login,
      data: {
        'identifier': identifier,
        'password': password,
      },
    );

    if (response.data['success'] == true) {
      final token = response.data['data']['token'] as String;
      final user = UserModel.fromJson(response.data['data']['user']);

      // Save to secure storage
      await _storage.write(key: AppConstants.keyToken, value: token);
      await _storage.write(key: AppConstants.keyUserId, value: user.id.toString());
      await _storage.write(key: AppConstants.keyUsername, value: user.username);
      await _storage.write(key: AppConstants.keyEmail, value: user.email);

      return response.data;
    } else {
      throw response.data['message'] ?? 'Login failed';
    }
  }

  // Get Profile
  Future<UserModel> getProfile() async {
    final response = await _apiClient.get(ApiConfig.profile);

    if (response.data['success'] == true) {
      return UserModel.fromJson(response.data['data']);
    } else {
      throw response.data['message'] ?? 'Failed to get profile';
    }
  }

  // Update Profile
  Future<void> updateProfile({
    String? fullName,
    String? email,
    String? password,
  }) async {
    final data = <String, dynamic>{};
    if (fullName != null) data['full_name'] = fullName;
    if (email != null) data['email'] = email;
    if (password != null) data['password'] = password;

    final response = await _apiClient.put(
      ApiConfig.updateProfile,
      data: data,
    );

    if (response.data['success'] != true) {
      throw response.data['message'] ?? 'Failed to update profile';
    }
  }

  // Delete Account
  Future<void> deleteAccount() async {
    final response = await _apiClient.delete(ApiConfig.deleteAccount);

    if (response.data['success'] == true) {
      await logout();
    } else {
      throw response.data['message'] ?? 'Failed to delete account';
    }
  }

  // Logout
  Future<void> logout() async {
    await _storage.deleteAll();
  }

  // Check if logged in
  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: AppConstants.keyToken);
    return token != null;
  }

  // Get stored token
  Future<String?> getToken() async {
    return await _storage.read(key: AppConstants.keyToken);
  }
}
