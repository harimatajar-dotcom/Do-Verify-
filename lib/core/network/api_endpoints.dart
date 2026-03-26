/// API endpoints for Do-Verify
class ApiEndpoints {
  ApiEndpoints._();

  // Base URL
  static const String baseUrl = 'https://api.do-verify.com/api';

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  // User endpoints
  static const String userMe = '/users/me';
  static const String userProfile = '/users/profile';
  static const String userStats = '/users/stats';
  static String userById(String id) => '/users/$id';

  // Checklists endpoints
  static const String checklists = '/checklists';
  static String checklistById(String id) => '/checklists/$id';
  static String checklistTasks(String id) => '/checklists/$id/tasks';
  static String checklistShare(String id) => '/checklists/$id/share';
  static String checklistDuplicate(String id) => '/checklists/$id/duplicate';
  static String checklistToggleTask(String id, int taskIndex) =>
      '/checklists/$id/tasks/$taskIndex/toggle';
  static String checklistDeleteTask(String id, int taskIndex) =>
      '/checklists/$id/tasks/$taskIndex';
  static String checklistAssignTeam(String id) => '/checklists/$id/assign-team';
  static String checklistAssign(String id) => '/checklists/$id/assign';

  // Templates
  static const String templates = '/templates';
  static String templatesPaginated(int page, {int limit = 12}) =>
      '/templates?page=$page&limit=$limit';
  static const String featuredTemplates = '/templates/featured';
  static String templateById(String id) => '/templates/$id';
  static String templatesByCategory(String category) =>
      '/templates/category/$category';
  static String searchTemplates(String query) =>
      '/templates/search?q=$query';

  // Categories
  static const String categories = '/categories';

  // Organizations
  static const String organizations = '/organizations';
  static const String organizationMemberships = '/organizations/memberships';
  static String organizationById(String id) => '/organizations/$id';
  static String organizationMembers(String id) => '/organizations/$id/members';
  static String organizationSwitch(String id) => '/organizations/$id/switch';

  // Teams
  static const String teams = '/teams';
  static String teamById(String id) => '/teams/$id';
  static String teamMembers(String id) => '/teams/$id/members';

  // Notifications
  static const String notifications = '/notifications';
  static const String notificationsUnreadCount = '/notifications/unread-count';
  static String notificationById(String id) => '/notifications/$id';
  static String notificationMarkRead(String id) => '/notifications/$id/read';
  static const String notificationsReadAll = '/notifications/read-all';

  // Shared endpoints
  static const String shared = '/shared';
  static const String sharedWithMe = '/shared/with-me';
  static const String sharedByMe = '/shared/by-me';
  static String sharedById(String shareId) => '/shared/$shareId';
  static String sharedActivity(String shareId) => '/shared/$shareId/activity';

  // Full URL builders
  static String getFullUrl(String endpoint) => '$baseUrl$endpoint';
}
