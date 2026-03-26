/// Permission service for role-based access control
///
/// Roles hierarchy:
/// - super_admin, org_admin, manager: Full access
/// - member: Limited access (can edit own checklists only)
/// - viewer: View only access
class PermissionService {
  PermissionService._();

  // Role constants
  static const String superAdmin = 'super_admin';
  static const String orgAdmin = 'org_admin';
  static const String manager = 'manager';
  static const String member = 'member';
  static const String viewer = 'viewer';

  // Full access roles
  static const List<String> fullAccessRoles = [superAdmin, orgAdmin, manager];

  /// Check if role has full access (super_admin, org_admin, manager)
  static bool hasFullAccess(String? role) {
    if (role == null || role.isEmpty) return false;
    return fullAccessRoles.contains(role.toLowerCase());
  }

  /// Check if role is viewer
  static bool isViewer(String? role) {
    if (role == null || role.isEmpty) return false;
    return role.toLowerCase() == viewer;
  }

  /// Check if role is member
  static bool isMember(String? role) {
    if (role == null || role.isEmpty) return false;
    return role.toLowerCase() == member;
  }

  /// Check if user has no valid membership/role
  static bool hasNoMembership(String? role) {
    return role == null || role.isEmpty;
  }

  /// Check if user can create checklists
  /// Full access roles + member can create, viewer cannot
  static bool canCreateChecklist(String? role) {
    if (hasNoMembership(role)) return false;
    if (isViewer(role)) return false;
    return true;
  }

  /// Check if user can use templates
  /// Full access roles + member can use, viewer cannot
  static bool canUseTemplates(String? role) {
    if (hasNoMembership(role)) return false;
    if (isViewer(role)) return false;
    return true;
  }

  /// Check if user can edit a specific checklist
  /// - Full access roles: Always can edit
  /// - Member: Can edit only private checklists (visibility: 'private')
  /// - Viewer: Never
  static bool canEditChecklist({
    required String? role,
    required String? checklistOwnerId,
    required String? currentUserId,
    bool isTeamChecklist = false,
  }) {
    if (hasNoMembership(role)) return false;
    if (isViewer(role)) return false;
    if (hasFullAccess(role)) return true;

    // Member role - can only edit private checklists, not team ones
    if (isMember(role)) {
      // Team checklist (visibility: 'team') = shared from org, hide menu
      if (isTeamChecklist) return false;
      // Private checklist (visibility: 'private') = member's own, show menu
      return true;
    }

    return false;
  }

  /// Check if user can delete a checklist
  /// Same rules as edit
  static bool canDeleteChecklist({
    required String? role,
    required String? checklistOwnerId,
    required String? currentUserId,
    bool isTeamChecklist = false,
  }) {
    return canEditChecklist(
      role: role,
      checklistOwnerId: checklistOwnerId,
      currentUserId: currentUserId,
      isTeamChecklist: isTeamChecklist,
    );
  }

  /// Check if user can add tasks to a checklist
  /// Same rules as edit
  static bool canAddTask({
    required String? role,
    required String? checklistOwnerId,
    required String? currentUserId,
    bool isTeamChecklist = false,
  }) {
    return canEditChecklist(
      role: role,
      checklistOwnerId: checklistOwnerId,
      currentUserId: currentUserId,
      isTeamChecklist: isTeamChecklist,
    );
  }

  /// Check if user can delete tasks from a checklist
  /// Same rules as edit
  static bool canDeleteTask({
    required String? role,
    required String? checklistOwnerId,
    required String? currentUserId,
    bool isTeamChecklist = false,
  }) {
    return canEditChecklist(
      role: role,
      checklistOwnerId: checklistOwnerId,
      currentUserId: currentUserId,
      isTeamChecklist: isTeamChecklist,
    );
  }

  /// Check if 3-dot menu should be shown for a checklist
  /// - Full access roles: Always show
  /// - Member: Show only for private checklists (hide for team)
  /// - Viewer: Never show
  static bool shouldShowThreeDotMenu({
    required String? role,
    required String? checklistOwnerId,
    required String? currentUserId,
    bool isTeamChecklist = false,
  }) {
    return canEditChecklist(
      role: role,
      checklistOwnerId: checklistOwnerId,
      currentUserId: currentUserId,
      isTeamChecklist: isTeamChecklist,
    );
  }

  /// Permission denied messages
  static const String noPermissionToCreate =
      "You don't have permission to create a checklist.";
  static const String noPermissionToUseTemplate =
      "You don't have permission to use templates.";
  static const String noPermissionToEdit =
      "You don't have permission to edit this checklist.";
  static const String noPermissionToDelete =
      "You don't have permission to delete this checklist.";
  static const String noMembershipMessage =
      "You don't have any organization membership. Please contact your administrator.";
}
