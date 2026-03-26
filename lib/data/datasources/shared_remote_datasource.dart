import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../models/shared_model.dart';
import '../services/auth_service.dart';

// ANSI color codes for console
const String _green = '\x1B[32m';
const String _red = '\x1B[31m';
const String _reset = '\x1B[0m';

/// Remote data source for shared checklists
class SharedRemoteDataSource {
  final ApiClient _apiClient;
  final AuthService _authService;

  SharedRemoteDataSource({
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

  /// Get shared checklist by share ID
  Future<SharedChecklistModel> getSharedById(String shareId) async {
    final headers = await _getAuthHeaders();

    try {
      final response = await _apiClient.get(
        ApiEndpoints.sharedById(shareId),
        headers: headers,
      );

      // ApiClient returns parsed JSON directly
      final data = response as Map<String, dynamic>;
      // Handle both direct response and nested data
      final sharedData = data['data'] as Map<String, dynamic>? ??
                         data['share'] as Map<String, dynamic>? ??
                         data;

      print('$_green========== SHARED CHECKLIST FETCHED ==========$_reset');
      print('$_green Share ID: $shareId $_reset');
      print('$_green Data: $sharedData $_reset');
      print('$_green===============================================$_reset');

      return SharedChecklistModel.fromJson(sharedData);
    } catch (e) {
      print('$_red========== SHARED CHECKLIST FETCH FAILED ==========$_reset');
      print('$_red Share ID: $shareId $_reset');
      print('$_red Error: $e $_reset');
      print('$_red====================================================$_reset');
      rethrow;
    }
  }

  /// Get activity for a shared checklist
  Future<List<SharedActivityModel>> getSharedActivity(String shareId) async {
    final headers = await _getAuthHeaders();

    try {
      final response = await _apiClient.get(
        ApiEndpoints.sharedActivity(shareId),
        headers: headers,
      );

      // ApiClient returns parsed JSON directly
      final data = response as Map<String, dynamic>;
      // Handle both direct response and nested data
      final activityList = (data['data'] as List?) ??
                          (data['activities'] as List?) ??
                          (data['activity'] as List?) ??
                          [];

      print('$_green========== SHARED ACTIVITY FETCHED ==========$_reset');
      print('$_green Share ID: $shareId $_reset');
      print('$_green Activity count: ${activityList.length} $_reset');
      print('$_green==============================================$_reset');

      return activityList
          .map((json) => SharedActivityModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('$_red========== SHARED ACTIVITY FETCH FAILED ==========$_reset');
      print('$_red Share ID: $shareId $_reset');
      print('$_red Error: $e $_reset');
      print('$_red==================================================$_reset');
      rethrow;
    }
  }

  /// Get all checklists shared with current user
  Future<List<SharedChecklistModel>> getSharedWithMe() async {
    final headers = await _getAuthHeaders();

    try {
      final response = await _apiClient.get(
        ApiEndpoints.sharedWithMe,
        headers: headers,
      );

      // ApiClient returns parsed JSON directly
      List<dynamic> sharedList;
      if (response is List) {
        sharedList = response;
      } else {
        final data = response as Map<String, dynamic>;
        sharedList = (data['data'] as List?) ??
                     (data['items'] as List?) ??
                     (data['shared'] as List?) ??
                     [];
      }

      print('$_green========== SHARED WITH ME FETCHED ==========$_reset');
      print('$_green Count: ${sharedList.length} $_reset');
      print('$_green=============================================$_reset');

      return sharedList
          .map((json) => SharedChecklistModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('$_red========== SHARED WITH ME FETCH FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red==================================================$_reset');
      rethrow;
    }
  }

  /// Get all checklists shared by current user
  Future<List<SharedChecklistModel>> getSharedByMe() async {
    final headers = await _getAuthHeaders();

    try {
      final response = await _apiClient.get(
        ApiEndpoints.sharedByMe,
        headers: headers,
      );

      // ApiClient returns parsed JSON directly
      List<dynamic> sharedList;
      if (response is List) {
        sharedList = response;
      } else {
        final data = response as Map<String, dynamic>;
        sharedList = (data['data'] as List?) ??
                     (data['items'] as List?) ??
                     (data['shared'] as List?) ??
                     [];
      }

      print('$_green========== SHARED BY ME FETCHED ==========$_reset');
      print('$_green Count: ${sharedList.length} $_reset');
      print('$_green===========================================$_reset');

      return sharedList
          .map((json) {
            final model = SharedChecklistModel.fromJson(json as Map<String, dynamic>);
            // Mark as shared by me
            return SharedChecklistModel(
              id: model.id,
              title: model.title,
              description: model.description,
              ownerName: model.ownerName,
              ownerInitials: model.ownerInitials,
              ownerColor: model.ownerColor,
              permission: model.permission,
              sharedTime: model.sharedTime,
              totalTasks: model.totalTasks,
              completedTasks: model.completedTasks,
              isSharedByMe: true,
              collaboratorCount: model.collaboratorCount,
            );
          })
          .toList();
    } catch (e) {
      print('$_red========== SHARED BY ME FETCH FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red================================================$_reset');
      rethrow;
    }
  }
}
