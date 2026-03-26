import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../services/auth_service.dart';

/// Team model
class Team {
  final String id;
  final String name;
  final String? description;
  final String color;

  const Team({
    required this.id,
    required this.name,
    this.description,
    this.color = '#3B82F6',
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      color: json['color'] ?? '#3B82F6',
    );
  }
}

/// Repository for team operations
class TeamRepository {
  final ApiClient _apiClient;
  final AuthService _authService;

  TeamRepository({
    ApiClient? apiClient,
    AuthService? authService,
  })  : _apiClient = apiClient ?? ApiClient(),
        _authService = authService ?? AuthService();

  /// Get auth headers
  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await _authService.getToken();
    return {
      'Authorization': 'Bearer $token',
    };
  }

  /// Get all teams
  Future<List<Team>> getTeams() async {
    final headers = await _getAuthHeaders();

    try {
      final response = await _apiClient.get(
        ApiEndpoints.teams,
        headers: headers,
      );

      final List<dynamic> data = response['teams'] ?? response['data'] ?? response;
      return data.map((json) => Team.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Get organization members
  Future<List<Map<String, dynamic>>> getOrganizationMembers(String orgId) async {
    final headers = await _getAuthHeaders();

    try {
      final response = await _apiClient.get(
        ApiEndpoints.organizationMembers(orgId),
        headers: headers,
      );

      final List<dynamic> data = response['members'] ?? response['data'] ?? response;
      return data.map((m) => m as Map<String, dynamic>).toList();
    } catch (e) {
      rethrow;
    }
  }
}
