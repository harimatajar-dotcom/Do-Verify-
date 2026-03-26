import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/permission_service.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/template_entity.dart';
import '../providers/auth_provider.dart';
import '../providers/template_provider.dart';
import '../widgets/common/bottom_nav_bar.dart';
import '../widgets/common/custom_search_bar.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/common/filter_chips.dart';
import '../widgets/templates/featured_scroll.dart';
import '../widgets/templates/template_preview_modal.dart';
import '../widgets/templates/template_icon.dart';

/// Main templates screen
class TemplatesScreen extends StatefulWidget {
  final bool showBottomNav;

  const TemplatesScreen({super.key, this.showBottomNav = true});

  @override
  State<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends State<TemplatesScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int _currentNavIndex = 1;
  late AnimationController _headerAnimController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TemplateProvider>().loadTemplates();
    });
    _headerAnimController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat(reverse: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _headerAnimController.dispose();
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    // Trigger load more when within 200px of the bottom
    if (maxScroll - currentScroll <= 200) {
      context.read<TemplateProvider>().loadMore();
    }
  }

  void _onSearch(String query) {
    context.read<TemplateProvider>().searchTemplates(query);
  }

  void _onCategorySelected(Category category) {
    context.read<TemplateProvider>().filterByCategory(category);
  }

  void _onTemplateTap(TemplateEntity template) {
    TemplatePreviewModal.show(
      context,
      template: template,
      onUseTemplate: () => _useTemplate(template),
    );
  }

  void _useTemplate(TemplateEntity template) {
    // Check if user has permission to use templates
    final authProvider = context.read<AuthProvider>();
    if (!authProvider.canUseTemplates) {
      _showPermissionDeniedDialog(PermissionService.noPermissionToUseTemplate);
      return;
    }

    Navigator.of(context).pushNamed(
      '/create',
      arguments: {
        'name': template.name,
        'desc': template.description,
        'tasks': template.tasks,
      },
    );
  }

  void _showPermissionDeniedDialog(String message) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
              message,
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
                child: const Text(
                  'OK',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onNavTap(int index) {
    if (index == _currentNavIndex) return;
    setState(() => _currentNavIndex = index);
    switch (index) {
      case 0:
        Navigator.of(context).pushReplacementNamed('/home');
        break;
      case 1:
        // Templates - already here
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final r = context.responsive;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Consumer<TemplateProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.filteredTemplates.isEmpty) {
            return Column(
              children: [
                _buildGradientHeader(isDark, r, 0),
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            );
          }

          if (provider.error != null) {
            return Column(
              children: [
                _buildGradientHeader(isDark, r, 0),
                Expanded(
                  child: EmptyState(
                    icon: Icons.error_outline,
                    title: AppStrings.errorTitle,
                    message: provider.error!,
                    actionLabel: AppStrings.retry,
                    onAction: () => provider.loadTemplates(),
                  ),
                ),
              ],
            );
          }

          return _buildContent(provider, isDark, r);
        },
      ),
      bottomNavigationBar: widget.showBottomNav
          ? BottomNavBar(
              currentIndex: _currentNavIndex,
              onTap: _onNavTap,
            )
          : null,
    );
  }

  // -- Gradient Header with animated orbs --
  Widget _buildGradientHeader(bool isDark, Responsive r, int templateCount) {
    return AnimatedBuilder(
      animation: _headerAnimController,
      builder: (context, child) {
        final v = _headerAnimController.value;
        return Container(
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1.0 + v * 0.5, -1.0),
              end: Alignment(1.0 - v * 0.3, 1.0),
              colors: isDark
                  ? [
                      const Color(0xFF0F172A),
                      AppColors.primaryDark.withAlpha(55 + (v * 25).toInt()),
                      AppColors.primary.withAlpha(30 + (v * 15).toInt()),
                      const Color(0xFF0F172A),
                    ]
                  : [
                      Colors.white,
                      AppColors.primaryLight.withAlpha(40 + (v * 20).toInt()),
                      AppColors.primary.withAlpha(25 + (v * 15).toInt()),
                      Colors.white,
                    ],
            ),
          ),
          child: Stack(
            children: [
              // Animated orbs
              RepaintBoundary(
                child: SizedBox(
                  width: double.infinity,
                  height: 120,
                  child: Stack(
                    children: [
                      Positioned(
                        top: -20 + (v * 10),
                        right: -10 + (math.sin(v * math.pi) * 12),
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: isDark
                                  ? [
                                      AppColors.primary.withAlpha(30),
                                      Colors.transparent,
                                    ]
                                  : [
                                      AppColors.primary.withAlpha(35),
                                      Colors.transparent,
                                    ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        left: -20 + (math.cos(v * math.pi) * 10),
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: isDark
                                  ? [
                                      AppColors.primaryDark.withAlpha(25),
                                      Colors.transparent,
                                    ]
                                  : [
                                      AppColors.primaryDark.withAlpha(20),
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
            vertical: r.h(6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                AppStrings.templatesTitle,
                style: TextStyle(
                  fontSize: r.sp(20),
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              SizedBox(height: r.h(4)),
              // Subtitle
              Text(
                AppStrings.templatesSubtitle,
                style: TextStyle(
                  fontSize: r.sp(13),
                  color: isDark
                      ? AppColors.darkTextMuted
                      : AppColors.lightTextMuted,
                ),
              ),
              SizedBox(height: r.h(2)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(TemplateProvider provider, bool isDark, Responsive r) {
    final featuredTemplates = provider.featuredTemplates;
    final filteredTemplates = provider.filteredTemplates;
    final selectedCategory = provider.selectedCategory;
    final searchQuery = provider.searchQuery;
    final totalCount = provider.filteredTemplates.length;

    final isSearching = searchQuery.isNotEmpty;
    final isFiltering = selectedCategory != Category.all;

    return RefreshIndicator(
      onRefresh: () async {
        await provider.loadTemplates();
      },
      color: AppColors.primary,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
        // Gradient header
        SliverToBoxAdapter(
          child: _buildGradientHeader(isDark, r, totalCount),
        ),

        // Search bar
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              r.horizontalPadding,
              r.h(16),
              r.horizontalPadding,
              r.h(12),
            ),
            child: CustomSearchBar(
              controller: _searchController,
              onChanged: _onSearch,
              hintText: AppStrings.searchPlaceholder,
            ),
          ),
        ),

        // Filter chips
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(bottom: r.h(8)),
            child: FilterChips(
              categories: Category.values,
              selectedCategory: selectedCategory,
              onCategorySelected: _onCategorySelected,
            ),
          ),
        ),

        // Featured section
        if (!isSearching && !isFiltering && featuredTemplates.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _buildSectionHeader(
              title: AppStrings.featuredTemplates,
              subtitle: AppStrings.featuredSubtitle,
              count: featuredTemplates.length,
              isDark: isDark,
              r: r,
            ),
          ),
          SliverToBoxAdapter(
            child: FeaturedScroll(
              templates: featuredTemplates,
              onTemplateTap: _onTemplateTap,
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: r.h(20)),
          ),
        ],

        // All templates section
        SliverToBoxAdapter(
          child: _buildSectionHeader(
            title: isSearching
                ? AppStrings.searchResults
                : isFiltering
                    ? selectedCategory.fullName
                    : AppStrings.allTemplates,
            count: filteredTemplates.length,
            isDark: isDark,
            r: r,
          ),
        ),

        // Template grid or empty state
        if (filteredTemplates.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.search_off,
              title: AppStrings.noTemplatesTitle,
              message: isSearching
                  ? AppStrings.noSearchResults
                  : AppStrings.noTemplatesMessage,
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: r.horizontalPadding),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final template = filteredTemplates[index];
                  return Padding(
                    padding: EdgeInsets.only(bottom: r.h(12)),
                    child: _TemplateCardItem(
                      template: template,
                      onTap: () => _onTemplateTap(template),
                    ),
                  );
                },
                childCount: filteredTemplates.length,
              ),
            ),
          ),

        // Loading more indicator
        if (provider.isLoadingMore)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: r.h(20)),
              child: const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
            ),
          ),

        // Bottom spacing for nav bar
        SliverToBoxAdapter(
          child: SizedBox(height: r.h(100)),
        ),
      ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    String? subtitle,
    required int count,
    required bool isDark,
    required Responsive r,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: r.horizontalPadding,
        vertical: r.h(12),
      ),
      child: Row(
        children: [
          // Accent bar
          Container(
            width: r.w(3),
            height: r.h(subtitle != null ? 36 : 22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
              borderRadius: BorderRadius.circular(r.r(2)),
            ),
          ),
          SizedBox(width: r.w(10)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: r.sp(17),
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                if (subtitle != null) ...[
                  SizedBox(height: r.h(2)),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: r.sp(12),
                      color: isDark
                          ? AppColors.darkTextMuted
                          : AppColors.lightTextMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: r.w(10),
              vertical: r.h(5),
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withAlpha(isDark ? 30 : 20),
                  AppColors.primaryDark.withAlpha(isDark ? 20 : 12),
                ],
              ),
              borderRadius: BorderRadius.circular(r.r(8)),
              border: Border.all(
                color: AppColors.primary.withAlpha(isDark ? 25 : 15),
              ),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: r.sp(13),
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Template card with gradient accent, shadow depth, and interaction cue
class _TemplateCardItem extends StatelessWidget {
  final TemplateEntity template;
  final VoidCallback? onTap;

  const _TemplateCardItem({
    required this.template,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final r = context.responsive;
    final accentColor = TemplateIcon.getColor(template.name);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(r.r(18)),
          border: Border.all(
            color: isDark
                ? accentColor.withAlpha(18)
                : accentColor.withAlpha(10),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withAlpha(30)
                  : accentColor.withAlpha(12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
            if (!isDark)
              BoxShadow(
                color: Colors.black.withAlpha(4),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Gradient accent bar
              Container(
                width: r.w(4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [accentColor, accentColor.withAlpha(80)],
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(r.r(18)),
                    bottomLeft: Radius.circular(r.r(18)),
                  ),
                ),
              ),
              // Main content
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(r.w(14)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Icon container with gradient + shadow
                      Container(
                        width: r.w(52),
                        height: r.w(52),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              accentColor.withAlpha(isDark ? 55 : 40),
                              accentColor.withAlpha(isDark ? 28 : 18),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(r.r(15)),
                          boxShadow: [
                            BoxShadow(
                              color: accentColor.withAlpha(isDark ? 15 : 20),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: TemplateIcon(
                            template: template,
                            size: r.w(25),
                            color: accentColor,
                          ),
                        ),
                      ),
                      SizedBox(width: r.w(14)),
                      // Text content
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              template.name,
                              style: TextStyle(
                                fontSize: r.sp(15),
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightTextPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: r.h(4)),
                            Text(
                              template.description,
                              style: TextStyle(
                                fontSize: r.sp(12),
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                                height: 1.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: r.h(10)),
                            // Meta row
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: r.w(8),
                                    vertical: r.h(3),
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        accentColor.withAlpha(isDark ? 35 : 22),
                                        accentColor.withAlpha(isDark ? 20 : 10),
                                      ],
                                    ),
                                    borderRadius:
                                        BorderRadius.circular(r.r(6)),
                                    border: Border.all(
                                      color: accentColor.withAlpha(isDark ? 20 : 12),
                                    ),
                                  ),
                                  child: Text(
                                    template.category.name,
                                    style: TextStyle(
                                      fontSize: r.sp(10),
                                      fontWeight: FontWeight.w700,
                                      color: accentColor,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ),
                                SizedBox(width: r.w(8)),
                                Icon(
                                  Iconsax.task_square,
                                  size: r.w(13),
                                  color: isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.lightTextMuted,
                                ),
                                SizedBox(width: r.w(4)),
                                Text(
                                  AppStrings.taskCount(template.taskCount),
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
                      SizedBox(width: r.w(6)),
                      // Chevron in a subtle circle
                      Container(
                        width: r.w(30),
                        height: r.w(30),
                        decoration: BoxDecoration(
                          color: accentColor.withAlpha(isDark ? 18 : 10),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Iconsax.arrow_right_3,
                          size: r.w(15),
                          color: accentColor,
                        ),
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
}
