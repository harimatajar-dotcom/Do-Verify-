import 'dart:math' as math;
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/notification_entity.dart';
import '../providers/notification_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with TickerProviderStateMixin {
  String _selectedFilter = 'all';

  // Animation controllers
  late AnimationController _headerController;
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();

    _headerController = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    )..repeat(reverse: true);

    _shimmerController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);

    // Fetch notifications from API
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<NotificationProvider>();
      if (provider.notifications.isEmpty) {
        provider.fetchNotifications();
      }
    });
  }

  @override
  void dispose() {
    _headerController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  List<NotificationEntity> _filterNotifications(List<NotificationEntity> notifications) {
    if (_selectedFilter == 'all') return notifications;
    if (_selectedFilter == 'unread') return notifications.where((n) => !n.isRead).toList();
    if (_selectedFilter == 'mentions') return notifications.where((n) => n.type == NotificationType.mention).toList();
    if (_selectedFilter == 'shared') return notifications.where((n) => n.type == NotificationType.shared || n.type == NotificationType.checklistShared).toList();
    if (_selectedFilter == 'reminders') return notifications.where((n) => n.type == NotificationType.reminder || n.type == NotificationType.deadline).toList();
    return notifications;
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final r = context.responsive;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Consumer<NotificationProvider>(
        builder: (context, provider, child) {
          final filteredNotifications = _filterNotifications(provider.notifications);

          return RefreshIndicator(
            onRefresh: () async {
              await provider.fetchNotifications();
            },
            color: AppColors.primary,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Animated Header
                SliverToBoxAdapter(
                  child: _buildAnimatedHeader(isDark, r, provider),
                ),
                // Filter Chips
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: r.horizontalPadding,
                      vertical: r.h(16),
                    ),
                    child: _buildFilterChips(isDark, r, provider.unreadCount, provider.notifications),
                  ),
                ),
                // Notifications List
                if (filteredNotifications.isEmpty)
                  SliverFillRemaining(
                    child: _buildEmptyState(isDark, r),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: r.horizontalPadding),
                    sliver: _buildNotificationsList(filteredNotifications, isDark, r, provider),
                  ),
                // Bottom padding
                SliverToBoxAdapter(
                  child: SizedBox(height: r.h(100)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAnimatedHeader(bool isDark, Responsive r, NotificationProvider provider) {
    return AnimatedBuilder(
      animation: Listenable.merge([_headerController, _shimmerController]),
      builder: (context, child) {
        final waveValue = _headerController.value;

        return Container(
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(
                -1.0 + waveValue * 0.6,
                -1.0 + waveValue * 0.4,
              ),
              end: Alignment(
                1.0 - waveValue * 0.4,
                1.0 - waveValue * 0.6,
              ),
              colors: isDark
                  ? [
                      const Color(0xFF0F172A),
                      AppColors.primaryDark.withAlpha(50 + (waveValue * 30).toInt()),
                      AppColors.primary.withAlpha(25 + (waveValue * 20).toInt()),
                      const Color(0xFF0F172A),
                    ]
                  : [
                      Colors.white,
                      AppColors.primaryLight.withAlpha(25 + (waveValue * 25).toInt()),
                      AppColors.primary.withAlpha(20 + (waveValue * 20).toInt()),
                      Colors.white,
                    ],
              stops: const [0.0, 0.3, 0.7, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // Floating orbs
              ..._buildFloatingOrbs(isDark, r, waveValue),
              // Content
              child!,
            ],
          ),
        );
      },
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: r.horizontalPadding,
            vertical: r.h(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  _buildGlassBackButton(isDark, r),
                  SizedBox(width: r.w(16)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notifications',
                          style: TextStyle(
                            fontSize: r.sp(24),
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                        SizedBox(height: r.h(2)),
                        Text(
                          provider.unreadCount > 0
                              ? '${provider.unreadCount} unread'
                              : 'All caught up!',
                          style: TextStyle(
                            fontSize: r.sp(14),
                            color: isDark
                                ? AppColors.darkTextMuted
                                : AppColors.lightTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (provider.unreadCount > 0)
                    _buildMarkAllReadButton(isDark, r, provider),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFloatingOrbs(bool isDark, Responsive r, double waveValue) {
    return [
      Positioned(
        top: r.h(-20) + (math.sin(waveValue * math.pi) * r.h(10)),
        right: r.w(-40) + (waveValue * r.w(20)),
        child: Container(
          width: r.w(120),
          height: r.w(120),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: isDark
                  ? [
                      AppColors.primary.withAlpha(30),
                      AppColors.primary.withAlpha(10),
                      Colors.transparent,
                    ]
                  : [
                      AppColors.primary.withAlpha(40),
                      AppColors.primaryLight.withAlpha(15),
                      Colors.transparent,
                    ],
            ),
          ),
        ),
      ),
      Positioned(
        bottom: r.h(-30) + (waveValue * r.h(15)),
        left: r.w(-30) + (math.cos(waveValue * math.pi) * r.w(15)),
        child: Container(
          width: r.w(100),
          height: r.w(100),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: isDark
                  ? [
                      AppColors.primaryDark.withAlpha(25),
                      Colors.transparent,
                    ]
                  : [
                      AppColors.primaryDark.withAlpha(30),
                      Colors.transparent,
                    ],
            ),
          ),
        ),
      ),
    ];
  }

  Widget _buildGlassBackButton(bool isDark, Responsive r) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r.r(14)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: r.w(44),
            height: r.w(44),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withAlpha(15)
                  : Colors.white.withAlpha(180),
              borderRadius: BorderRadius.circular(r.r(14)),
              border: Border.all(
                color: isDark
                    ? Colors.white.withAlpha(20)
                    : Colors.white.withAlpha(200),
                width: 1,
              ),
            ),
            child: Icon(
              Iconsax.arrow_left,
              color: isDark ? Colors.white : AppColors.primaryDark,
              size: r.w(20),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMarkAllReadButton(bool isDark, Responsive r, NotificationProvider provider) {
    return GestureDetector(
      onTap: () {
        provider.markAllAsRead();
        _showToast('All notifications marked as read');
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: r.w(12), vertical: r.h(8)),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primaryDark, AppColors.primary],
          ),
          borderRadius: BorderRadius.circular(r.r(10)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withAlpha(40),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Iconsax.tick_circle,
              color: Colors.white,
              size: r.w(16),
            ),
            SizedBox(width: r.w(6)),
            Text(
              'Mark all',
              style: TextStyle(
                fontSize: r.sp(13),
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips(bool isDark, Responsive r, int unreadCount, List<NotificationEntity> notifications) {
    // Build dynamic filters based on actual notification types
    final filters = <Map<String, dynamic>>[
      {'key': 'all', 'label': 'All', 'icon': Iconsax.notification},
    ];

    // Add Unread filter only if there are unread notifications
    if (unreadCount > 0) {
      filters.add({'key': 'unread', 'label': 'Unread ($unreadCount)', 'icon': Iconsax.notification_circle});
    }

    // Check which notification types exist in the data
    final hasShared = notifications.any((n) => n.type == NotificationType.checklistShared || n.type == NotificationType.shared);
    final hasMentions = notifications.any((n) => n.type == NotificationType.mention);
    final hasReminders = notifications.any((n) => n.type == NotificationType.reminder);

    if (hasMentions) {
      filters.add({'key': 'mentions', 'label': 'Mentions', 'icon': Iconsax.message});
    }
    if (hasShared) {
      filters.add({'key': 'shared', 'label': 'Shared', 'icon': Iconsax.share});
    }
    if (hasReminders) {
      filters.add({'key': 'reminders', 'label': 'Reminders', 'icon': Iconsax.timer_1});
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected = _selectedFilter == filter['key'];
          return Padding(
            padding: EdgeInsets.only(right: r.w(10)),
            child: GestureDetector(
              onTap: () => setState(() => _selectedFilter = filter['key'] as String),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(horizontal: r.w(14), vertical: r.h(10)),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(
                          colors: [AppColors.primaryDark, AppColors.primary],
                        )
                      : null,
                  color: isSelected
                      ? null
                      : (isDark ? const Color(0xFF1E293B) : Colors.white),
                  borderRadius: BorderRadius.circular(r.r(12)),
                  border: isSelected
                      ? null
                      : Border.all(
                          color: isDark
                              ? Colors.white.withAlpha(15)
                              : AppColors.primary.withAlpha(20),
                        ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withAlpha(40),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    Icon(
                      filter['icon'] as IconData,
                      size: r.w(16),
                      color: isSelected
                          ? Colors.white
                          : (isDark
                              ? AppColors.darkTextMuted
                              : AppColors.primary),
                    ),
                    SizedBox(width: r.w(6)),
                    Text(
                      filter['label'] as String,
                      style: TextStyle(
                        fontSize: r.sp(13),
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark, Responsive r) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: r.w(80),
            height: r.w(80),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withAlpha(30),
                  AppColors.primaryLight.withAlpha(20),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Iconsax.notification_status,
              size: r.w(40),
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: r.h(20)),
          Text(
            'No notifications',
            style: TextStyle(
              fontSize: r.sp(18),
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
          SizedBox(height: r.h(8)),
          Text(
            'You\'re all caught up!',
            style: TextStyle(
              fontSize: r.sp(14),
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            ),
          ),
        ],
      ),
    );
  }

  SliverList _buildNotificationsList(
    List<NotificationEntity> notifications,
    bool isDark,
    Responsive r,
    NotificationProvider provider,
  ) {
    final grouped = _groupNotificationsByDate(notifications);

    final List<Widget> items = [];
    for (final entry in grouped.entries) {
      // Date header
      items.add(_buildDateHeader(entry.key, isDark, r));
      // Notifications
      for (final notification in entry.value) {
        items.add(
          Padding(
            padding: EdgeInsets.only(bottom: r.h(12)),
            child: _buildNotificationCard(notification, isDark, r, provider),
          ),
        );
      }
      items.add(SizedBox(height: r.h(8)));
    }

    return SliverList(
      delegate: SliverChildListDelegate(items),
    );
  }

  Map<String, List<NotificationEntity>> _groupNotificationsByDate(
    List<NotificationEntity> notifications,
  ) {
    final grouped = <String, List<NotificationEntity>>{};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    for (final notification in notifications) {
      final notificationDate = DateTime(
        notification.createdAt.year,
        notification.createdAt.month,
        notification.createdAt.day,
      );

      String key;
      if (notificationDate == today) {
        key = 'Today';
      } else if (notificationDate == yesterday) {
        key = 'Yesterday';
      } else {
        key = 'Earlier';
      }

      grouped.putIfAbsent(key, () => []);
      grouped[key]!.add(notification);
    }

    return grouped;
  }

  Widget _buildDateHeader(String date, bool isDark, Responsive r) {
    return Padding(
      padding: EdgeInsets.only(top: r.h(8), bottom: r.h(12)),
      child: Row(
        children: [
          Container(
            width: r.w(4),
            height: r.h(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.primary, AppColors.primaryLight],
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(width: r.w(10)),
          Text(
            date.toUpperCase(),
            style: TextStyle(
              fontSize: r.sp(12),
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            ),
          ),
        ],
      ),
    );
  }

  void _showNotificationDetail(
    NotificationEntity notification,
    bool isDark,
    Responsive r,
    NotificationProvider provider,
  ) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: r.w(24), vertical: r.h(40)),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: r.w(400),
          ),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(r.r(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(40),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: EdgeInsets.all(r.w(20)),
                child: Row(
                  children: [
                    _buildNotificationIcon(notification.type, isDark, r),
                    SizedBox(width: r.w(14)),
                    Expanded(
                      child: Text(
                        notification.formattedDateTime,
                        style: TextStyle(
                          fontSize: r.sp(13),
                          color: isDark ? AppColors.darkTextMuted : AppColors.gray400,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: EdgeInsets.all(r.w(6)),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withAlpha(10) : Colors.grey.withAlpha(20),
                          borderRadius: BorderRadius.circular(r.r(8)),
                        ),
                        child: Icon(
                          Iconsax.close_square,
                          size: r.w(20),
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Content
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(r.w(20), 0, r.w(20), r.w(20)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        notification.title,
                        style: TextStyle(
                          fontSize: r.sp(17),
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      ),
                      SizedBox(height: r.h(12)),
                      // Message
                      Text(
                        notification.message,
                        style: TextStyle(
                          fontSize: r.sp(14),
                          height: 1.5,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                      if (notification.tag != null) ...[
                        SizedBox(height: r.h(16)),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: r.w(10),
                            vertical: r.h(5),
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.primary.withAlpha(20)
                                : AppColors.primary.withAlpha(15),
                            borderRadius: BorderRadius.circular(r.r(6)),
                          ),
                          child: Text(
                            notification.tag!,
                            style: TextStyle(
                              fontSize: r.sp(12),
                              fontWeight: FontWeight.w500,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                      SizedBox(height: r.h(20)),
                      // Action buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: isDark ? Colors.white70 : AppColors.lightTextSecondary,
                                side: BorderSide(
                                  color: isDark ? Colors.white24 : Colors.grey.shade300,
                                ),
                                padding: EdgeInsets.symmetric(vertical: r.h(12)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(r.r(10)),
                                ),
                              ),
                              child: Text(
                                'Close',
                                style: TextStyle(
                                  fontSize: r.sp(14),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
    NotificationEntity notification,
    bool isDark,
    Responsive r,
    NotificationProvider provider,
  ) {
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: r.w(20)),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.error.withAlpha(200), AppColors.error],
          ),
          borderRadius: BorderRadius.circular(r.r(16)),
        ),
        child: Icon(
          Iconsax.trash,
          color: Colors.white,
          size: r.w(24),
        ),
      ),
      onDismissed: (_) {
        provider.deleteNotification(notification.id);
        _showToast('Notification deleted');
      },
      child: GestureDetector(
        onTap: () {
          // Mark as read using API
          if (!notification.isRead) {
            provider.markAsRead(notification.id);
          }
          // Show detail popup
          _showNotificationDetail(notification, isDark, r, provider);
        },
        child: Container(
          decoration: BoxDecoration(
            // Unread: subtle primary tint background, Read: normal background
            color: notification.isRead
                ? (isDark ? const Color(0xFF1E293B) : Colors.white)
                : (isDark
                    ? AppColors.primary.withAlpha(15)
                    : AppColors.primary.withAlpha(8)),
            borderRadius: BorderRadius.circular(r.r(16)),
            border: Border.all(
              // Unread: primary border, Read: subtle border
              color: notification.isRead
                  ? (isDark ? Colors.white.withAlpha(10) : AppColors.primary.withAlpha(10))
                  : (isDark ? AppColors.primary.withAlpha(40) : AppColors.primary.withAlpha(30)),
              width: notification.isRead ? 1 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                // Unread: stronger shadow with primary color
                color: notification.isRead
                    ? (isDark ? Colors.black.withAlpha(30) : AppColors.primary.withAlpha(8))
                    : (isDark ? AppColors.primary.withAlpha(30) : AppColors.primary.withAlpha(20)),
                blurRadius: notification.isRead ? 12 : 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(r.w(16)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildNotificationIcon(notification.type, isDark, r),
                    SizedBox(width: r.w(14)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            notification.title,
                            style: TextStyle(
                              fontSize: r.sp(15),
                              fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.w600,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                          SizedBox(height: r.h(4)),
                          Text(
                            notification.message,
                            style: TextStyle(
                              fontSize: r.sp(13),
                              color: isDark
                                  ? AppColors.darkTextMuted
                                  : AppColors.lightTextMuted,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: r.h(10)),
                          Row(
                            children: [
                              Icon(
                                Iconsax.clock,
                                size: r.w(14),
                                color: isDark
                                    ? AppColors.darkTextMuted
                                    : AppColors.gray400,
                              ),
                              SizedBox(width: r.w(4)),
                              Text(
                                notification.formattedDateTime,
                                style: TextStyle(
                                  fontSize: r.sp(12),
                                  color: isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.gray400,
                                ),
                              ),
                              if (notification.tag != null) ...[
                                SizedBox(width: r.w(12)),
                                Flexible(
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: r.w(8),
                                      vertical: r.h(3),
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.primary.withAlpha(20)
                                          : AppColors.primary.withAlpha(15),
                                      borderRadius: BorderRadius.circular(r.r(8)),
                                    ),
                                    child: Text(
                                      notification.tag!,
                                      style: TextStyle(
                                        fontSize: r.sp(11),
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.primary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (!notification.isRead)
                      Container(
                        width: r.w(10),
                        height: r.w(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryLight],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withAlpha(50),
                              blurRadius: 6,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationIcon(NotificationType type, bool isDark, Responsive r) {
    IconData icon;
    List<Color> gradientColors;

    switch (type) {
      case NotificationType.taskCompleted:
        icon = Iconsax.tick_circle;
        gradientColors = [AppColors.success, const Color(0xFF34D399)];
        break;
      case NotificationType.checklistCompleted:
        icon = Iconsax.tick_square;
        gradientColors = [AppColors.success, const Color(0xFF34D399)];
        break;
      case NotificationType.checklistShared:
      case NotificationType.shared:
        icon = Iconsax.share;
        gradientColors = [AppColors.olive, AppColors.oliveLight];
        break;
      case NotificationType.collaboratorAdded:
        icon = Iconsax.user_add;
        gradientColors = [AppColors.info, const Color(0xFF60A5FA)];
        break;
      case NotificationType.collaboratorRemoved:
        icon = Iconsax.user_remove;
        gradientColors = [AppColors.terracotta, AppColors.terracottaLight];
        break;
      case NotificationType.reminder:
        icon = Iconsax.notification;
        gradientColors = [AppColors.primary, AppColors.primaryLight];
        break;
      case NotificationType.complete:
        icon = Iconsax.tick_circle;
        gradientColors = [AppColors.success, const Color(0xFF34D399)];
        break;
      case NotificationType.mention:
        icon = Iconsax.message;
        gradientColors = [AppColors.terracotta, AppColors.terracottaLight];
        break;
      case NotificationType.comment:
        icon = Iconsax.message_text;
        gradientColors = [AppColors.secondary, AppColors.secondaryLight];
        break;
      case NotificationType.update:
        icon = Iconsax.edit;
        gradientColors = [AppColors.info, const Color(0xFF60A5FA)];
        break;
      case NotificationType.deadline:
        icon = Iconsax.timer_1;
        gradientColors = [AppColors.error, const Color(0xFFF87171)];
        break;
    }

    return Container(
      width: r.w(48),
      height: r.w(48),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            gradientColors[0].withAlpha(isDark ? 30 : 25),
            gradientColors[1].withAlpha(isDark ? 20 : 15),
          ],
        ),
        borderRadius: BorderRadius.circular(r.r(14)),
        border: Border.all(
          color: gradientColors[0].withAlpha(isDark ? 40 : 30),
          width: 1,
        ),
      ),
      child: Icon(
        icon,
        color: gradientColors[0],
        size: r.w(24),
      ),
    );
  }
}
