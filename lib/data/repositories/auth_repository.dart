import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/api_exceptions.dart';
import '../../domain/entities/user_entity.dart';
import '../services/auth_service.dart';

// ANSI color codes for console
const String _yellow = '\x1B[33m';
const String _green = '\x1B[32m';
const String _red = '\x1B[31m';
const String _reset = '\x1B[0m';

/// Repository for authentication operations
class AuthRepository {
  final ApiClient _apiClient;
  final AuthService _authService;

  AuthRepository({
    ApiClient? apiClient,
    AuthService? authService,
  })  : _apiClient = apiClient ?? ApiClient(),
        _authService = authService ?? AuthService();

  /// Login with email and password
  Future<UserEntity> login(String email, String password) async {
    final response = await _apiClient.post(
      ApiEndpoints.login,
      body: {
        'email': email,
        'password': password,
      },
    );

    // Log successful response in yellow
    print('$_yellow========== LOGIN SUCCESS ==========$_reset');
    print('$_green Response: $response $_reset');
    print('$_yellow===================================$_reset');

    // Save tokens
    if (response['token'] != null) {
      await _authService.saveToken(response['token']);
    }
    if (response['refreshToken'] != null) {
      await _authService.saveRefreshToken(response['refreshToken']);
    }
    if (response['user']?['_id'] != null) {
      await _authService.saveUserId(response['user']['_id']);
    }

    final user = UserEntity.fromJson(response['user']);
    // Save user data locally for persistent login
    await _authService.saveUserData(response['user']);
    return user;
  }

  /// Register new user
  Future<UserEntity> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.register,
      body: {
        'name': name,
        'email': email,
        'password': password,
      },
    );

    // Save tokens
    if (response['token'] != null) {
      await _authService.saveToken(response['token']);
    }
    if (response['refreshToken'] != null) {
      await _authService.saveRefreshToken(response['refreshToken']);
    }
    if (response['user']?['_id'] != null) {
      await _authService.saveUserId(response['user']['_id']);
    }

    final user = UserEntity.fromJson(response['user']);
    // Save user data locally for persistent login
    await _authService.saveUserData(response['user']);
    return user;
  }

  /// Logout
  Future<void> logout() async {
    try {
      final token = await _authService.getToken();
      if (token != null) {
        await _apiClient.post(
          ApiEndpoints.logout,
          headers: {'Authorization': 'Bearer $token'},
        );
      }
    } catch (_) {
      // Ignore errors, clear local data anyway
    }
    await _authService.clearAll();
  }

  /// Get current user
  Future<UserEntity?> getCurrentUser() async {
    final token = await _authService.getToken();
    if (token == null) return null;

    try {
      final response = await _apiClient.get(
        ApiEndpoints.userMe,
        headers: {'Authorization': 'Bearer $token'},
      );
      // Update saved user data with fresh data
      await _authService.saveUserData(response);
      return UserEntity.fromJson(response);
    } catch (_) {
      // Fall back to locally saved user data
      final savedData = await _authService.getUserData();
      if (savedData != null) {
        return UserEntity.fromJson(savedData);
      }
      return null;
    }
  }

  /// Update user profile via PUT /users/profile
  Future<UserEntity> updateProfile({
    required String name,
    String? email,
  }) async {
    final token = await _authService.getToken();
    if (token == null) throw Exception('Not authenticated');

    final body = <String, dynamic>{'name': name};
    if (email != null) body['email'] = email;

    final response = await _apiClient.put(
      ApiEndpoints.userProfile,
      headers: {'Authorization': 'Bearer $token'},
      body: body,
    );

    print('$_green========== PROFILE UPDATED ==========$_reset');
    print('$_green Response: $response $_reset');
    print('$_green=====================================$_reset');

    // Response may contain user data directly or nested under 'user'
    final userData = response is Map<String, dynamic>
        ? (response['user'] as Map<String, dynamic>? ?? response)
        : response as Map<String, dynamic>;

    final user = UserEntity.fromJson(userData);
    // Update locally saved user data
    await _authService.saveUserData(userData);
    return user;
  }

  /// Get user stats from API
  Future<Map<String, dynamic>> getUserStats() async {
    final token = await _authService.getToken();
    if (token == null) throw Exception('Not authenticated');

    final response = await _apiClient.get(
      ApiEndpoints.userStats,
      headers: {'Authorization': 'Bearer $token'},
    );

    print('$_green========== USER STATS ==========$_reset');
    print('$_green Response: $response $_reset');
    print('$_green=================================$_reset');

    return response as Map<String, dynamic>;
  }

  /// Check if logged in
  Future<bool> isLoggedIn() async {
    return await _authService.isLoggedIn();
  }

  /// Get auth token for API calls
  Future<String?> getToken() async {
    return await _authService.getToken();
  }

  /// Fetch organization memberships and save all membership info
  /// Returns a map with 'current' (current membership) and 'all' (list of all memberships)
  Future<Map<String, dynamic>?> fetchAndSaveMembership() async {
    final token = await _authService.getToken();
    if (token == null) return null;

    try {
      final response = await _apiClient.get(
        ApiEndpoints.organizationMemberships,
        headers: {'Authorization': 'Bearer $token'},
      );

      print('$_green========== MEMBERSHIPS RESPONSE ==========$_reset');
      print('$_green Response: $response $_reset');
      print('$_green===========================================$_reset');

      // Extract all memberships from response
      List<Map<String, dynamic>> allMemberships = [];
      Map<String, dynamic>? currentMembership;

      if (response is Map) {
        final memberships = response['memberships'] ?? response['data'];
        if (memberships is List && memberships.isNotEmpty) {
          allMemberships = memberships.map((m) => m as Map<String, dynamic>).toList();
          // Get the current/active membership
          currentMembership = allMemberships.firstWhere(
            (m) => m['isCurrent'] == true || m['status'] == 'active',
            orElse: () => allMemberships[0],
          );
        }
      } else if (response is List && response.isNotEmpty) {
        allMemberships = response.map((m) => m as Map<String, dynamic>).toList();
        currentMembership = allMemberships[0];
      }

      // Save all memberships
      if (allMemberships.isNotEmpty) {
        await _authService.saveAllMemberships(allMemberships);
        print('$_green========== ALL MEMBERSHIPS SAVED ==========$_reset');
        print('$_green Total: ${allMemberships.length} organizations $_reset');
        for (var m in allMemberships) {
          print('$_green - ${m['organization']?['name'] ?? 'Unknown'} (${m['role']}) $_reset');
        }
        print('$_green=============================================$_reset');
      }

      if (currentMembership != null) {
        // Save current membership data
        await _authService.saveMembershipData(currentMembership);

        // Also save role separately for easy access
        final role = currentMembership['role']?.toString();
        if (role != null) {
          await _authService.saveUserRole(role);
        }

        print('$_green========== CURRENT MEMBERSHIP ==========$_reset');
        print('$_green Role: ${currentMembership['role']} $_reset');
        print('$_green isOwner: ${currentMembership['isOwner']} $_reset');
        print('$_green status: ${currentMembership['status']} $_reset');
        print('$_green isCurrent: ${currentMembership['isCurrent']} $_reset');
        print('$_green Organization: ${currentMembership['organization']} $_reset');
        print('$_green=========================================$_reset');
      }

      // Return both current and all memberships
      return {
        ...?currentMembership,
        '_allMemberships': allMemberships,
      };
    } catch (e) {
      print('$_red========== MEMBERSHIPS FETCH FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red================================================$_reset');
      return null;
    }
  }

  /// Get saved user role
  Future<String?> getUserRole() async {
    return await _authService.getUserRole();
  }

  /// Get saved membership data
  Future<Map<String, dynamic>?> getMembershipData() async {
    return await _authService.getMembershipData();
  }

  /// Switch organization
  Future<Map<String, dynamic>> switchOrganization(String organizationId) async {
    final token = await _authService.getToken();
    if (token == null) throw Exception('Not authenticated');

    final response = await _apiClient.post(
      ApiEndpoints.organizationSwitch(organizationId),
      headers: {'Authorization': 'Bearer $token'},
    );

    print('$_green========== ORGANIZATION SWITCHED ==========$_reset');
    print('$_green Response: $response $_reset');
    print('$_green============================================$_reset');

    // Save the new role
    final role = response['role']?.toString();
    if (role != null) {
      await _authService.saveUserRole(role);
    }

    // Save current organization info as membership data
    final currentOrg = response['currentOrganization'] as Map<String, dynamic>?;
    if (currentOrg != null) {
      final membershipData = {
        'organization': currentOrg,
        'role': role,
        'isCurrent': true,
        'status': 'active',
      };
      await _authService.saveMembershipData(membershipData);
    }

    return response as Map<String, dynamic>;
  }

  /// Create a new organization
  Future<Map<String, dynamic>> createOrganization({
    required String name,
    String? description,
  }) async {
    final token = await _authService.getToken();
    if (token == null) throw Exception('Not authenticated');

    // Generate slug from name: lowercase, replace spaces with hyphens, remove special chars
    final slug = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s-]'), '')
        .replaceAll(RegExp(r'\s+'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');

    final body = <String, dynamic>{
      'name': name,
      'slug': slug,
    };
    if (description != null && description.isNotEmpty) {
      body['description'] = description;
    }

    print('$_yellow========== CREATE ORG REQUEST ==========$_reset');
    print('$_yellow Endpoint: ${ApiEndpoints.organizations} $_reset');
    print('$_yellow Body: $body $_reset');
    print('$_yellow=========================================$_reset');

    try {
      final response = await _apiClient.post(
        ApiEndpoints.organizations,
        headers: {'Authorization': 'Bearer $token'},
        body: body,
      );

      print('$_green========== ORGANIZATION CREATED ==========$_reset');
      print('$_green Response: $response $_reset');
      print('$_green===========================================$_reset');

      return response as Map<String, dynamic>;
    } catch (e) {
      print('$_red========== CREATE ORG FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      if (e is ApiException) {
        print('$_red Message: ${e.message} $_reset');
        print('$_red Status: ${e.statusCode} $_reset');
        print('$_red Data: ${e.data} $_reset');
      }
      print('$_red========================================$_reset');
      rethrow;
    }
  }

  /// Get Remember Me preference
  Future<bool> getRememberMe() async {
    return await _authService.getRememberMe();
  }
}
