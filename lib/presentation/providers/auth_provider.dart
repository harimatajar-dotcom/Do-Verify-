import 'package:flutter/foundation.dart';
import '../../core/network/api_exceptions.dart';
import '../../data/repositories/auth_repository.dart';
import '../../domain/entities/user_entity.dart';

// ANSI color codes for console
const String _red = '\x1B[31m';
const String _reset = '\x1B[0m';

/// Authentication state
enum AuthState { initial, loading, authenticated, unauthenticated, error }

/// Provider for authentication state management
class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;

  AuthState _state = AuthState.initial;
  UserEntity? _user;
  String? _error;
  String? _userRole;
  Map<String, dynamic>? _membership;
  List<Map<String, dynamic>> _allMemberships = [];
  bool _membershipChecked = false;

  AuthProvider({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository();

  AuthState get state => _state;
  UserEntity? get user => _user;
  String? get error => _error;
  String? get userRole => _userRole;
  Map<String, dynamic>? get membership => _membership;
  List<Map<String, dynamic>> get allMemberships => _allMemberships;
  bool get isOwner => _membership?['isOwner'] == true;
  bool get isMembershipActive => _membership?['status'] == 'active';
  bool get isAuthenticated => _state == AuthState.authenticated;
  bool get isLoading => _state == AuthState.loading;
  bool get membershipChecked => _membershipChecked;

  // Permission helpers
  bool get hasFullAccess => _hasFullAccessRole(_userRole);
  bool get isViewerRole => _userRole?.toLowerCase() == 'viewer';
  bool get isMemberRole => _userRole?.toLowerCase() == 'member';
  // No membership = no membership data at all from API (not just empty role)
  bool get hasNoMembership => _membership == null;
  bool get canCreateChecklist => !hasNoMembership && !isViewerRole;
  bool get canUseTemplates => !hasNoMembership && !isViewerRole;

  bool _hasFullAccessRole(String? role) {
    if (role == null || role.isEmpty) return false;
    final r = role.toLowerCase();
    return r == 'super_admin' || r == 'org_admin' || r == 'manager';
  }

  /// Initialize - check if user is already logged in
  Future<void> init() async {
    _state = AuthState.loading;
    notifyListeners();

    try {
      final isLoggedIn = await _authRepository.isLoggedIn();
      if (isLoggedIn) {
        _user = await _authRepository.getCurrentUser();
        _state = _user != null ? AuthState.authenticated : AuthState.unauthenticated;

        // Fetch membership data on app start
        if (_state == AuthState.authenticated) {
          final result = await _authRepository.fetchAndSaveMembership();
          _membership = result;
          _userRole = _membership?['role']?.toString();
          _membershipChecked = true;
          // Extract all memberships
          final all = result?['_allMemberships'];
          if (all is List) {
            _allMemberships = all.map((m) => m as Map<String, dynamic>).toList();
          }
        }
      } else {
        _state = AuthState.unauthenticated;
        _membershipChecked = true;
      }
    } catch (e) {
      _state = AuthState.unauthenticated;
      _membershipChecked = true;
      _error = e.toString();
    }
    notifyListeners();
  }

  /// Login
  /// Note: Does NOT set state to loading to avoid rebuilding LoginScreen
  /// LoginScreen handles its own loading state for the button spinner
  Future<bool> login(String email, String password) async {
    _error = null;
    _membershipChecked = false;

    try {
      _user = await _authRepository.login(email, password);
      _state = AuthState.authenticated;
      notifyListeners();

      // Fetch memberships and save all membership info after login
      final result = await _authRepository.fetchAndSaveMembership();
      _membership = result;
      _userRole = _membership?['role']?.toString();
      _membershipChecked = true;
      // Extract all memberships
      final all = result?['_allMemberships'];
      if (all is List) {
        _allMemberships = all.map((m) => m as Map<String, dynamic>).toList();
      }
      notifyListeners();

      return true;
    } catch (e) {
      // Log error in red
      print('$_red========== LOGIN FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red===================================$_reset');

      // Don't change state - keep as unauthenticated to avoid page rebuild
      // Show friendly error messages based on error type
      if (e is UnauthorizedException || (e is ApiException && e.statusCode == 401)) {
        _error = 'Invalid email or password. Please try again.';
      } else if (e is BadRequestException || (e is ApiException && e.statusCode == 400)) {
        _error = 'Invalid request. Please check your details.';
      } else if (e is TimeoutException) {
        _error = 'Taking too long. Please check your internet connection.';
      } else if (e is NetworkException) {
        _error = 'No internet connection. Please check your network.';
      } else if (e is ServerException || (e is ApiException && (e.statusCode ?? 0) >= 500)) {
        _error = 'Server is busy. Please try again later.';
      } else if (e is ApiException) {
        _error = e.message;
      } else if (e.toString().contains('SocketException') || e.toString().contains('Connection')) {
        _error = 'Connection failed. Please check your internet.';
      } else {
        _error = 'Something went wrong. Please try again.';
      }
      // Don't call notifyListeners() on failure - let LoginScreen handle error display
      return false;
    }
  }

  /// Register
  /// Note: Does NOT set state to loading to avoid rebuilding RegisterScreen
  /// RegisterScreen handles its own loading state for the button spinner
  Future<bool> register(String name, String email, String password) async {
    _error = null;

    try {
      _user = await _authRepository.register(
        name: name,
        email: email,
        password: password,
      );
      _state = AuthState.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      // Log error in red
      print('$_red========== REGISTER FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red=====================================$_reset');

      // Don't change state - keep as unauthenticated to avoid page rebuild
      // Extract clean error message
      if (e is ApiException) {
        _error = e.message;
      } else {
        _error = e.toString().replaceAll('Exception: ', '').replaceAll('ApiException: ', '');
      }
      // Don't call notifyListeners() on failure - let RegisterScreen handle error display
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    _state = AuthState.loading;
    notifyListeners();

    await _authRepository.logout();
    _user = null;
    _userRole = null;
    _membership = null;
    _allMemberships = [];
    _membershipChecked = false;
    _state = AuthState.unauthenticated;
    notifyListeners();
  }

  // User stats from API
  Map<String, dynamic>? _userStats;
  bool _statsLoading = false;

  Map<String, dynamic>? get userStats => _userStats;
  bool get statsLoading => _statsLoading;

  /// Fetch user stats from GET /users/stats
  Future<void> fetchUserStats() async {
    if (_statsLoading) return;
    _statsLoading = true;
    notifyListeners();

    try {
      _userStats = await _authRepository.getUserStats();
    } catch (e) {
      print('$_red Failed to fetch user stats: $e $_reset');
    }
    _statsLoading = false;
    notifyListeners();
  }

  /// Update user profile via PUT /users/profile
  Future<bool> updateProfile({required String name, String? email}) async {
    _error = null;

    try {
      _user = await _authRepository.updateProfile(name: name, email: email);
      notifyListeners();
      return true;
    } catch (e) {
      print('$_red========== PROFILE UPDATE FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red==============================================$_reset');

      if (e is ApiException) {
        _error = e.message;
      } else {
        _error = 'Failed to update profile. Please try again.';
      }
      return false;
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Switch organization
  Future<bool> switchOrganization(String organizationId) async {
    _error = null;

    try {
      final response = await _authRepository.switchOrganization(organizationId);

      // Update local state with new role
      _userRole = response['role']?.toString();

      // Update membership with current organization info
      final currentOrg = response['currentOrganization'] as Map<String, dynamic>?;
      if (currentOrg != null) {
        _membership = {
          'organization': currentOrg,
          'role': _userRole,
          'isCurrent': true,
          'status': 'active',
        };

        // Update allMemberships to reflect the new current organization
        _allMemberships = _allMemberships.map((m) {
          final orgId = m['organization']?['_id']?.toString();
          return {
            ...m,
            'isCurrent': orgId == organizationId,
          };
        }).toList();
      }

      notifyListeners();
      return true;
    } catch (e) {
      print('$_red========== ORGANIZATION SWITCH FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red=================================================$_reset');

      if (e is ApiException) {
        _error = e.message;
      } else {
        _error = 'Failed to switch organization. Please try again.';
      }
      return false;
    }
  }

  /// Get current organization info
  Map<String, dynamic>? get currentOrganization => _membership?['organization'];
  String? get currentOrganizationName => currentOrganization?['name'];
  String? get currentOrganizationId => currentOrganization?['_id'];

  /// Create a new organization
  Future<Map<String, dynamic>?> createOrganization({
    required String name,
    String? description,
  }) async {
    _error = null;

    try {
      final response = await _authRepository.createOrganization(
        name: name,
        description: description,
      );

      print('\x1B[32m========== ORGANIZATION CREATED ==========$_reset');
      print('\x1B[32m Response: $response $_reset');

      // Get the new organization from response
      final newOrg = response['organization'] as Map<String, dynamic>?;
      if (newOrg != null) {
        // Add new membership to list (user is owner of new org)
        final newMembership = {
          'organization': newOrg,
          'role': 'owner',
          'isOwner': true,
          'isCurrent': false,
          'status': 'active',
        };
        _allMemberships = [..._allMemberships, newMembership];
        notifyListeners();
      }

      return response;
    } catch (e) {
      print('$_red========== CREATE ORGANIZATION FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red==================================================$_reset');

      if (e is ApiException) {
        _error = e.message;
      } else {
        _error = 'Failed to create organization. Please try again.';
      }
      return null;
    }
  }
}
