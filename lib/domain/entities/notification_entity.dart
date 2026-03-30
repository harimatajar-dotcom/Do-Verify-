/// Notification type enum
enum NotificationType {
  taskCompleted,
  checklistCompleted,
  checklistShared,
  collaboratorAdded,
  collaboratorRemoved,
  reminder,
  deadline,
  mention,
  comment,
  update,
  shared,
  complete,
}

/// Notification entity
class NotificationEntity {
  final String id;
  final NotificationType type;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final String? checklistId;
  final String? tag;
  final bool hasActions;

  const NotificationEntity({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
    this.checklistId,
    this.tag,
    this.hasActions = false,
  });

  String get timeAgo {
    final now = DateTime.now();
    final diff = now.difference(createdAt);

    if (diff.inDays > 7) {
      return '${(diff.inDays / 7).floor()} week${diff.inDays >= 14 ? 's' : ''} ago';
    } else if (diff.inDays > 0) {
      if (diff.inDays == 1) return 'Yesterday';
      return '${diff.inDays} days ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours} hour${diff.inHours > 1 ? 's' : ''} ago';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes} minute${diff.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }

  /// Get formatted date and time
  String get formattedDateTime {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final notificationDate = DateTime(createdAt.year, createdAt.month, createdAt.day);

    final hour = createdAt.hour;
    final minute = createdAt.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final timeStr = '$hour12:$minute $period';

    if (notificationDate == today) {
      return 'Today at $timeStr';
    } else if (notificationDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday at $timeStr';
    } else {
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[createdAt.month - 1]} ${createdAt.day} at $timeStr';
    }
  }

  NotificationEntity copyWith({
    String? id,
    NotificationType? type,
    String? title,
    String? message,
    DateTime? createdAt,
    bool? isRead,
    String? checklistId,
    String? tag,
    bool? hasActions,
  }) {
    return NotificationEntity(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      checklistId: checklistId ?? this.checklistId,
      tag: tag ?? this.tag,
      hasActions: hasActions ?? this.hasActions,
    );
  }

  /// Create from JSON (API response)
  factory NotificationEntity.fromJson(Map<String, dynamic> json) {
    // Parse related task info for tag
    String? taskText;
    final relatedTask = json['relatedTask'];
    if (relatedTask is Map<String, dynamic>) {
      taskText = relatedTask['taskText'] as String?;
    }

    // Parse checklist ID - can be string or object with _id
    String? checklistId;
    final relatedChecklist = json['relatedChecklist'];
    if (relatedChecklist is String) {
      checklistId = relatedChecklist;
    } else if (relatedChecklist is Map<String, dynamic>) {
      checklistId = relatedChecklist['_id']?.toString() ?? relatedChecklist['id']?.toString();
    }
    checklistId ??= json['checklistId']?.toString() ?? json['checklist']?.toString();

    // Parse type safely
    String? typeStr;
    final typeValue = json['type'];
    if (typeValue is String) {
      typeStr = typeValue;
    }

    return NotificationEntity(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      type: _parseNotificationType(typeStr),
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? json['body']?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString()).toLocal()
          : DateTime.now(),
      isRead: json['isRead'] == true || json['read'] == true,
      checklistId: checklistId,
      tag: taskText ?? json['tag']?.toString() ?? json['category']?.toString(),
      hasActions: json['actionUrl'] != null || json['hasActions'] == true,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'title': title,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
      'checklistId': checklistId,
      'tag': tag,
      'hasActions': hasActions,
    };
  }

  static NotificationType _parseNotificationType(String? type) {
    switch (type?.toLowerCase()) {
      case 'task_completed':
        return NotificationType.taskCompleted;
      case 'checklist_completed':
        return NotificationType.checklistCompleted;
      case 'checklist_shared':
        return NotificationType.checklistShared;
      case 'collaborator_added':
        return NotificationType.collaboratorAdded;
      case 'collaborator_removed':
        return NotificationType.collaboratorRemoved;
      case 'reminder':
        return NotificationType.reminder;
      case 'deadline':
        return NotificationType.deadline;
      case 'mention':
        return NotificationType.mention;
      case 'comment':
        return NotificationType.comment;
      case 'shared':
      case 'share':
        return NotificationType.shared;
      case 'complete':
      case 'completed':
        return NotificationType.complete;
      case 'update':
      default:
        return NotificationType.update;
    }
  }

  static List<NotificationEntity> sampleData() {
    return [
      NotificationEntity(
        id: '1',
        type: NotificationType.mention,
        title: 'Sarah mentioned you in a comment',
        message: '"@you Can you review the final step before we launch?"',
        createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
        tag: 'Marketing Campaign Q1',
      ),
      NotificationEntity(
        id: '2',
        type: NotificationType.shared,
        title: 'Alex Lee shared a checklist with you',
        message: 'Sprint 24 Planning - Development tasks for the upcoming sprint',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        tag: 'Can Edit',
        hasActions: true,
      ),
      NotificationEntity(
        id: '3',
        type: NotificationType.deadline,
        title: 'Deadline approaching!',
        message: 'Project Launch checklist is due tomorrow. 3 tasks remaining.',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        tag: 'Due Tomorrow',
      ),
      NotificationEntity(
        id: '4',
        type: NotificationType.complete,
        title: 'Checklist completed!',
        message: 'Great job! You completed "Weekly Review" checklist.',
        createdAt: DateTime.now().subtract(const Duration(hours: 4)),
        isRead: true,
      ),
      NotificationEntity(
        id: '5',
        type: NotificationType.comment,
        title: 'New comment on your checklist',
        message: 'Mike Kim: "I\'ve updated the budget numbers in task 3"',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        tag: 'Product Roadmap',
        isRead: true,
      ),
      NotificationEntity(
        id: '6',
        type: NotificationType.update,
        title: 'Task updated',
        message: 'Jane Wilson marked "Schedule moving company" as complete',
        createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 4)),
        isRead: true,
      ),
      NotificationEntity(
        id: '7',
        type: NotificationType.reminder,
        title: 'Reminder: Daily standup checklist',
        message: 'Don\'t forget to complete your daily standup tasks',
        createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 8)),
        isRead: true,
      ),
    ];
  }
}
