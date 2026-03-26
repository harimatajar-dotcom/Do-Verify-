import '../repositories/template_repository.dart';

/// Use case to get templates with pagination
class GetTemplatesPaginatedUseCase {
  final TemplateRepository _repository;

  GetTemplatesPaginatedUseCase(this._repository);

  /// Execute the use case
  /// Returns a map with 'templates' (List<TemplateEntity>) and 'hasMore' (bool)
  Future<Map<String, dynamic>> call({int page = 1, int limit = 12}) async {
    return await _repository.getTemplatesPaginated(page: page, limit: limit);
  }
}
