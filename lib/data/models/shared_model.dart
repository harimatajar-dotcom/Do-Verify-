import '../../domain/entities/shared_checklist_entity.dart';

/// Model for shared checklist API response
class SharedChecklistModel extends SharedChecklistEntity {
  const SharedChecklistModel({
    required super.id,
    required super.title,
    super.description,
    required super.ownerName,
    required super.ownerInitials,
    required super.ownerColor,
    required super.permission,
    required super.sharedTime,
    required super.totalTasks,
    required super.completedTasks,
    super.isSharedByMe,
    super.collaboratorCount,
  });

  factory SharedChecklistModel.fromJson(Map<String, dynamic> json) {
    // Parse owner info
    final owner = json['owner'] as Map<String, dynamic>?;
    final ownerName = owner?['name'] as String? ?? json['ownerName'] as String? ?? 'Unknown';
    final ownerInitials = _getInitials(ownerName);
    final ownerColor = owner?['avatarColor'] as String? ?? json['ownerColor'] as String? ?? '#2563EB';

    // Parse checklist info
    final checklist = json['checklist'] as Map<String, dynamic>?;
    final title = checklist?['title'] as String? ?? json['title'] as String? ?? 'Untitled';
    final description = checklist?['description'] as String? ?? json['description'] as String?;
    final totalTasks = checklist?['totalTasks'] as int? ?? json['totalTasks'] as int? ?? 0;
    final completedTasks = checklist?['completedTasks'] as int? ?? json['completedTasks'] as int? ?? 0;

    // Parse permission
    final permission = json['permission'] as String? ?? 'view';

    // Parse shared time
    final sharedAt = json['sharedAt'] as String? ?? json['createdAt'] as String?;
    final sharedTime = _formatSharedTime(sharedAt);

    // Parse collaborators
    final collaborators = json['collaborators'] as List?;
    final collaboratorCount = collaborators?.length ?? json['collaboratorCount'] as int?;

    return SharedChecklistModel(
      id: json['id']?.toString() ?? json['shareId']?.toString() ?? '',
      title: title,
      description: description,
      ownerName: ownerName,
      ownerInitials: ownerInitials,
      ownerColor: ownerColor,
      permission: permission,
      sharedTime: sharedTime,
      totalTasks: totalTasks,
      completedTasks: completedTasks,
      isSharedByMe: json['isSharedByMe'] as bool? ?? false,
      collaboratorCount: collaboratorCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'ownerName': ownerName,
      'ownerInitials': ownerInitials,
      'ownerColor': ownerColor,
      'permission': permission,
      'sharedTime': sharedTime,
      'totalTasks': totalTasks,
      'completedTasks': completedTasks,
      'isSharedByMe': isSharedByMe,
      'collaboratorCount': collaboratorCount,
    };
  }

  static String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return '?';
  }

  static String _formatSharedTime(String? dateString) {
    if (dateString == null) return 'recently';

    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        if (difference.inHours == 0) {
          return '${difference.inMinutes} min ago';
        }
        return '${difference.inHours} hours ago';
      } else if (difference.inDays == 1) {
        return 'yesterday';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else if (difference.inDays < 30) {
        final weeks = (difference.inDays / 7).floor();
        return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
      } else {
        final months = (difference.inDays / 30).floor();
        return '$months ${months == 1 ? 'month' : 'months'} ago';
      }
    } catch (_) {
      return 'recently';
    }
  }
}

/// Model for shared checklist activity
class SharedActivityModel {
  final String id;
  final String type;
  final String message;
  final String userName;
  final String userInitials;
  final String userColor;
  final DateTime timestamp;

  const SharedActivityModel({
    required this.id,
    required this.type,
    required this.message,
    required this.userName,
    required this.userInitials,
    required this.userColor,
    required this.timestamp,
  });

  factory SharedActivityModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>?;
    final userName = user?['name'] as String? ?? json['userName'] as String? ?? 'Unknown';

    return SharedActivityModel(
      id: json['id']?.toString() ?? '',
      type: json['type'] as String? ?? 'update',
      message: json['message'] as String? ?? '',
      userName: userName,
      userInitials: _getInitials(userName),
      userColor: user?['avatarColor'] as String? ?? json['userColor'] as String? ?? '#2563EB',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  static String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return '?';
  }

  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }
}
