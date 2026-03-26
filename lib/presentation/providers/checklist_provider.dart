import 'package:flutter/foundation.dart';
import '../../data/repositories/checklist_repository.dart';
import '../../domain/entities/checklist_entity.dart';

enum ChecklistState { initial, loading, loaded, error }

class ChecklistProvider extends ChangeNotifier {
  final ChecklistRepository _repository;

  ChecklistState _state = ChecklistState.initial;
  List<ChecklistEntity> _checklists = [];
  String? _error;

  ChecklistProvider({ChecklistRepository? repository})
      : _repository = repository ?? ChecklistRepository();

  ChecklistState get state => _state;
  List<ChecklistEntity> get checklists => _checklists;
  String? get error => _error;
  bool get isLoading => _state == ChecklistState.loading;

  int get totalCount => _checklists.length;
  int get completedCount =>
      _checklists.where((c) => c.status == ChecklistStatus.completed).length;
  int get inProgressCount =>
      _checklists.where((c) => c.status == ChecklistStatus.inProgress).length;

  /// Fetch all checklists from API
  Future<void> fetchChecklists({String? status}) async {
    _state = ChecklistState.loading;
    _error = null;
    notifyListeners();

    try {
      _checklists = await _repository.getChecklists(status: status);
      _state = ChecklistState.loaded;
    } catch (e) {
      _error = e.toString();
      _state = ChecklistState.error;
    }
    notifyListeners();
  }

  /// Refresh checklists
  Future<void> refresh() async {
    await fetchChecklists();
  }

  /// Filter checklists locally by status
  List<ChecklistEntity> filterByStatus(String filter) {
    switch (filter) {
      case 'in-progress':
        return _checklists
            .where((c) => c.status == ChecklistStatus.inProgress)
            .toList();
      case 'completed':
        return _checklists
            .where((c) => c.status == ChecklistStatus.completed)
            .toList();
      case 'shared':
        return _checklists
            .where((c) => c.status == ChecklistStatus.shared)
            .toList();
      default:
        return _checklists;
    }
  }

  /// Search checklists locally
  List<ChecklistEntity> search(String query) {
    if (query.isEmpty) return _checklists;
    final lower = query.toLowerCase();
    return _checklists
        .where((c) => c.title.toLowerCase().contains(lower))
        .toList();
  }

  /// Create a new checklist
  Future<void> createChecklist({
    required String name,
    String? description,
    required List<String> tasks,
    String? team,
    String? visibility,
  }) async {
    try {
      await _repository.createChecklist(
        name: name,
        description: description,
        tasks: tasks,
        team: team,
        visibility: visibility,
      );
      // Refresh the list after creation
      await fetchChecklists();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// Delete a checklist
  Future<void> deleteChecklist(String checklistId) async {
    try {
      await _repository.deleteChecklist(checklistId: checklistId);
      // Remove from local list immediately for instant UI update
      _checklists.removeWhere((c) => c.id == checklistId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// Update a checklist
  /// Pass team or assignedTo to reassign (automatically unassigns previous)
  Future<void> updateChecklist({
    required String checklistId,
    String? name,
    String? description,
    String? team,
    String? assignedTo,
  }) async {
    try {
      await _repository.updateChecklist(
        checklistId: checklistId,
        name: name,
        description: description,
        team: team,
        assignedTo: assignedTo,
      );
      // Refresh the list after update
      await fetchChecklists();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
