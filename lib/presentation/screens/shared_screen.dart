import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/shared_checklist_entity.dart';
import '../providers/shared_provider.dart';
import '../widgets/common/bottom_nav_bar.dart';

class SharedScreen extends StatefulWidget {
  final bool showBottomNav;

  const SharedScreen({super.key, this.showBottomNav = true});

  @override
  State<SharedScreen> createState() => _SharedScreenState();
}

class _SharedScreenState extends State<SharedScreen>
    with SingleTickerProviderStateMixin {
  int _currentNavIndex = 3;
  String _selectedFilter = 'all';
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final provider = context.read<SharedProvider>();
    if (provider.state == SharedState.initial) {
      await provider.loadSharedChecklists();
    }
  }

  Future<void> _refresh() async {
    await context.read<SharedProvider>().refresh();
  }

  void _onNavTap(int index) {
    if (index == _currentNavIndex) return;

    setState(() => _currentNavIndex = index);

    switch (index) {
      case 0:
        Navigator.of(context).pushReplacementNamed('/home');
        break;
      case 1:
        Navigator.of(context).pushReplacementNamed('/templates');
        break;
      case 2:
        Navigator.of(context).pushNamed('/create');
        break;
      case 3:
        // Checklists - go to home
        Navigator.of(context).pushReplacementNamed('/home');
        break;
      case 4:
        Navigator.of(context).pushReplacementNamed('/profile');
        break;
    }
  }

  void _showToast(String message) {
    final r = context.responsive;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(fontSize: r.sp(14))),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(r.r(12)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final r = context.responsive;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: Consumer<SharedProvider>(
          builder: (context, provider, child) {
            final filteredSharedWithMe =
                provider.filterSharedWithMe(_selectedFilter);
            final sharedByMe = provider.sharedByMe;

            return Column(
              children: [
                _buildHeader(isDark, r),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refresh,
                    color: AppColors.primary,
                    child: _buildContent(
                      isDark,
                      r,
                      provider,
                      filteredSharedWithMe,
                      sharedByMe,
                    ),
                  ),
                ),
              ],
            );
          },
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

  Widget _buildContent(
    bool isDark,
    Responsive r,
    SharedProvider provider,
    List<SharedChecklistEntity> filteredSharedWithMe,
    List<SharedChecklistEntity> sharedByMe,
  ) {
    if (provider.state == SharedState.loading &&
        provider.sharedWithMe.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: r.w(48),
              height: r.w(48),
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 3,
              ),
            ),
            SizedBox(height: r.h(16)),
            Text(
              'Loading shared checklists...',
              style: TextStyle(
                fontSize: r.sp(14),
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
              ),
            ),
          ],
        ),
      );
    }

    if (provider.state == SharedState.error &&
        provider.sharedWithMe.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(r.w(24)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: r.w(80),
                height: r.w(80),
                decoration: BoxDecoration(
                  color: AppColors.error.withAlpha(20),
                  borderRadius: BorderRadius.circular(r.r(24)),
                ),
                child: Icon(
                  Iconsax.warning_2,
                  size: r.w(40),
                  color: AppColors.error,
                ),
              ),
              SizedBox(height: r.h(20)),
              Text(
                'Failed to load',
                style: TextStyle(
                  fontSize: r.sp(18),
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              SizedBox(height: r.h(8)),
              Text(
                'Unable to fetch shared checklists.\nPlease try again.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: r.sp(14),
                  color: isDark
                      ? AppColors.darkTextMuted
                      : AppColors.lightTextMuted,
                ),
              ),
              SizedBox(height: r.h(24)),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryLight],
                  ),
                  borderRadius: BorderRadius.circular(r.r(12)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withAlpha(50),
                      blurRadius: r.w(12),
                      offset: Offset(0, r.h(4)),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: _refresh,
                  icon: Icon(Iconsax.refresh, size: r.w(18)),
                  label: Text(
                    'Try Again',
                    style: TextStyle(
                      fontSize: r.sp(14),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.symmetric(
                      horizontal: r.w(24),
                      vertical: r.h(14),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(r.r(12)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: r.w(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: r.h(8)),
          _buildHeroCard(isDark, r, provider),
          SizedBox(height: r.h(20)),
          _buildTabSection(isDark, r),
          SizedBox(height: r.h(20)),
          _buildFilterChips(isDark, r),
          SizedBox(height: r.h(20)),
          _buildSectionHeader(
            'Shared With Me',
            '${filteredSharedWithMe.length} items',
            Iconsax.receive_square,
            isDark,
            r,
          ),
          SizedBox(height: r.h(14)),
          if (filteredSharedWithMe.isEmpty)
            _buildEmptyState(
              isDark,
              r,
              'No shared checklists',
              'Checklists shared with you will appear here',
              Iconsax.document,
            )
          else
            ...filteredSharedWithMe.map((checklist) => Padding(
                  padding: EdgeInsets.only(bottom: r.h(14)),
                  child: _buildSharedCard(checklist, isDark, r),
                )),
          SizedBox(height: r.h(24)),
          _buildSectionHeader(
            'Shared By Me',
            '${sharedByMe.length} items',
            Iconsax.send_sqaure_2,
            isDark,
            r,
          ),
          SizedBox(height: r.h(14)),
          if (sharedByMe.isEmpty)
            _buildEmptyState(
              isDark,
              r,
              'Nothing shared yet',
              'Share a checklist to collaborate with others',
              Iconsax.share,
            )
          else
            ...sharedByMe.map((checklist) => Padding(
                  padding: EdgeInsets.only(bottom: r.h(14)),
                  child: _buildSharedByMeCard(checklist, isDark, r),
                )),
          SizedBox(height: r.h(100)),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark, Responsive r) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: r.w(20),
        vertical: r.h(12),
      ),
      child: Row(
        children: [
          Container(
            width: r.w(44),
            height: r.w(44),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary.withAlpha(isDark ? 40 : 25),
                  AppColors.primaryLight.withAlpha(isDark ? 25 : 15),
                ],
              ),
              borderRadius: BorderRadius.circular(r.r(14)),
            ),
            child: Icon(
              Iconsax.share,
              color: AppColors.primary,
              size: r.w(22),
            ),
          ),
          SizedBox(width: r.w(14)),
          Text(
            'Shared',
            style: TextStyle(
              fontSize: r.sp(20),
              fontWeight: FontWeight.w700,
              color:
                  isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: _refresh,
            child: Container(
              width: r.w(44),
              height: r.w(44),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(r.r(14)),
                border: Border.all(
                  color: isDark
                      ? AppColors.darkBorder.withAlpha(100)
                      : AppColors.lightBorder,
                ),
              ),
              child: Icon(
                Iconsax.refresh,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
                size: r.w(20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(bool isDark, Responsive r, SharedProvider provider) {
    final totalShared =
        provider.sharedWithMe.length + provider.sharedByMe.length;
    final activeCollaborations = provider.sharedWithMe
        .where((c) => !c.isCompleted)
        .length;

    return Container(
      padding: EdgeInsets.all(r.w(20)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  AppColors.primary.withAlpha(30),
                  AppColors.primaryDark.withAlpha(20),
                ]
              : [
                  AppColors.primary.withAlpha(20),
                  AppColors.primaryLight.withAlpha(12),
                ],
        ),
        borderRadius: BorderRadius.circular(r.r(20)),
        border: Border.all(
          color: AppColors.primary.withAlpha(isDark ? 50 : 30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Collaboration Hub',
                      style: TextStyle(
                        fontSize: r.sp(22),
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                    SizedBox(height: r.h(6)),
                    Text(
                      'Work together on shared checklists',
                      style: TextStyle(
                        fontSize: r.sp(14),
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: r.w(56),
                height: r.w(56),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.primaryLight],
                  ),
                  borderRadius: BorderRadius.circular(r.r(16)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withAlpha(50),
                      blurRadius: r.w(16),
                      offset: Offset(0, r.h(6)),
                    ),
                  ],
                ),
                child: Icon(
                  Iconsax.people,
                  color: Colors.white,
                  size: r.w(28),
                ),
              ),
            ],
          ),
          SizedBox(height: r.h(20)),
          Row(
            children: [
              _buildStatBadge(
                Iconsax.document_copy,
                '$totalShared',
                'Total Shared',
                const Color(0xFF14B8A6), // teal
                isDark,
                r,
              ),
              SizedBox(width: r.w(12)),
              _buildStatBadge(
                Iconsax.flash_1,
                '$activeCollaborations',
                'Active',
                AppColors.primary,
                isDark,
                r,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBadge(IconData icon, String value, String label, Color color,
      bool isDark, Responsive r) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: r.w(14),
          vertical: r.h(12),
        ),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkCard.withAlpha(200)
              : Colors.white.withAlpha(200),
          borderRadius: BorderRadius.circular(r.r(12)),
          border: Border.all(
            color: color.withAlpha(40),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: r.w(32),
              height: r.w(32),
              decoration: BoxDecoration(
                color: color.withAlpha(20),
                borderRadius: BorderRadius.circular(r.r(10)),
              ),
              child: Icon(icon, size: r.w(16), color: color),
            ),
            SizedBox(width: r.w(10)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: r.sp(16),
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: r.sp(10),
                      color: isDark
                          ? AppColors.darkTextMuted
                          : AppColors.lightTextMuted,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabSection(bool isDark, Responsive r) {
    return Container(
      height: r.h(48),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.gray100,
        borderRadius: BorderRadius.circular(r.r(14)),
      ),
      padding: EdgeInsets.all(r.w(4)),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.primaryLight],
          ),
          borderRadius: BorderRadius.circular(r.r(10)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withAlpha(40),
              blurRadius: r.w(8),
              offset: Offset(0, r.h(2)),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor:
            isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
        labelStyle: TextStyle(
          fontSize: r.sp(13),
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: r.sp(13),
          fontWeight: FontWeight.w500,
        ),
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Iconsax.receive_square, size: r.w(18)),
                SizedBox(width: r.w(8)),
                const Text('Received'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Iconsax.send_sqaure_2, size: r.w(18)),
                SizedBox(width: r.w(8)),
                const Text('Sent'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(bool isDark, Responsive r) {
    final filters = [
      {'key': 'all', 'label': 'All', 'icon': Iconsax.category},
      {'key': 'can-edit', 'label': 'Can Edit', 'icon': Iconsax.edit},
      {'key': 'view-only', 'label': 'View Only', 'icon': Iconsax.eye},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected = _selectedFilter == filter['key'];
          return Padding(
            padding: EdgeInsets.only(right: r.w(10)),
            child: GestureDetector(
              onTap: () =>
                  setState(() => _selectedFilter = filter['key'] as String),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(
                  horizontal: r.w(16),
                  vertical: r.h(10),
                ),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryLight],
                        )
                      : null,
                  color: isSelected
                      ? null
                      : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
                  borderRadius: BorderRadius.circular(r.r(12)),
                  border: isSelected
                      ? null
                      : Border.all(
                          color: isDark
                              ? AppColors.darkBorder.withAlpha(100)
                              : AppColors.lightBorder,
                        ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withAlpha(40),
                            blurRadius: r.w(8),
                            offset: Offset(0, r.h(3)),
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
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary),
                    ),
                    SizedBox(width: r.w(8)),
                    Text(
                      filter['label'] as String,
                      style: TextStyle(
                        fontSize: r.sp(13),
                        fontWeight: FontWeight.w600,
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

  Widget _buildSectionHeader(
      String title, String subtitle, IconData icon, bool isDark, Responsive r) {
    return Row(
      children: [
        Icon(
          icon,
          size: r.w(20),
          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
        ),
        SizedBox(width: r.w(10)),
        Text(
          title,
          style: TextStyle(
            fontSize: r.sp(17),
            fontWeight: FontWeight.w700,
            color:
                isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
        ),
        const Spacer(),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: r.w(10),
            vertical: r.h(5),
          ),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.gray100,
            borderRadius: BorderRadius.circular(r.r(8)),
          ),
          child: Text(
            subtitle,
            style: TextStyle(
              fontSize: r.sp(12),
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(
      bool isDark, Responsive r, String title, String subtitle, IconData icon) {
    return Container(
      padding: EdgeInsets.all(r.w(28)),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(r.r(16)),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder.withAlpha(60)
              : AppColors.lightBorder,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: r.w(56),
            height: r.w(56),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurface
                  : AppColors.primary.withAlpha(15),
              borderRadius: BorderRadius.circular(r.r(16)),
            ),
            child: Icon(
              icon,
              size: r.w(28),
              color: isDark ? AppColors.darkTextMuted : AppColors.primary.withAlpha(150),
            ),
          ),
          SizedBox(height: r.h(16)),
          Text(
            title,
            style: TextStyle(
              fontSize: r.sp(16),
              fontWeight: FontWeight.w600,
              color:
                  isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
          SizedBox(height: r.h(6)),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: r.sp(13),
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSharedCard(
      SharedChecklistEntity checklist, bool isDark, Responsive r) {
    final accentColor =
        checklist.canEdit ? AppColors.primary : const Color(0xFF14B8A6);

    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed('/checklist'),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(r.r(18)),
          border: Border.all(
            color: isDark
                ? accentColor.withAlpha(30)
                : AppColors.lightBorder.withAlpha(150),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withAlpha(30)
                  : AppColors.primary.withAlpha(10),
              blurRadius: r.w(16),
              offset: Offset(0, r.h(6)),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(r.r(18)),
          child: Column(
            children: [
              // Top colored bar
              Container(
                height: r.h(4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accentColor, accentColor.withAlpha(180)],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(r.w(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Owner row
                    Row(
                      children: [
                        _buildOwnerAvatar(checklist.ownerInitials,
                            checklist.ownerColor, isDark, r),
                        SizedBox(width: r.w(12)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                checklist.ownerName,
                                style: TextStyle(
                                  fontSize: r.sp(14),
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                              SizedBox(height: r.h(2)),
                              Row(
                                children: [
                                  Icon(
                                    Iconsax.clock,
                                    size: r.w(12),
                                    color: isDark
                                        ? AppColors.darkTextMuted
                                        : AppColors.lightTextMuted,
                                  ),
                                  SizedBox(width: r.w(4)),
                                  Text(
                                    'Shared ${checklist.sharedTime}',
                                    style: TextStyle(
                                      fontSize: r.sp(11),
                                      color: isDark
                                          ? AppColors.darkTextMuted
                                          : AppColors.lightTextMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        _buildPermissionBadge(checklist.canEdit, isDark, r),
                      ],
                    ),
                    SizedBox(height: r.h(14)),
                    // Title
                    Text(
                      checklist.title,
                      style: TextStyle(
                        fontSize: r.sp(16),
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                    if (checklist.description != null) ...[
                      SizedBox(height: r.h(6)),
                      Text(
                        checklist.description!,
                        style: TextStyle(
                          fontSize: r.sp(13),
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    SizedBox(height: r.h(16)),
                    // Progress
                    _buildProgressSection(checklist, accentColor, isDark, r),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSharedByMeCard(
      SharedChecklistEntity checklist, bool isDark, Responsive r) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed('/checklist'),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    AppColors.darkCard,
                    AppColors.primary.withAlpha(8),
                  ]
                : [
                    AppColors.lightCard,
                    AppColors.primary.withAlpha(5),
                  ],
          ),
          borderRadius: BorderRadius.circular(r.r(18)),
          border: Border.all(
            color: AppColors.primary.withAlpha(isDark ? 40 : 30),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withAlpha(30)
                  : AppColors.primary.withAlpha(15),
              blurRadius: r.w(16),
              offset: Offset(0, r.h(6)),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(r.r(18)),
          child: Column(
            children: [
              // Gradient top bar
              Container(
                height: r.h(4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryLight],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(r.w(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Collaborators row
                    Row(
                      children: [
                        _buildCollaboratorAvatars(
                            checklist.collaboratorCount ?? 1, isDark, r),
                        SizedBox(width: r.w(12)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Iconsax.send_sqaure_2,
                                    size: r.w(14),
                                    color: AppColors.primary,
                                  ),
                                  SizedBox(width: r.w(6)),
                                  Text(
                                    'Shared by you',
                                    style: TextStyle(
                                      fontSize: r.sp(13),
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: r.h(2)),
                              Text(
                                '${checklist.collaboratorCount ?? 1} collaborator${(checklist.collaboratorCount ?? 1) > 1 ? 's' : ''}',
                                style: TextStyle(
                                  fontSize: r.sp(11),
                                  color: isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.lightTextMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () =>
                              _showToast('Access management coming soon!'),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: r.w(12),
                              vertical: r.h(8),
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primary.withAlpha(isDark ? 40 : 25),
                                  AppColors.primaryLight
                                      .withAlpha(isDark ? 25 : 15),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(r.r(10)),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Iconsax.setting_2,
                                  size: r.w(14),
                                  color: AppColors.primary,
                                ),
                                SizedBox(width: r.w(6)),
                                Text(
                                  'Manage',
                                  style: TextStyle(
                                    fontSize: r.sp(12),
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: r.h(14)),
                    // Title
                    Text(
                      checklist.title,
                      style: TextStyle(
                        fontSize: r.sp(16),
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                    if (checklist.description != null) ...[
                      SizedBox(height: r.h(6)),
                      Text(
                        checklist.description!,
                        style: TextStyle(
                          fontSize: r.sp(13),
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    SizedBox(height: r.h(16)),
                    // Progress
                    _buildProgressSection(
                        checklist, AppColors.primary, isDark, r),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOwnerAvatar(
      String initials, String colorHex, bool isDark, Responsive r) {
    Color color;
    try {
      color = Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
    } catch (_) {
      color = AppColors.primary;
    }

    return Container(
      width: r.w(44),
      height: r.w(44),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, color.withAlpha(180)],
        ),
        borderRadius: BorderRadius.circular(r.r(14)),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(40),
            blurRadius: r.w(8),
            offset: Offset(0, r.h(3)),
          ),
        ],
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: r.sp(15),
          ),
        ),
      ),
    );
  }

  Widget _buildCollaboratorAvatars(int count, bool isDark, Responsive r) {
    final colors = [AppColors.primary, AppColors.terracotta, AppColors.olive];
    final displayCount = count > 3 ? 3 : count;

    return SizedBox(
      width: r.w(44) + (displayCount - 1) * r.w(14),
      height: r.w(44),
      child: Stack(
        children: List.generate(displayCount, (index) {
          return Positioned(
            left: index * r.w(14),
            child: Container(
              width: r.w(36),
              height: r.w(36),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors[index % colors.length],
                    colors[index % colors.length].withAlpha(180),
                  ],
                ),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? AppColors.darkCard : Colors.white,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors[index % colors.length].withAlpha(30),
                    blurRadius: r.w(6),
                    offset: Offset(0, r.h(2)),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Iconsax.user,
                  size: r.w(16),
                  color: Colors.white,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPermissionBadge(bool canEdit, bool isDark, Responsive r) {
    final color = canEdit ? AppColors.primary : const Color(0xFF14B8A6);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: r.w(10),
        vertical: r.h(6),
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(r.r(10)),
        border: Border.all(
          color: color.withAlpha(40),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            canEdit ? Iconsax.edit : Iconsax.eye,
            size: r.w(14),
            color: color,
          ),
          SizedBox(width: r.w(6)),
          Text(
            canEdit ? 'Edit' : 'View',
            style: TextStyle(
              fontSize: r.sp(11),
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection(
      SharedChecklistEntity checklist, Color accentColor, bool isDark, Responsive r) {
    final progressColor =
        checklist.isCompleted ? AppColors.success : accentColor;

    return Column(
      children: [
        // Progress bar
        Container(
          height: r.h(6),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.gray200,
            borderRadius: BorderRadius.circular(r.r(3)),
          ),
          child: Stack(
            children: [
              FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: checklist.progress,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        progressColor,
                        progressColor.withAlpha(180),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(r.r(3)),
                    boxShadow: [
                      BoxShadow(
                        color: progressColor.withAlpha(40),
                        blurRadius: r.w(4),
                        offset: Offset(0, r.h(1)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: r.h(10)),
        // Stats row
        Row(
          children: [
            Icon(
              checklist.isCompleted ? Iconsax.tick_circle : Iconsax.task_square,
              size: r.w(14),
              color: progressColor,
            ),
            SizedBox(width: r.w(6)),
            Text(
              '${checklist.completedTasks}/${checklist.totalTasks} tasks',
              style: TextStyle(
                fontSize: r.sp(12),
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
            const Spacer(),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: r.w(8),
                vertical: r.h(4),
              ),
              decoration: BoxDecoration(
                color: progressColor.withAlpha(20),
                borderRadius: BorderRadius.circular(r.r(6)),
              ),
              child: Text(
                '${checklist.progressPercent}%',
                style: TextStyle(
                  fontSize: r.sp(12),
                  fontWeight: FontWeight.w700,
                  color: progressColor,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
