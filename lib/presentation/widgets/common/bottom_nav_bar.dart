import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';

/// Navigation item data
class NavItem {
  final String label;
  final IconData icon;
  final IconData? activeIcon;
  final String? route;

  const NavItem({
    required this.label,
    required this.icon,
    this.activeIcon,
    this.route,
  });
}

/// Professional bottom navigation bar with liquid glass effect
class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static final List<NavItem> items = [
    NavItem(
      label: AppStrings.navHome,
      icon: Iconsax.home_1_copy,
      activeIcon: Iconsax.home_1,
      route: '/home',
    ),
    NavItem(
      label: AppStrings.navChecklists,
      icon: Iconsax.clipboard_text,
      activeIcon: Iconsax.clipboard_tick,
      route: '/checklists',
    ),
    NavItem(
      label: AppStrings.navCreate,
      icon: Iconsax.add,
      route: '/create',
    ),
    NavItem(
      label: AppStrings.navTemplates,
      icon: Iconsax.category_copy,
      activeIcon: Iconsax.category,
      route: '/templates',
    ),
    NavItem(
      label: AppStrings.navProfile,
      icon: Iconsax.user_copy,
      activeIcon: Iconsax.user,
      route: '/profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          height: 68 + bottomPadding,
          padding: EdgeInsets.only(bottom: bottomPadding),
          decoration: BoxDecoration(
            // Liquid glass with subtle theme tint
            color: isDark
                ? Colors.white.withAlpha(12)
                : Colors.white.withAlpha(65),
            // Glass border only on top
            border: Border(
              top: BorderSide(
                color: isDark
                    ? AppColors.primary.withAlpha(30)
                    : Colors.white.withAlpha(180),
                width: 1,
              ),
            ),
            boxShadow: [
              // Theme colored shadow going up
              BoxShadow(
                color: AppColors.primaryDark.withAlpha(isDark ? 30 : 15),
                blurRadius: 24,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = currentIndex == index;
              final isCreateButton = index == 2;

              if (isCreateButton) {
                return _CreateButton(
                  onTap: () => onTap(index),
                  isSelected: isSelected,
                  isDark: isDark,
                );
              }

              return _NavItemWidget(
                item: item,
                isSelected: isSelected,
                onTap: () => onTap(index),
                isDark: isDark,
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItemWidget extends StatelessWidget {
  final NavItem item;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDark;

  const _NavItemWidget({
    required this.item,
    required this.isSelected,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    // Theme colored active state
    final activeColor = isDark ? AppColors.primary : AppColors.primaryDark;
    final inactiveColor = isDark
        ? Colors.white.withAlpha(140)
        : const Color(0xFF6B7280);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 60,
        height: 68,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon with theme colored glass background on selection
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                // Frosted pill with theme color
                color: isSelected
                    ? (isDark
                        ? AppColors.primary.withAlpha(25)
                        : AppColors.primaryDark.withAlpha(15))
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                border: isSelected
                    ? Border.all(
                        color: isDark
                            ? AppColors.primary.withAlpha(40)
                            : AppColors.primaryDark.withAlpha(25),
                        width: 1,
                      )
                    : null,
              ),
              child: Icon(
                isSelected ? (item.activeIcon ?? item.icon) : item.icon,
                size: 22,
                color: isSelected ? activeColor : inactiveColor,
              ),
            ),
            const SizedBox(height: 2),
            // Label with theme color
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? activeColor : inactiveColor,
                letterSpacing: -0.1,
              ),
              child: Text(item.label),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool isSelected;
  final bool isDark;

  const _CreateButton({
    required this.onTap,
    required this.isSelected,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          // Theme gradient
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primaryDark, AppColors.primary],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withAlpha(isSelected ? 100 : 70),
              blurRadius: isSelected ? 16 : 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Iconsax.add,
          size: 26,
          color: Colors.white,
        ),
      ),
    );
  }
}
