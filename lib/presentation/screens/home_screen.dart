import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/permission_service.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/checklist_entity.dart';
import '../providers/auth_provider.dart';
import '../providers/checklist_provider.dart';
import '../providers/notification_provider.dart';
import '../widgets/common/bottom_nav_bar.dart';

class HomeScreen extends StatefulWidget {
  final bool showBottomNav;
  final void Function(int)? onSwitchTab;
  /// When true, shows "All Checklists" with filters. When false, shows only in-progress.
  final bool isChecklistsMode;

  const HomeScreen({
    super.key,
    this.showBottomNav = true,
    this.onSwitchTab,
    this.isChecklistsMode = false,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  int _currentNavIndex = 0;
  final _searchController = TextEditingController();
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  // current status filter; null = all
  // Default is set in initState based on mode
  ChecklistStatus? _statusFilter;

  late AnimationController _orbController;
  late AnimationController _gradientController;

  @override
  void initState() {
    super.initState();

    // In home mode, only show in-progress. In checklists mode, show all by default.
    _statusFilter = widget.isChecklistsMode ? null : ChecklistStatus.inProgress;

    // Fetch ALL checklists and notifications once
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChecklistProvider>().fetchChecklists();
      final notificationProvider = context.read<NotificationProvider>();
      notificationProvider.fetchNotifications();
      notificationProvider.fetchUnreadCount();
    });

    // Slow, subtle orb animation (10s cycle)
    _orbController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat(reverse: true);

    // Smooth gradient shift animation (6s cycle)
    _gradientController = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _orbController.dispose();
    _gradientController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<ChecklistEntity> _getFilteredChecklists(ChecklistProvider provider) {
    var filtered = provider.checklists;

    // Apply status filter based on actual task completion status
    if (_statusFilter != null) {
      filtered = filtered.where((c) {
        switch (_statusFilter!) {
          case ChecklistStatus.completed:
            // Show checklists where all tasks are done
            return c.isCompleted;
          case ChecklistStatus.inProgress:
            // Show checklists where at least one task is completed but not all
            return !c.isCompleted && c.completedTasks > 0;
          case ChecklistStatus.shared:
            // Show shared checklists
            return c.isShared;
        }
      }).toList();
    }

    // Apply search filter
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      filtered =
          filtered.where((c) => c.title.toLowerCase().contains(query)).toList();
    }

    return filtered;
  }

  void _onNavTap(int index) {
    if (index == _currentNavIndex) return;
    setState(() => _currentNavIndex = index);

    switch (index) {
      case 1:
        Navigator.of(context).pushNamed('/templates');
        break;
      case 2:
        Navigator.of(context).pushNamed('/create');
        break;
      case 3:
        // Checklists - stay on home (already showing checklists)
        break;
      case 4:
        Navigator.of(context).pushNamed('/profile');
        break;
    }
  }

  void _onFilterChanged(ChecklistStatus? status) {
    // Just update state - filtering is done locally for instant UI
    setState(() {
      _statusFilter = status;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final r = context.responsive;
    final user = context.watch<AuthProvider>().user;
    final userName = user?.name ?? 'User';
    final notificationCount = context.watch<NotificationProvider>().unreadCount;
    final checklistProvider = context.watch<ChecklistProvider>();
    final filteredChecklists = _getFilteredChecklists(checklistProvider);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      drawer: _buildDrawer(isDark, r, user),
      body: RefreshIndicator(
        onRefresh: () => checklistProvider.fetchChecklists(),
        color: AppColors.primary,
        child: CustomScrollView(
          slivers: [
            // Header - different based on mode
            SliverToBoxAdapter(
              child: widget.isChecklistsMode
                  ? _buildChecklistsHeader(isDark, r)
                  : _buildGradientHeader(isDark, r, userName, notificationCount),
            ),
            // Content
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: r.horizontalPadding),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  SizedBox(height: r.h(widget.isChecklistsMode ? 16 : 20)),
                  // Search Bar
                  _buildSearchBar(isDark, r),
                  SizedBox(height: r.h(widget.isChecklistsMode ? 16 : 24)),
                  // Section Header (filter chips only in checklists mode)
                  if (widget.isChecklistsMode) _buildFilterChips(isDark, r),
                  if (widget.isChecklistsMode) SizedBox(height: r.h(16)),
                  // Section title for home mode only
                  if (!widget.isChecklistsMode) _buildSectionHeader(isDark, r),
                  if (!widget.isChecklistsMode) SizedBox(height: r.h(16)),
                  SizedBox(height: r.h(16)),
                  // Checklist Cards
                  if (checklistProvider.isLoading && checklistProvider.checklists.isEmpty)
                    _buildSkeletonLoading(isDark, r)
                  else if (filteredChecklists.isEmpty)
                    _buildEmptyState(isDark, r)
                  else
                    ...filteredChecklists.map((checklist) => Padding(
                          padding: EdgeInsets.only(bottom: r.h(12)),
                          child: _buildChecklistCard(checklist, isDark, r),
                        )),
                  SizedBox(height: r.h(100)),
                ]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.showBottomNav
          ? BottomNavBar(
              currentIndex: _currentNavIndex,
              onTap: _onNavTap,
            )
          : null,
    );
  }

  Widget _buildGradientHeader(bool isDark, Responsive r, String userName, int notificationCount) {
    return AnimatedBuilder(
      animation: Listenable.merge([_gradientController, _orbController]),
      builder: (context, child) {
        final gv = _gradientController.value;
        final ov = _orbController.value;

        // Animate gradient alignment for a smooth shifting effect
        final beginX = -1.0 + (gv * 0.6);
        final beginY = -1.0 + (math.sin(gv * math.pi) * 0.4);
        final endX = 1.0 - (gv * 0.4);
        final endY = 1.0 - (math.cos(gv * math.pi) * 0.3);

        return Container(
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(beginX, beginY),
              end: Alignment(endX, endY),
              colors: isDark
                  ? [
                      AppColors.darkCream,
                      AppColors.primaryDark.withAlpha(70 + (gv * 30).toInt()),
                      AppColors.primary.withAlpha(35 + (gv * 20).toInt()),
                      AppColors.darkCream,
                    ]
                  : [
                      AppColors.lightCard,
                      AppColors.primaryLight.withAlpha(45 + (gv * 25).toInt()),
                      AppColors.primary.withAlpha(30 + (gv * 20).toInt()),
                      AppColors.lightCard,
                    ],
            ),
          ),
          child: Stack(
            children: [
              // Animated orbs layer — isolated in RepaintBoundary
              RepaintBoundary(
                child: SizedBox(
                  width: double.infinity,
                  height: 120,
                  child: Stack(
                    children: [
                      // Large soft orb — top right (enhanced movement)
                      Positioned(
                        top: -30 + (ov * 15),
                        right: -20 + (math.sin(ov * math.pi) * 12),
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: isDark
                                  ? [
                                      AppColors.primary.withAlpha(40 + (ov * 15).toInt()),
                                      AppColors.primary.withAlpha(10),
                                      Colors.transparent,
                                    ]
                                  : [
                                      AppColors.primary.withAlpha(45 + (ov * 15).toInt()),
                                      AppColors.primaryLight.withAlpha(18),
                                      Colors.transparent,
                                    ],
                            ),
                          ),
                        ),
                      ),
                      // Small orb — bottom left (enhanced movement)
                      Positioned(
                        bottom: -10 + (math.cos(ov * math.pi) * 10),
                        left: -30 + (ov * 15),
                        child: Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: isDark
                                  ? [
                                      AppColors.primaryDark.withAlpha(35 + (ov * 10).toInt()),
                                      Colors.transparent,
                                    ]
                                  : [
                                      AppColors.primaryDark.withAlpha(30 + (ov * 10).toInt()),
                                      Colors.transparent,
                                    ],
                            ),
                          ),
                        ),
                      ),
                      // Third orb — center, moves opposite direction
                      Positioned(
                        top: 30 + (math.sin(ov * math.pi * 1.5) * 10),
                        left: 60 + (math.cos(ov * math.pi) * 14),
                        child: Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: isDark
                                  ? [
                                      AppColors.primaryLight.withAlpha(20 + (ov * 10).toInt()),
                                      Colors.transparent,
                                    ]
                                  : [
                                      AppColors.primary.withAlpha(20 + (ov * 10).toInt()),
                                      Colors.transparent,
                                    ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Content on top - positioned to fill and align bottom
              Positioned.fill(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      r.horizontalPadding,
                      0,
                      r.horizontalPadding,
                      r.h(8),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // Hamburger menu and Greeting
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                // Hamburger menu button
                                GestureDetector(
                                  onTap: () => _scaffoldKey.currentState?.openDrawer(),
                                  child: Container(
                                    width: r.w(40),
                                    height: r.w(40),
                                    margin: EdgeInsets.only(right: r.w(12)),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? Colors.white.withAlpha(15)
                                          : Colors.white.withAlpha(180),
                                      borderRadius: BorderRadius.circular(r.r(12)),
                                      border: Border.all(
                                        color: isDark
                                            ? Colors.white.withAlpha(20)
                                            : Colors.white.withAlpha(200),
                                        width: 1,
                                      ),
                                    ),
                                    child: Icon(
                                      Iconsax.menu_1,
                                      color: isDark ? Colors.white : AppColors.primary,
                                      size: r.w(20),
                                    ),
                                  ),
                                ),
                                // Greeting and subtitle
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Hello, $userName! 👋',
                                      style: TextStyle(
                                        fontSize: r.sp(18),
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? AppColors.darkTextPrimary
                                            : AppColors.lightTextPrimary,
                                      ),
                                    ),
                                    SizedBox(height: r.h(2)),
                                    Text(
                                      "Let's get things done today",
                                      style: TextStyle(
                                        fontSize: r.sp(13),
                                        color: isDark
                                            ? AppColors.darkTextMuted
                                            : AppColors.lightTextMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            // Notification button
                            _buildNotificationButton(
                              isDark: isDark,
                              r: r,
                              badge: notificationCount > 0 ? notificationCount : null,
                              onTap: () =>
                                  Navigator.of(context).pushNamed('/notifications'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Simple header for Checklists mode - matches Home screen gradient style
  Widget _buildChecklistsHeader(bool isDark, Responsive r) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + r.h(16),
        left: r.horizontalPadding,
        right: r.horizontalPadding,
        bottom: r.h(16),
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(-1.0, -1.0),
          end: const Alignment(1.0, 1.0),
          colors: isDark
              ? [
                  AppColors.darkCream,
                  AppColors.primaryDark.withAlpha(70),
                  AppColors.primary.withAlpha(35),
                  AppColors.darkCream,
                ]
              : [
                  AppColors.lightCard,
                  AppColors.primaryLight.withAlpha(45),
                  AppColors.primary.withAlpha(30),
                  AppColors.lightCard,
                ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'All Checklists',
            style: TextStyle(
              fontSize: r.sp(18),
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          ),
          SizedBox(height: r.h(2)),
          Text(
            'Manage your tasks',
            style: TextStyle(
              fontSize: r.sp(13),
              color: isDark
                  ? AppColors.darkTextMuted
                  : AppColors.lightTextMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationButton({
    required bool isDark,
    required Responsive r,
    int? badge,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: r.w(40),
        height: r.w(40),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withAlpha(15)
              : Colors.white.withAlpha(180),
          borderRadius: BorderRadius.circular(r.r(12)),
          border: Border.all(
            color: isDark
                ? Colors.white.withAlpha(20)
                : Colors.white.withAlpha(200),
            width: 1,
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Icon(
              Iconsax.notification,
              color: isDark ? Colors.white : AppColors.primary,
              size: r.w(20),
            ),
            if (badge != null)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  constraints: BoxConstraints(
                    minWidth: r.w(18),
                    minHeight: r.w(18),
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFEF4444), Color(0xFFF87171)],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark ? AppColors.darkCream : AppColors.lightCard,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      badge > 99 ? '99+' : '$badge',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: r.sp(10),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(bool isDark, Responsive r, dynamic user) {
    final authProvider = context.read<AuthProvider>();
    final userName = user?.name ?? 'User';
    final userEmail = user?.email ?? '';
    final initials = user?.initials ?? 'U';
    final userRole = authProvider.userRole ?? 'Member';

    return Drawer(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      child: SafeArea(
        child: Column(
          children: [
            // Header with user info
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(r.w(20)),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryDark,
                    AppColors.primary,
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Avatar
                  Container(
                    width: r.w(70),
                    height: r.w(70),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(30),
                      borderRadius: BorderRadius.circular(r.r(20)),
                      border: Border.all(
                        color: Colors.white.withAlpha(50),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        initials,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: r.sp(28),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: r.h(16)),
                  // Name
                  Text(
                    userName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: r.sp(18),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: r.h(4)),
                  // Email
                  Text(
                    userEmail,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withAlpha(180),
                      fontSize: r.sp(13),
                    ),
                  ),
                  SizedBox(height: r.h(8)),
                  // Role badge
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: r.w(10),
                      vertical: r.h(4),
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(30),
                      borderRadius: BorderRadius.circular(r.r(12)),
                    ),
                    child: Text(
                      userRole.replaceAll('_', ' ').toUpperCase(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: r.sp(10),
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: r.h(8)),
            // Menu items
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: r.w(12)),
                children: [
                  // Organization section heading
                  Padding(
                    padding: EdgeInsets.only(
                      left: r.w(16),
                      right: r.w(16),
                      bottom: r.h(12),
                    ),
                    child: Text(
                      'ORGANIZATION',
                      style: TextStyle(
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        fontSize: r.sp(11),
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  // Organization switch section
                  _buildOrganizationSwitchItem(
                    isDark: isDark,
                    r: r,
                    authProvider: authProvider,
                    onTap: () => _showOrganizationSwitcher(context, isDark, r),
                  ),
                ],
              ),
            ),
            // Logout button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: r.w(16), vertical: r.h(12)),
              child: GestureDetector(
                onTap: () => _showLogoutDialog(context, isDark, r),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: r.h(14)),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.error.withAlpha(15),
                        AppColors.error.withAlpha(25),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(r.r(14)),
                    border: Border.all(
                      color: AppColors.error.withAlpha(40),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Iconsax.logout,
                        color: AppColors.error,
                        size: r.w(20),
                      ),
                      SizedBox(width: r.w(10)),
                      Text(
                        'Log Out',
                        style: TextStyle(
                          fontSize: r.sp(15),
                          fontWeight: FontWeight.w600,
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Bottom safe area padding
            SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
          ],
        ),
      ),
    );
  }

  Widget _buildOrganizationSwitchItem({
    required bool isDark,
    required Responsive r,
    required AuthProvider authProvider,
    required VoidCallback onTap,
  }) {
    final orgCount = authProvider.allMemberships.length;
    final currentOrgName = authProvider.currentOrganizationName ?? 'Organization';
    final hasMultipleOrgs = orgCount > 1;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: r.w(12)),
        padding: EdgeInsets.all(r.w(14)),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.primary.withAlpha(15)
              : AppColors.primary.withAlpha(10),
          borderRadius: BorderRadius.circular(r.r(14)),
          border: Border.all(
            color: isDark
                ? AppColors.primary.withAlpha(30)
                : AppColors.primary.withAlpha(20),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Organization avatar
            Container(
              width: r.w(42),
              height: r.w(42),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryDark, AppColors.primary],
                ),
                borderRadius: BorderRadius.circular(r.r(12)),
              ),
              child: Center(
                child: Text(
                  currentOrgName.isNotEmpty ? currentOrgName[0].toUpperCase() : 'O',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: r.sp(18),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            SizedBox(width: r.w(12)),
            // Organization info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    currentOrgName,
                    style: TextStyle(
                      fontSize: r.sp(14),
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: r.h(2)),
                  Text(
                    hasMultipleOrgs
                        ? '$orgCount organizations'
                        : '1 organization',
                    style: TextStyle(
                      fontSize: r.sp(12),
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            // Switch indicator
            if (hasMultipleOrgs)
              Container(
                padding: EdgeInsets.all(r.w(8)),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withAlpha(10)
                      : AppColors.primary.withAlpha(15),
                  borderRadius: BorderRadius.circular(r.r(10)),
                ),
                child: Icon(
                  Iconsax.arrow_swap_horizontal,
                  color: AppColors.primary,
                  size: r.w(18),
                ),
              )
            else
              Icon(
                Iconsax.arrow_right_3,
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                size: r.w(18),
              ),
          ],
        ),
      ),
    );
  }

  void _showOrganizationSwitcher(BuildContext context, bool isDark, Responsive r) {
    final authProvider = context.read<AuthProvider>();
    final allMemberships = authProvider.allMemberships;
    final currentOrgId = authProvider.currentOrganizationId;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.6,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(r.r(24))),
        ),
        padding: EdgeInsets.all(r.w(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: r.w(40),
                height: r.h(4),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  borderRadius: BorderRadius.circular(r.r(2)),
                ),
              ),
            ),
            SizedBox(height: r.h(20)),
            Text(
              'Switch Organization',
              style: TextStyle(
                fontSize: r.sp(18),
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
            SizedBox(height: r.h(8)),
            Text(
              'Select an organization to switch to',
              style: TextStyle(
                fontSize: r.sp(13),
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
              ),
            ),
            SizedBox(height: r.h(20)),
            // All organizations list
            if (allMemberships.isNotEmpty)
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: allMemberships.length,
                  separatorBuilder: (_, __) => SizedBox(height: r.h(12)),
                  itemBuilder: (_, index) {
                    final membership = allMemberships[index];
                    final org = membership['organization'] as Map<String, dynamic>?;
                    final orgId = org?['_id']?.toString() ?? '';
                    final orgName = org?['name']?.toString() ?? 'Unknown';
                    final isCurrent = orgId == currentOrgId;

                    return _buildOrganizationTile(
                      context: ctx,
                      isDark: isDark,
                      r: r,
                      name: orgName,
                      orgId: orgId,
                      role: membership['role']?.toString(),
                      isCurrent: isCurrent,
                      onTap: () async {
                        if (isCurrent) {
                          Navigator.pop(ctx);
                          return;
                        }
                        // Switch organization
                        Navigator.pop(ctx);
                        final success = await authProvider.switchOrganization(orgId);
                        if (success && mounted) {
                          // Refresh all organization-specific data
                          context.read<ChecklistProvider>().fetchChecklists();
                          final notificationProvider = context.read<NotificationProvider>();
                          notificationProvider.fetchNotifications();
                          notificationProvider.fetchUnreadCount();
                          // Force UI rebuild
                          setState(() {});
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Switched to $orgName'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
              )
            else
              // Fallback if no memberships loaded
              _buildOrganizationTile(
                context: ctx,
                isDark: isDark,
                r: r,
                name: authProvider.currentOrganizationName ?? 'Unknown',
                orgId: authProvider.currentOrganizationId ?? '',
                isCurrent: true,
                onTap: () => Navigator.pop(ctx),
              ),
            // Create organization button - hide for Member and Viewer roles
            if (!authProvider.isMemberRole && !authProvider.isViewerRole) ...[
              SizedBox(height: r.h(16)),
              GestureDetector(
                onTap: () {
                  Navigator.pop(ctx);
                  _showCreateOrganizationDialog(context, isDark, r);
                },
                child: Container(
                  padding: EdgeInsets.all(r.w(14)),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkBackground
                        : AppColors.lightBackground,
                    borderRadius: BorderRadius.circular(r.r(12)),
                    border: Border.all(
                      color: AppColors.primary.withAlpha(40),
                      width: 1,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: r.w(44),
                        height: r.w(44),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(15),
                          borderRadius: BorderRadius.circular(r.r(12)),
                          border: Border.all(
                            color: AppColors.primary.withAlpha(30),
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          Iconsax.add,
                          color: AppColors.primary,
                          size: r.w(22),
                        ),
                      ),
                      SizedBox(width: r.w(14)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Create Organization',
                              style: TextStyle(
                                fontSize: r.sp(15),
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                            Text(
                              'Start a new workspace',
                              style: TextStyle(
                                fontSize: r.sp(12),
                                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Iconsax.arrow_right_3,
                        color: AppColors.primary,
                        size: r.w(20),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            SizedBox(height: r.h(20)),
          ],
        ),
      ),
    );
  }

  void _showCreateOrganizationDialog(BuildContext context, bool isDark, Responsive r) {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    bool isLoading = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.vertical(top: Radius.circular(r.r(24))),
            ),
            padding: EdgeInsets.all(r.w(20)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: r.w(40),
                    height: r.h(4),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      borderRadius: BorderRadius.circular(r.r(2)),
                    ),
                  ),
                ),
                SizedBox(height: r.h(20)),
                Text(
                  'Create Organization',
                  style: TextStyle(
                    fontSize: r.sp(18),
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
                SizedBox(height: r.h(8)),
                Text(
                  'Start a new workspace for your team',
                  style: TextStyle(
                    fontSize: r.sp(13),
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                  ),
                ),
                SizedBox(height: r.h(24)),
                // Name field
                Text(
                  'Organization Name',
                  style: TextStyle(
                    fontSize: r.sp(13),
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
                SizedBox(height: r.h(8)),
                TextField(
                  controller: nameController,
                  style: TextStyle(
                    fontSize: r.sp(14),
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'e.g., My Company',
                    hintStyle: TextStyle(
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                    filled: true,
                    fillColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(r.r(12)),
                      borderSide: BorderSide(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(r.r(12)),
                      borderSide: BorderSide(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(r.r(12)),
                      borderSide: const BorderSide(color: AppColors.primary, width: 2),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: r.w(16),
                      vertical: r.h(14),
                    ),
                  ),
                ),
                SizedBox(height: r.h(16)),
                // Description field (optional)
                Text(
                  'Description (optional)',
                  style: TextStyle(
                    fontSize: r.sp(13),
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
                SizedBox(height: r.h(8)),
                TextField(
                  controller: descController,
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: r.sp(14),
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Brief description of your organization',
                    hintStyle: TextStyle(
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                    filled: true,
                    fillColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(r.r(12)),
                      borderSide: BorderSide(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(r.r(12)),
                      borderSide: BorderSide(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(r.r(12)),
                      borderSide: const BorderSide(color: AppColors.primary, width: 2),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: r.w(16),
                      vertical: r.h(14),
                    ),
                  ),
                ),
                SizedBox(height: r.h(24)),
                // Create button
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: isLoading
                        ? null
                        : () async {
                            final name = nameController.text.trim();
                            if (name.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please enter organization name'),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                              return;
                            }

                            setDialogState(() => isLoading = true);

                            final authProvider = context.read<AuthProvider>();
                            final result = await authProvider.createOrganization(
                              name: name,
                              description: descController.text.trim(),
                            );

                            setDialogState(() => isLoading = false);

                            if (result != null && mounted) {
                              Navigator.pop(ctx);
                              final orgName = result['organization']?['name'] ?? name;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('$orgName created successfully!'),
                                  backgroundColor: AppColors.success,
                                ),
                              );
                            } else if (authProvider.error != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(authProvider.error!),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                            }
                          },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: r.h(16)),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primaryDark, AppColors.primary],
                        ),
                        borderRadius: BorderRadius.circular(r.r(12)),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withAlpha(40),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: isLoading
                            ? SizedBox(
                                width: r.w(20),
                                height: r.w(20),
                                child: const CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                'Create Organization',
                                style: TextStyle(
                                  fontSize: r.sp(15),
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: r.h(16)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showChecklistMenu(
    BuildContext context,
    ChecklistEntity checklist,
    bool isDark,
    Responsive r,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(r.r(24))),
        ),
        padding: EdgeInsets.all(r.w(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: r.w(40),
              height: r.h(4),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                borderRadius: BorderRadius.circular(r.r(2)),
              ),
            ),
            SizedBox(height: r.h(20)),
            // Checklist title
            Text(
              checklist.title,
              style: TextStyle(
                fontSize: r.sp(16),
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: r.h(20)),
            // Edit option
            _buildMenuOption(
              icon: Iconsax.edit_2,
              title: 'Edit Checklist',
              isDark: isDark,
              r: r,
              onTap: () {
                Navigator.pop(ctx);
                _showEditChecklistModal(context, checklist, isDark, r);
              },
            ),
            SizedBox(height: r.h(12)),
            // Delete option
            _buildMenuOption(
              icon: Iconsax.trash,
              title: 'Delete Checklist',
              isDark: isDark,
              r: r,
              isDestructive: true,
              onTap: () {
                Navigator.pop(ctx);
                _showDeleteConfirmation(context, checklist, isDark, r);
              },
            ),
            SizedBox(height: r.h(16) + MediaQuery.of(ctx).padding.bottom),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuOption({
    required IconData icon,
    required String title,
    required bool isDark,
    required Responsive r,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive
        ? AppColors.error
        : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(r.w(14)),
        decoration: BoxDecoration(
          color: isDestructive
              ? AppColors.error.withAlpha(10)
              : (isDark ? AppColors.darkBackground : AppColors.lightBackground),
          borderRadius: BorderRadius.circular(r.r(12)),
          border: Border.all(
            color: isDestructive
                ? AppColors.error.withAlpha(30)
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: r.w(42),
              height: r.w(42),
              decoration: BoxDecoration(
                color: isDestructive
                    ? AppColors.error.withAlpha(15)
                    : AppColors.primary.withAlpha(15),
                borderRadius: BorderRadius.circular(r.r(10)),
              ),
              child: Icon(
                icon,
                color: isDestructive ? AppColors.error : AppColors.primary,
                size: r.w(20),
              ),
            ),
            SizedBox(width: r.w(14)),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: r.sp(15),
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
            Icon(
              Iconsax.arrow_right_3,
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
              size: r.w(18),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    ChecklistEntity checklist,
    bool isDark,
    Responsive r,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(r.r(16)),
        ),
        title: Text(
          'Delete Checklist',
          style: TextStyle(
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "${checklist.title}"? This action cannot be undone.',
          style: TextStyle(
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final checklistProvider = context.read<ChecklistProvider>();
              try {
                await checklistProvider.deleteChecklist(checklist.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Checklist deleted'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Failed to delete checklist'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditChecklistModal(
    BuildContext context,
    ChecklistEntity checklist,
    bool isDark,
    Responsive r,
  ) {
    final titleController = TextEditingController(text: checklist.title);
    final descController = TextEditingController(text: checklist.description ?? '');
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.vertical(top: Radius.circular(r.r(24))),
            ),
            padding: EdgeInsets.all(r.w(20)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: r.w(40),
                    height: r.h(4),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      borderRadius: BorderRadius.circular(r.r(2)),
                    ),
                  ),
                ),
                SizedBox(height: r.h(20)),
                Text(
                  'Edit Checklist',
                  style: TextStyle(
                    fontSize: r.sp(18),
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
                SizedBox(height: r.h(20)),
                TextField(
                  controller: titleController,
                  style: TextStyle(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Title',
                    labelStyle: TextStyle(
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                    filled: true,
                    fillColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(r.r(12)),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                SizedBox(height: r.h(16)),
                TextField(
                  controller: descController,
                  maxLines: 3,
                  style: TextStyle(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Description',
                    labelStyle: TextStyle(
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                    filled: true,
                    fillColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(r.r(12)),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                SizedBox(height: r.h(24)),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : () async {
                      setModalState(() => isSaving = true);

                      try {
                        final checklistProvider = this.context.read<ChecklistProvider>();
                        await checklistProvider.updateChecklist(
                          checklistId: checklist.id,
                          name: titleController.text,
                          description: descController.text.isEmpty ? null : descController.text,
                        );

                        if (mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            const SnackBar(
                              content: Text('Checklist updated'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      } catch (e) {
                        setModalState(() => isSaving = false);
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            const SnackBar(
                              content: Text('Failed to update checklist'),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: EdgeInsets.symmetric(vertical: r.h(16)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(r.r(12)),
                      ),
                    ),
                    child: isSaving
                        ? SizedBox(
                            width: r.w(20),
                            height: r.w(20),
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Save Changes',
                            style: TextStyle(
                              fontSize: r.sp(15),
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                SizedBox(height: r.h(16) + MediaQuery.of(ctx).padding.bottom),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrganizationTile({
    required BuildContext context,
    required bool isDark,
    required Responsive r,
    required String name,
    required String orgId,
    String? role,
    required bool isCurrent,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(r.w(16)),
        decoration: BoxDecoration(
          color: isCurrent
              ? AppColors.primary.withAlpha(15)
              : (isDark ? AppColors.darkBackground : AppColors.lightBackground),
          borderRadius: BorderRadius.circular(r.r(12)),
          border: Border.all(
            color: isCurrent
                ? AppColors.primary.withAlpha(50)
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: r.w(44),
              height: r.w(44),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryDark, AppColors.primary],
                ),
                borderRadius: BorderRadius.circular(r.r(12)),
              ),
              child: Center(
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'O',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: r.sp(18),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            SizedBox(width: r.w(14)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: r.sp(15),
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                  ),
                  if (isCurrent)
                    Text(
                      'Current organization',
                      style: TextStyle(
                        fontSize: r.sp(12),
                        color: AppColors.primary,
                      ),
                    )
                  else if (role != null)
                    Text(
                      role.replaceAll('_', ' '),
                      style: TextStyle(
                        fontSize: r.sp(12),
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ),
                ],
              ),
            ),
            if (isCurrent)
              Icon(
                Iconsax.tick_circle,
                color: AppColors.primary,
                size: r.w(22),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(bool isDark, Responsive r) {
    return Container(
      height: r.h(52),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(r.r(16)),
        border: Border.all(
          color: isDark
              ? AppColors.primary.withAlpha(20)
              : AppColors.primaryDark.withAlpha(15),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withAlpha(30)
                : AppColors.primary.withAlpha(10),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        style: TextStyle(
          fontSize: r.sp(14),
          color:
              isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
        ),
        decoration: InputDecoration(
          hintText: 'Search checklists...',
          hintStyle: TextStyle(
            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            fontSize: r.sp(14),
          ),
          prefixIcon: Padding(
            padding: EdgeInsets.only(left: r.w(16), right: r.w(12)),
            child: Icon(
              Iconsax.search_normal,
              color: AppColors.primary,
              size: r.w(20),
            ),
          ),
          prefixIconConstraints: BoxConstraints(minWidth: r.w(48)),
          suffixIcon: _searchController.text.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    _searchController.clear();
                    setState(() {});
                  },
                  child: Padding(
                    padding: EdgeInsets.only(right: r.w(12)),
                    child: Icon(
                      Icons.close,
                      color: isDark
                          ? AppColors.darkTextMuted
                          : AppColors.lightTextMuted,
                      size: r.w(20),
                    ),
                  ),
                )
              : null,
          suffixIconConstraints: BoxConstraints(minWidth: r.w(40)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: r.h(16)),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark, Responsive r) {
    // Dynamic message based on filter
    String title;
    String subtitle;
    switch (_statusFilter) {
      case ChecklistStatus.completed:
        title = 'No completed checklists';
        subtitle = 'Complete your tasks to see them here';
        break;
      case ChecklistStatus.shared:
        title = 'No shared checklists';
        subtitle = 'Share a checklist with others to see it here';
        break;
      case ChecklistStatus.inProgress:
        title = 'No tasks in progress';
        subtitle = 'Start a new checklist to see it here';
        break;
      default:
        title = 'No checklists yet';
        subtitle = 'Create your first checklist to get started';
    }

    return Container(
      padding: EdgeInsets.symmetric(vertical: r.h(40), horizontal: r.w(20)),
      child: Column(
        children: [
          Container(
            width: r.w(80),
            height: r.w(80),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(15),
              borderRadius: BorderRadius.circular(r.r(20)),
            ),
            child: Icon(
              Iconsax.clipboard_text,
              size: r.w(40),
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: r.h(20)),
          Text(
            title,
            style: TextStyle(
              fontSize: r.sp(18),
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
          SizedBox(height: r.h(8)),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: r.sp(14),
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            ),
          ),
          SizedBox(height: r.h(24)),
          // Only show create button if user can create checklists
          Builder(
            builder: (ctx) {
              final authProvider = ctx.read<AuthProvider>();
              final canCreate = authProvider.canCreateChecklist;

              return GestureDetector(
                onTap: () {
                  if (!canCreate) {
                    _showPermissionDeniedDialog(isDark);
                    return;
                  }
                  Navigator.of(context).pushNamed('/create');
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: r.w(24), vertical: r.h(12)),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryDark, AppColors.primary],
                    ),
                    borderRadius: BorderRadius.circular(r.r(12)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withAlpha(40),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Iconsax.add, color: Colors.white, size: r.w(20)),
                      SizedBox(width: r.w(8)),
                      Text(
                        'Create Checklist',
                        style: TextStyle(
                          fontSize: r.sp(14),
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showPermissionDeniedDialog(bool isDark) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.warning.withAlpha(20),
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(
                Iconsax.lock,
                color: AppColors.warning,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Permission Denied',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              PermissionService.noPermissionToCreate,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isDark
                    ? AppColors.darkTextMuted
                    : AppColors.lightTextMuted,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('OK'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, bool isDark, Responsive r) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.error.withAlpha(20),
                    AppColors.error.withAlpha(40),
                  ],
                ),
                borderRadius: BorderRadius.circular(35),
              ),
              child: const Icon(
                Iconsax.logout,
                color: AppColors.error,
                size: 32,
              ),
            ),
            SizedBox(height: r.h(20)),
            Text(
              'Log Out?',
              style: TextStyle(
                fontSize: r.sp(20),
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
            SizedBox(height: r.h(8)),
            Text(
              'Are you sure you want to log out of your account?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: r.sp(14),
                color: isDark
                    ? AppColors.darkTextMuted
                    : AppColors.lightTextMuted,
              ),
            ),
            SizedBox(height: r.h(24)),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.of(ctx).pop(),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: r.h(12)),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: r.sp(14),
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: r.w(12)),
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      final navigator = Navigator.of(context);
                      final authProvider = context.read<AuthProvider>();
                      Navigator.of(ctx).pop();
                      navigator.pop(); // Close drawer
                      await authProvider.logout();
                      if (!mounted) return;
                      navigator.pushReplacementNamed('/login');
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: r.h(12)),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.error.withAlpha(40),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          'Log Out',
                          style: TextStyle(
                            fontSize: r.sp(14),
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(bool isDark, Responsive r) {
    // Only used in home mode now
    return Text(
      'My Checklists',
      style: TextStyle(
        fontSize: r.sp(18),
        fontWeight: FontWeight.w600,
        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
      ),
    );
  }

  Widget _buildFilterChips(bool isDark, Responsive r) {
    final filters = [
      (null, 'All', Iconsax.category),
      (ChecklistStatus.inProgress, 'In Progress', Iconsax.timer_1),
      (ChecklistStatus.completed, 'Completed', Iconsax.tick_circle),
      (ChecklistStatus.shared, 'Shared', Iconsax.people),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final (status, label, icon) = filter;
          final isSelected = _statusFilter == status;

          return Padding(
            padding: EdgeInsets.only(right: r.w(8)),
            child: GestureDetector(
              onTap: () => _onFilterChanged(status),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(
                  horizontal: r.w(14),
                  vertical: r.h(8),
                ),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [AppColors.primaryDark, AppColors.primary],
                        )
                      : null,
                  color: isSelected
                      ? null
                      : (isDark ? AppColors.darkCard : AppColors.lightCard),
                  borderRadius: BorderRadius.circular(r.r(20)),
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
                            color: AppColors.primary.withAlpha(50),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: r.w(16),
                      color: isSelected
                          ? Colors.white
                          : (isDark
                              ? AppColors.darkTextMuted
                              : AppColors.lightTextMuted),
                    ),
                    SizedBox(width: r.w(6)),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: r.sp(13),
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : (isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary),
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

  /// Build skeleton loading for checklists
  Widget _buildSkeletonLoading(bool isDark, Responsive r) {
    return Column(
      children: List.generate(3, (index) => Padding(
        padding: EdgeInsets.only(bottom: r.h(12)),
        child: _buildSkeletonCard(isDark, r),
      )),
    );
  }

  Widget _buildSkeletonCard(bool isDark, Responsive r) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(r.r(20)),
        border: Border.all(
          color: isDark ? Colors.white.withAlpha(10) : Colors.grey.withAlpha(20),
          width: r.w(1),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(r.w(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon skeleton
                _buildShimmerBox(
                  width: r.w(52),
                  height: r.w(52),
                  borderRadius: r.r(14),
                  isDark: isDark,
                ),
                SizedBox(width: r.w(14)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title skeleton
                      _buildShimmerBox(
                        width: r.w(150),
                        height: r.h(18),
                        borderRadius: r.r(4),
                        isDark: isDark,
                      ),
                      SizedBox(height: r.h(8)),
                      // Subtitle skeleton
                      _buildShimmerBox(
                        width: r.w(100),
                        height: r.h(14),
                        borderRadius: r.r(4),
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: r.h(16)),
            // Progress bar skeleton
            _buildShimmerBox(
              width: double.infinity,
              height: r.h(6),
              borderRadius: r.r(3),
              isDark: isDark,
            ),
            SizedBox(height: r.h(12)),
            // Bottom row skeleton
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildShimmerBox(
                  width: r.w(80),
                  height: r.h(12),
                  borderRadius: r.r(4),
                  isDark: isDark,
                ),
                _buildShimmerBox(
                  width: r.w(60),
                  height: r.h(12),
                  borderRadius: r.r(4),
                  isDark: isDark,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerBox({
    required double width,
    required double height,
    required double borderRadius,
    required bool isDark,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.3, end: 1.0),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: isDark
                  ? [
                      Colors.grey.shade800.withAlpha((100 * value).toInt()),
                      Colors.grey.shade700.withAlpha((150 * value).toInt()),
                      Colors.grey.shade800.withAlpha((100 * value).toInt()),
                    ]
                  : [
                      Colors.grey.shade200.withAlpha((150 * value).toInt()),
                      Colors.grey.shade100.withAlpha((200 * value).toInt()),
                      Colors.grey.shade200.withAlpha((150 * value).toInt()),
                    ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChecklistCard(
      ChecklistEntity checklist, bool isDark, Responsive r) {
    final statusColors = _getStatusGradient(checklist.status);
    final accentColor = statusColors[0];

    // Permission check for 3-dot menu
    final authProvider = context.read<AuthProvider>();
    final currentUserId = authProvider.user?.id;
    final userRole = authProvider.userRole;

    // Debug: print visibility for checking
    print('🔍 Checklist: ${checklist.title}');
    print('   visibility: "${checklist.visibility}" | isSharedFromApi: ${checklist.isSharedFromApi} | isTeam: ${checklist.isTeamChecklist}');
    print('   role: $userRole');

    final canShowMenu = PermissionService.shouldShowThreeDotMenu(
      role: userRole,
      checklistOwnerId: checklist.ownerId,
      currentUserId: currentUserId,
      isTeamChecklist: checklist.isTeamChecklist,
    );

    print('   canShowMenu: $canShowMenu');

    return GestureDetector(
      onTap: () =>
          Navigator.of(context).pushNamed('/checklist', arguments: checklist),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(r.r(20)),
          border: Border.all(
            color: isDark
                ? accentColor.withAlpha(20)
                : accentColor.withAlpha(12),
            width: r.w(1),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withAlpha(40)
                  : accentColor.withAlpha(15),
              blurRadius: r.w(20),
              offset: Offset(0, r.h(8)),
            ),
            if (!isDark)
              BoxShadow(
                color: Colors.black.withAlpha(5),
                blurRadius: r.w(4),
                offset: Offset(0, r.h(2)),
              ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(r.w(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon with glow effect
                  Container(
                    width: r.w(52),
                    height: r.w(52),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          accentColor,
                          statusColors[1],
                        ],
                      ),
                      borderRadius: BorderRadius.circular(r.r(14)),
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withAlpha(isDark ? 60 : 80),
                          blurRadius: r.w(12),
                          offset: Offset(0, r.h(4)),
                        ),
                      ],
                    ),
                    child: Icon(
                      _getStatusIcon(checklist.status),
                      color: Colors.white,
                      size: r.w(24),
                    ),
                  ),
                  SizedBox(width: r.w(14)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          checklist.title,
                          style: TextStyle(
                            fontSize: r.sp(16),
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                            letterSpacing: -0.3,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: r.h(6)),
                        Row(
                          children: [
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Iconsax.task_square,
                                    size: r.w(13),
                                    color: isDark
                                        ? AppColors.darkTextMuted
                                        : AppColors.lightTextMuted,
                                  ),
                                  SizedBox(width: r.w(4)),
                                  Flexible(
                                    child: Text(
                                      '${checklist.totalTasks} tasks',
                                      style: TextStyle(
                                        fontSize: r.sp(12),
                                        color: isDark
                                            ? AppColors.darkTextMuted
                                            : AppColors.lightTextMuted,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                  SizedBox(width: r.w(8)),
                                  Icon(
                                    Iconsax.clock,
                                    size: r.w(13),
                                    color: isDark
                                        ? AppColors.darkTextMuted
                                        : AppColors.lightTextMuted,
                                  ),
                                  SizedBox(width: r.w(4)),
                                  Flexible(
                                    child: Text(
                                      checklist.timeAgo,
                                      style: TextStyle(
                                        fontSize: r.sp(12),
                                        color: isDark
                                            ? AppColors.darkTextMuted
                                            : AppColors.lightTextMuted,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Status badge and more menu
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Three dot menu - only show if user has permission
                      if (canShowMenu)
                        GestureDetector(
                          onTap: () => _showChecklistMenu(context, checklist, isDark, r),
                          child: Container(
                            width: r.w(28),
                            height: r.w(28),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withAlpha(10)
                                  : Colors.black.withAlpha(5),
                              borderRadius: BorderRadius.circular(r.r(8)),
                            ),
                            child: Icon(
                              Iconsax.more,
                              size: r.w(16),
                              color: isDark
                                  ? AppColors.darkTextMuted
                                  : AppColors.lightTextMuted,
                            ),
                          ),
                        ),
                      if (canShowMenu) SizedBox(height: r.h(8)),
                      _buildStatusBadge(checklist, isDark, r),
                    ],
                  ),
                ],
              ),
              SizedBox(height: r.h(18)),
              // Progress section
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Progress bar with glow
                        Stack(
                          children: [
                            // Background track
                            Container(
                              height: r.h(8),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withAlpha(12)
                                    : accentColor.withAlpha(18),
                                borderRadius: BorderRadius.circular(r.r(4)),
                              ),
                            ),
                            // Progress fill with gradient
                            FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: checklist.progress,
                              child: Container(
                                height: r.h(8),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: statusColors,
                                  ),
                                  borderRadius: BorderRadius.circular(r.r(4)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: accentColor.withAlpha(50),
                                      blurRadius: r.w(6),
                                      offset: Offset(0, r.h(2)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: r.h(10)),
                        // Progress text
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontSize: r.sp(12),
                                  color: isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.lightTextMuted,
                                ),
                                children: [
                                  TextSpan(
                                    text: '${checklist.completedTasks}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: accentColor,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' of ${checklist.totalTasks} completed',
                                  ),
                                ],
                              ),
                            ),
                            // Percentage badge
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: r.w(10),
                                vertical: r.h(4),
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    accentColor.withAlpha(isDark ? 40 : 25),
                                    accentColor.withAlpha(isDark ? 25 : 15),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(r.r(8)),
                                border: Border.all(
                                  color: accentColor.withAlpha(isDark ? 30 : 20),
                                  width: r.w(1),
                                ),
                              ),
                              child: Text(
                                '${checklist.progressPercent}%',
                                style: TextStyle(
                                  fontSize: r.sp(12),
                                  fontWeight: FontWeight.w700,
                                  color: accentColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: r.w(12)),
                  // Chevron navigation cue
                  Container(
                    width: r.w(36),
                    height: r.w(36),
                    decoration: BoxDecoration(
                      color: accentColor.withAlpha(isDark ? 20 : 12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Iconsax.arrow_right_3,
                      size: r.w(18),
                      color: accentColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Color> _getStatusGradient(ChecklistStatus status) {
    switch (status) {
      case ChecklistStatus.completed:
        return [AppColors.success, AppColors.primaryLight];
      case ChecklistStatus.shared:
        return [AppColors.primary, AppColors.primaryLight];
      case ChecklistStatus.inProgress:
        return [const Color(0xFF14B8A6), const Color(0xFF2DD4BF)]; // teal-500 to teal-400
    }
  }

  IconData _getStatusIcon(ChecklistStatus status) {
    switch (status) {
      case ChecklistStatus.completed:
        return Iconsax.tick_circle;
      case ChecklistStatus.shared:
        return Iconsax.people;
      case ChecklistStatus.inProgress:
        return Iconsax.timer_1;
    }
  }

  Widget _buildStatusBadge(
      ChecklistEntity checklist, bool isDark, Responsive r) {
    final colors = _getStatusGradient(checklist.status);
    String label;
    IconData icon;

    switch (checklist.status) {
      case ChecklistStatus.completed:
        label = 'Done';
        icon = Iconsax.tick_circle;
        break;
      case ChecklistStatus.shared:
        label = 'Shared';
        icon = Iconsax.people;
        break;
      case ChecklistStatus.inProgress:
        label = 'Active';
        icon = Iconsax.flash_1;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: r.w(10), vertical: r.h(6)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colors[0].withAlpha(isDark ? 35 : 22),
            colors[0].withAlpha(isDark ? 20 : 12),
          ],
        ),
        borderRadius: BorderRadius.circular(r.r(10)),
        border: Border.all(
          color: colors[0].withAlpha(isDark ? 40 : 25),
          width: r.w(1),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: r.w(12),
            color: colors[0],
          ),
          SizedBox(width: r.w(4)),
          Text(
            label,
            style: TextStyle(
              fontSize: r.sp(11),
              fontWeight: FontWeight.w700,
              color: colors[0],
            ),
          ),
        ],
      ),
    );
  }
}
