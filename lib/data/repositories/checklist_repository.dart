import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../domain/entities/checklist_entity.dart';
import '../services/auth_service.dart';

// ANSI color codes for console
const String _green = '\x1B[32m';
const String _red = '\x1B[31m';
const String _reset = '\x1B[0m';

/// Repository for checklist operations
class ChecklistRepository {
  final ApiClient _apiClient;
  final AuthService _authService;

  ChecklistRepository({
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

  /// Get all checklists
  Future<List<ChecklistEntity>> getChecklists({
    String? status,
    String sort = '-createdAt',
  }) async {
    final headers = await _getAuthHeaders();
    final queryParams = <String, String>{
      'sort': sort,
    };
    if (status != null) {
      queryParams['status'] = status;
    }

    try {
      final response = await _apiClient.get(
        ApiEndpoints.checklists,
        headers: headers,
        queryParams: queryParams,
      );

      final List<dynamic> data =
          response['checklists'] ?? response['data'] ?? response;
      final checklists =
          data.map((json) => ChecklistEntity.fromJson(json)).toList();

      print('$_green========== CHECKLISTS FETCHED ==========$_reset');
      print('$_green Count: ${checklists.length} $_reset');
      print('$_green=========================================$_reset');

      return checklists;
    } catch (e) {
      print('$_red========== CHECKLISTS FETCH FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red================================================$_reset');
      rethrow;
    }
  }

  /// Create a new checklist
  Future<Map<String, dynamic>> createChecklist({
    required String name,
    String? description,
    required List<String> tasks,
    String? team,
    String? visibility,
  }) async {
    final headers = await _getAuthHeaders();
    final body = <String, dynamic>{
      'name': name,
      'tasks': tasks.map((task) => {'text': task}).toList(),
    };

    if (description != null && description.isNotEmpty) {
      body['description'] = description;
    }
    if (team != null) {
      body['team'] = team;
    }
    if (visibility != null) {
      body['visibility'] = visibility;
    }

    try {
      final response = await _apiClient.post(
        ApiEndpoints.checklists,
        headers: headers,
        body: body,
      );

      print('$_green========== CHECKLIST CREATED ==========$_reset');
      print('$_green Name: $name $_reset');
      print('$_green Tasks: ${tasks.length} $_reset');
      print('$_green Response: $response $_reset');
      print('$_green========================================$_reset');

      return response as Map<String, dynamic>;
    } catch (e) {
      print('$_red========== CHECKLIST CREATE FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red==============================================$_reset');
      rethrow;
    }
  }

  /// Update an existing checklist
  /// Pass team or assignedTo to reassign (automatically unassigns previous)
  Future<Map<String, dynamic>> updateChecklist({
    required String checklistId,
    String? name,
    String? description,
    String? team,
    String? assignedTo,
  }) async {
    final headers = await _getAuthHeaders();
    final body = <String, dynamic>{};

    if (name != null && name.isNotEmpty) {
      body['name'] = name;
    }
    if (description != null) {
      body['description'] = description;
    }
    if (team != null) {
      body['team'] = team;
    }
    if (assignedTo != null) {
      body['assignedTo'] = assignedTo;
    }

    try {
      final response = await _apiClient.put(
        ApiEndpoints.checklistById(checklistId),
        headers: headers,
        body: body,
      );

      print('$_green========== CHECKLIST UPDATED ==========$_reset');
      print('$_green ID: $checklistId $_reset');
      print('$_green Name: $name $_reset');
      print('$_green Team: $team $_reset');
      print('$_green AssignedTo: $assignedTo $_reset');
      print('$_green Response: $response $_reset');
      print('$_green========================================$_reset');

      return response as Map<String, dynamic>;
    } catch (e) {
      print('$_red========== CHECKLIST UPDATE FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red==============================================$_reset');
      rethrow;
    }
  }

  /// Toggle task completion status
  Future<Map<String, dynamic>> toggleTask({
    required String checklistId,
    required int taskIndex,
    String? note,
  }) async {
    final headers = await _getAuthHeaders();

    try {
      final body = <String, dynamic>{};
      if (note != null && note.isNotEmpty) {
        body['note'] = note;
      }

      final response = await _apiClient.patch(
        ApiEndpoints.checklistToggleTask(checklistId, taskIndex),
        headers: headers,
        body: body.isNotEmpty ? body : null,
      );

      print('$_green========== TASK TOGGLED ==========$_reset');
      print('$_green Checklist: $checklistId $_reset');
      print('$_green Task Index: $taskIndex $_reset');
      print('$_green Response: $response $_reset');
      print('$_green====================================$_reset');

      return response as Map<String, dynamic>;
    } catch (e) {
      print('$_red========== TASK TOGGLE FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red===========================================$_reset');
      rethrow;
    }
  }

  /// Add a new task to an existing checklist
  Future<Map<String, dynamic>> addTask({
    required String checklistId,
    required String text,
  }) async {
    final headers = await _getAuthHeaders();

    try {
      final response = await _apiClient.post(
        ApiEndpoints.checklistTasks(checklistId),
        headers: headers,
        body: {'text': text},
      );

      print('$_green========== TASK ADDED ==========$_reset');
      print('$_green Checklist: $checklistId $_reset');
      print('$_green Task: $text $_reset');
      print('$_green Response: $response $_reset');
      print('$_green==================================$_reset');

      return response as Map<String, dynamic>;
    } catch (e) {
      print('$_red========== TASK ADD FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red=======================================$_reset');
      rethrow;
    }
  }

  /// Share a checklist and get a shareable link
  Future<Map<String, dynamic>> shareChecklist({
    required String checklistId,
    bool allowAnonymousParticipation = false,
  }) async {
    final headers = await _getAuthHeaders();

    try {
      final response = await _apiClient.post(
        ApiEndpoints.checklistShare(checklistId),
        headers: headers,
        body: {
          'allowAnonymousParticipation': allowAnonymousParticipation,
        },
      );

      print('$_green========== CHECKLIST SHARED ==========$_reset');
      print('$_green Checklist: $checklistId $_reset');
      print('$_green Response: $response $_reset');
      print('$_green========================================$_reset');

      return response as Map<String, dynamic>;
    } catch (e) {
      print('$_red========== CHECKLIST SHARE FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red==============================================$_reset');
      rethrow;
    }
  }

  /// Delete a task from a checklist
  Future<void> deleteTask({
    required String checklistId,
    required int taskIndex,
  }) async {
    final headers = await _getAuthHeaders();

    try {
      await _apiClient.delete(
        ApiEndpoints.checklistDeleteTask(checklistId, taskIndex),
        headers: headers,
      );

      print('$_green========== TASK DELETED ==========$_reset');
      print('$_green Checklist: $checklistId $_reset');
      print('$_green Task Index: $taskIndex $_reset');
      print('$_green====================================$_reset');
    } catch (e) {
      print('$_red========== TASK DELETE FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red===========================================$_reset');
      rethrow;
    }
  }

  /// Delete a checklist
  Future<void> deleteChecklist({
    required String checklistId,
  }) async {
    final headers = await _getAuthHeaders();

    try {
      await _apiClient.delete(
        '${ApiEndpoints.checklists}/$checklistId',
        headers: headers,
      );

      print('$_green========== CHECKLIST DELETED ==========$_reset');
      print('$_green Checklist: $checklistId $_reset');
      print('$_green========================================$_reset');
    } catch (e) {
      print('$_red========== CHECKLIST DELETE FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red===============================================$_reset');
      rethrow;
    }
  }

  /// Assign checklist to a team
  Future<Map<String, dynamic>> assignToTeam({
    required String checklistId,
    required String teamId,
  }) async {
    final headers = await _getAuthHeaders();

    try {
      final response = await _apiClient.put(
        ApiEndpoints.checklistById(checklistId),
        headers: headers,
        body: {'team': teamId},
      );

      print('$_green========== CHECKLIST ASSIGNED TO TEAM ==========$_reset');
      print('$_green Checklist: $checklistId $_reset');
      print('$_green Team: $teamId $_reset');
      print('$_green Response: $response $_reset');
      print('$_green==================================================$_reset');

      return response as Map<String, dynamic>;
    } catch (e) {
      print('$_red========== ASSIGN TO TEAM FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red=============================================$_reset');
      rethrow;
    }
  }

  /// Assign checklist to a user
  Future<Map<String, dynamic>> assignToUser({
    required String checklistId,
    required String userId,
  }) async {
    final headers = await _getAuthHeaders();

    try {
      final response = await _apiClient.post(
        ApiEndpoints.checklistAssign(checklistId),
        headers: headers,
        body: {'userId': userId},
      );

      print('$_green========== CHECKLIST ASSIGNED TO USER ==========$_reset');
      print('$_green Checklist: $checklistId $_reset');
      print('$_green User: $userId $_reset');
      print('$_green Response: $response $_reset');
      print('$_green=================================================$_reset');

      return response as Map<String, dynamic>;
    } catch (e) {
      print('$_red========== ASSIGN TO USER FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red=============================================$_reset');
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
      final members = data.map((m) => m as Map<String, dynamic>).toList();

      print('$_green========== ORG MEMBERS FETCHED ==========$_reset');
      print('$_green Org: $orgId $_reset');
      print('$_green Count: ${members.length} $_reset');
      print('$_green==========================================$_reset');

      return members;
    } catch (e) {
      print('$_red========== ORG MEMBERS FETCH FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red================================================$_reset');
      rethrow;
    }
  }

  /// Get activity for a shared checklist
  Future<List<Map<String, dynamic>>> getSharedActivity({
    required String shareId,
  }) async {
    final headers = await _getAuthHeaders();

    try {
      final response = await _apiClient.get(
        ApiEndpoints.sharedActivity(shareId),
        headers: headers,
      );

      final List<dynamic> data = response['activities'] ?? response['data'] ?? response;
      final activities = data.map((a) => a as Map<String, dynamic>).toList();

      print('$_green========== ACTIVITY FETCHED ==========$_reset');
      print('$_green ShareId: $shareId $_reset');
      print('$_green Count: ${activities.length} $_reset');
      print('$_green=======================================$_reset');

      return activities;
    } catch (e) {
      print('$_red========== ACTIVITY FETCH FAILED ==========$_reset');
      print('$_red Error: $e $_reset');
      print('$_red=============================================$_reset');
      return [];
    }
  }
}
