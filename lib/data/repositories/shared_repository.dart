import '../../domain/entities/shared_checklist_entity.dart';
import '../datasources/shared_remote_datasource.dart';
import '../models/shared_model.dart';

/// Repository for shared checklists
class SharedRepository {
  final SharedRemoteDataSource _remoteDataSource;

  SharedRepository({required SharedRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  /// Get shared checklist by share ID
  Future<SharedChecklistEntity> getSharedById(String shareId) async {
    return await _remoteDataSource.getSharedById(shareId);
  }

  /// Get activity for a shared checklist
  Future<List<SharedActivityModel>> getSharedActivity(String shareId) async {
    return await _remoteDataSource.getSharedActivity(shareId);
  }

  /// Get all checklists shared with current user
  Future<List<SharedChecklistEntity>> getSharedWithMe() async {
    return await _remoteDataSource.getSharedWithMe();
  }

  /// Get all checklists shared by current user
  Future<List<SharedChecklistEntity>> getSharedByMe() async {
    return await _remoteDataSource.getSharedByMe();
  }
}
