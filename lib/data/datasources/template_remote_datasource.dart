import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../models/template_model.dart';
import '../services/auth_service.dart';

/// Remote data source for templates
/// Handles API calls for template data
class TemplateRemoteDataSource {
  final ApiClient _apiClient;
  final AuthService _authService;

  TemplateRemoteDataSource(this._apiClient, {AuthService? authService})
      : _authService = authService ?? AuthService();

  /// Get auth headers
  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await _authService.getToken();
    return {
      'Authorization': 'Bearer $token',
    };
  }

  /// Extract list data from various response formats
  List<dynamic> _extractList(dynamic response) {
    if (response is List) return response;
    if (response is Map<String, dynamic>) {
      return response['templates'] ?? response['data'] ?? [];
    }
    return [];
  }

  /// Get all templates from API (first page, no pagination)
  Future<List<TemplateModel>> getAllTemplates() async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.get(
      ApiEndpoints.templates,
      headers: headers,
    );
    final data = _extractList(response);
    return data
        .map((json) => TemplateModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Get templates with pagination
  /// Returns a map with 'templates' list and 'hasMore' boolean
  Future<Map<String, dynamic>> getTemplatesPaginated({
    int page = 1,
    int limit = 12,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.get(
      ApiEndpoints.templatesPaginated(page, limit: limit),
      headers: headers,
    );

    final data = _extractList(response);
    final templates = data
        .map((json) => TemplateModel.fromJson(json as Map<String, dynamic>))
        .toList();

    // Try to extract pagination metadata from response
    bool hasMore = templates.length >= limit;
    if (response is Map<String, dynamic>) {
      final totalPages = response['totalPages'] ?? response['total_pages'];
      final total = response['total'] ?? response['totalCount'];
      if (totalPages != null) {
        hasMore = page < (totalPages as int);
      } else if (total != null) {
        hasMore = (page * limit) < (total as int);
      }
    }

    return {
      'templates': templates,
      'hasMore': hasMore,
    };
  }

  /// Get featured templates from API
  Future<List<TemplateModel>> getFeaturedTemplates() async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.get(
      ApiEndpoints.featuredTemplates,
      headers: headers,
    );
    final data = _extractList(response);
    return data
        .map((json) => TemplateModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Get template by ID from API
  Future<TemplateModel?> getTemplateById(String id) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await _apiClient.get(
        ApiEndpoints.templateById(id),
        headers: headers,
      );
      if (response is Map<String, dynamic>) {
        final data = response['template'] ?? response['data'] ?? response;
        if (data is Map<String, dynamic>) {
          return TemplateModel.fromJson(data);
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Get templates by category from API
  Future<List<TemplateModel>> getTemplatesByCategory(String category) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.get(
      ApiEndpoints.templatesByCategory(category),
      headers: headers,
    );
    final data = _extractList(response);
    return data
        .map((json) => TemplateModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Search templates from API
  Future<List<TemplateModel>> searchTemplates(String query) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.get(
      ApiEndpoints.searchTemplates(query),
      headers: headers,
    );
    final data = _extractList(response);
    return data
        .map((json) => TemplateModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
