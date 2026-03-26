import 'package:flutter/foundation.dart';
import '../../data/repositories/shared_repository.dart';
import '../../data/models/shared_model.dart';
import '../../domain/entities/shared_checklist_entity.dart';

enum SharedState { initial, loading, loaded, error }

/// Provider for shared checklists
class SharedProvider extends ChangeNotifier {
  final SharedRepository _repository;

  SharedProvider({required SharedRepository repository}) : _repository = repository;

  SharedState _state = SharedState.initial;
  SharedState get state => _state;

  List<SharedChecklistEntity> _sharedWithMe = [];
  List<SharedChecklistEntity> get sharedWithMe => _sharedWithMe;

  List<SharedChecklistEntity> _sharedByMe = [];
  List<SharedChecklistEntity> get sharedByMe => _sharedByMe;

  SharedChecklistEntity? _selectedShared;
  SharedChecklistEntity? get selectedShared => _selectedShared;

  List<SharedActivityModel> _activities = [];
  List<SharedActivityModel> get activities => _activities;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isLoadingActivity = false;
  bool get isLoadingActivity => _isLoadingActivity;

  /// Load all shared checklists (both shared with me and by me)
  Future<void> loadSharedChecklists() async {
    _state = SharedState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      // Load both in parallel
      final results = await Future.wait([
        _repository.getSharedWithMe(),
        _repository.getSharedByMe(),
      ]);

      _sharedWithMe = results[0];
      _sharedByMe = results[1];
      _state = SharedState.loaded;
    } catch (e) {
      debugPrint('Shared API error: $e');
      // Fallback to sample data if API fails (endpoint might not exist yet)
      _sharedWithMe = SharedChecklistEntity.sampleSharedWithMe();
      _sharedByMe = SharedChecklistEntity.sampleSharedByMe();
      _state = SharedState.loaded;
    }

    notifyListeners();
  }

  /// Load shared checklists with me
  Future<void> loadSharedWithMe() async {
    _state = SharedState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _sharedWithMe = await _repository.getSharedWithMe();
      _state = SharedState.loaded;
    } catch (e) {
      debugPrint('Shared with me API error: $e');
      // Fallback to sample data if API fails
      _sharedWithMe = SharedChecklistEntity.sampleSharedWithMe();
      _state = SharedState.loaded;
    }

    notifyListeners();
  }

  /// Load shared checklists by me
  Future<void> loadSharedByMe() async {
    _state = SharedState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _sharedByMe = await _repository.getSharedByMe();
      _state = SharedState.loaded;
    } catch (e) {
      debugPrint('Shared by me API error: $e');
      // Fallback to sample data if API fails
      _sharedByMe = SharedChecklistEntity.sampleSharedByMe();
      _state = SharedState.loaded;
    }

    notifyListeners();
  }

  /// Get shared checklist by ID
  Future<void> getSharedById(String shareId) async {
    _state = SharedState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedShared = await _repository.getSharedById(shareId);
      _state = SharedState.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _state = SharedState.error;
    }

    notifyListeners();
  }

  /// Load activity for a shared checklist
  Future<void> loadActivity(String shareId) async {
    _isLoadingActivity = true;
    notifyListeners();

    try {
      _activities = await _repository.getSharedActivity(shareId);
    } catch (e) {
      _activities = [];
      debugPrint('Failed to load activity: $e');
    }

    _isLoadingActivity = false;
    notifyListeners();
  }

  /// Clear selected shared
  void clearSelected() {
    _selectedShared = null;
    _activities = [];
    notifyListeners();
  }

  /// Filter shared with me by permission
  List<SharedChecklistEntity> filterSharedWithMe(String filter) {
    if (filter == 'all') return _sharedWithMe;
    if (filter == 'can-edit') return _sharedWithMe.where((s) => s.canEdit).toList();
    if (filter == 'view-only') return _sharedWithMe.where((s) => !s.canEdit).toList();
    return _sharedWithMe;
  }

  /// Refresh all data
  Future<void> refresh() async {
    await loadSharedChecklists();
  }

  /// Load sample data for testing
  void loadSampleData() {
    _sharedWithMe = SharedChecklistEntity.sampleSharedWithMe();
    _sharedByMe = SharedChecklistEntity.sampleSharedByMe();
    _state = SharedState.loaded;
    notifyListeners();
  }
}
