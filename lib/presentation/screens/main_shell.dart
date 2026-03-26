import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/permission_service.dart';
import '../../core/services/update_service.dart';
import '../providers/auth_provider.dart';
import '../widgets/common/bottom_nav_bar.dart';
import 'home_screen.dart';
import 'templates_screen.dart';
import 'profile_screen.dart';

/// MainShell wraps all main screens with a single bottom navigation bar.
/// Uses fade + scale animation for smooth tab switching.
class MainShell extends StatefulWidget {
  final int initialIndex;

  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with TickerProviderStateMixin {
  late int _currentIndex;
  int? _pendingIndex;
  late AnimationController _fadeOutController;
  late AnimationController _fadeInController;
  late Animation<double> _fadeInAnimation;
  late Animation<double> _scaleAnimation;

  // Popup animation
  late AnimationController _popupController;
  late Animation<double> _popupFade;
  late Animation<double> _popupScale;
  bool _isPopupVisible = false;
  bool _membershipDialogShown = false;

  // Screens: Home(0), Templates(1), Profile(2), Checklists(3)
  // Nav index 2 (Create) is intercepted by popup, not a tab
  final List<GlobalKey> _screenKeys = [
    GlobalKey(),
    GlobalKey(),
    GlobalKey(),
    GlobalKey(),
  ];

  // Map nav bar index to screen index (skip index 2 which is the popup)
  // Nav: Home(0), Checklists(1), Create(2-popup), Templates(3), Profile(4)
  // Home shows only in-progress, Checklists shows all with filters
  static const _navToScreen = {0: 0, 1: 3, 3: 1, 4: 2};
  static const _screenToNav = {0: 0, 1: 3, 2: 4, 3: 1};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;

    // Listen for membership changes and check for updates
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      // Check immediately if already loaded
      _checkMembership(authProvider);
      // Also listen for future changes
      authProvider.addListener(_onAuthChanged);
      // Check for Play Store updates
      UpdateService.checkAndPromptUpdate(context);
    });

    // Quick fade out
    _fadeOutController = AnimationController(
      duration: const Duration(milliseconds: 80),
      vsync: this,
      value: 1.0,
    );
    // Smooth fade in
    _fadeInController = AnimationController(
      duration: const Duration(milliseconds: 120),
      vsync: this,
      value: 1.0,
    );
    _fadeInAnimation = CurvedAnimation(
      parent: _fadeInController,
      curve: Curves.easeOutCubic,
    );
    _scaleAnimation = Tween<double>(begin: 0.97, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeInController,
        curve: Curves.easeOutCubic,
      ),
    );

    // Popup controller
    _popupController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    final curved = CurvedAnimation(
      parent: _popupController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _popupFade = curved;
    _popupScale = Tween<double>(begin: 0.85, end: 1.0).animate(curved);
  }

  @override
  void dispose() {
    context.read<AuthProvider>().removeListener(_onAuthChanged);
    _fadeOutController.dispose();
    _fadeInController.dispose();
    _popupController.dispose();
    super.dispose();
  }

  void _onAuthChanged() {
    final authProvider = context.read<AuthProvider>();
    _checkMembership(authProvider);
  }

  void _checkMembership(AuthProvider authProvider) {
    // Only check after membership has been fetched from API
    if (!authProvider.membershipChecked) return;
    // Only show dialog once
    if (_membershipDialogShown) return;
    // Show dialog only if truly no membership
    if (authProvider.hasNoMembership) {
      _membershipDialogShown = true;
      _showNoMembershipDialog();
    }
  }

  void _showNoMembershipDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.error.withAlpha(20),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: const Icon(
                  Iconsax.warning_2,
                  color: AppColors.error,
                  size: 32,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'No Access',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                PermissionService.noMembershipMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark
                      ? AppColors.darkTextMuted
                      : AppColors.lightTextMuted,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.read<AuthProvider>().logout();
                    Navigator.of(context).pushReplacementNamed('/login');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Log Out',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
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

  void _onNavTap(int navIndex) {
    // Intercept create button — toggle popup
    if (navIndex == 2) {
      _togglePopup();
      return;
    }

    // Close popup if open
    if (_isPopupVisible) _closePopup();

    final screenIndex = _navToScreen[navIndex];
    if (screenIndex == null || screenIndex == _currentIndex) return;
    if (_pendingIndex != null) return;

    _pendingIndex = screenIndex;

    _fadeOutController.reverse().then((_) {
      if (!mounted) return;
      setState(() {
        _currentIndex = _pendingIndex!;
        _pendingIndex = null;
      });
      _fadeOutController.value = 1.0;
      _fadeInController.value = 0.0;
      _fadeInController.forward();
    });
  }

  void _togglePopup() {
    // Check if user has permission to create checklist
    final authProvider = context.read<AuthProvider>();
    if (!authProvider.canCreateChecklist) {
      _showPermissionDeniedDialog(PermissionService.noPermissionToCreate);
      return;
    }

    if (_isPopupVisible) {
      _closePopup();
    } else {
      _openPopup();
    }
  }

  void _openPopup() {
    setState(() => _isPopupVisible = true);
    _popupController.forward();
  }

  void _closePopup() {
    _popupController.reverse().then((_) {
      if (mounted) setState(() => _isPopupVisible = false);
    });
  }

  void _switchToTab(int screenIndex) {
    if (screenIndex == _currentIndex) return;
    if (_pendingIndex != null) return;

    _pendingIndex = screenIndex;

    _fadeOutController.reverse().then((_) {
      if (!mounted) return;
      setState(() {
        _currentIndex = _pendingIndex!;
        _pendingIndex = null;
      });
      _fadeOutController.value = 1.0;
      _fadeInController.value = 0.0;
      _fadeInController.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // Screen content with fade + scale animation
          FadeTransition(
            opacity: _fadeInAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: IndexedStack(
                index: _currentIndex,
                children: [
                  HomeScreen(
                    key: _screenKeys[0],
                    showBottomNav: false,
                    onSwitchTab: _switchToTab,
                  ),
                  TemplatesScreen(key: _screenKeys[1], showBottomNav: false),
                  ProfileScreen(key: _screenKeys[2], showBottomNav: false),
                  HomeScreen(
                    key: _screenKeys[3],
                    showBottomNav: false,
                    onSwitchTab: _switchToTab,
                    isChecklistsMode: true,
                  ),
                ],
              ),
            ),
          ),

          // Blur overlay — only covers content area, NOT the nav bar
          if (_isPopupVisible)
            Positioned.fill(
              child: FadeTransition(
                opacity: _popupFade,
                child: GestureDetector(
                  onTap: _closePopup,
                  child: ClipRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        color: isDark
                            ? Colors.black.withAlpha(60)
                            : Colors.black.withAlpha(40),
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // Popup card — positioned above the nav bar
          if (_isPopupVisible)
            Positioned(
              bottom: MediaQuery.of(context).padding.bottom + 68 + 12 + 12 + 8,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _popupFade,
                child: ScaleTransition(
                  scale: _popupScale,
                  alignment: const Alignment(0.0, 1.0),
                  child: _CreatePopupCard(
                    isDark: isDark,
                    onStartScratch: () {
                      _closePopup();
                      Navigator.of(context).pushNamed('/create', arguments: {'method': 'blank'});
                    },
                    onAiGenerate: () {
                      _closePopup();
                      Navigator.of(context).pushNamed('/create', arguments: {'method': 'ai'});
                    },
                  ),
                ),
              ),
            ),

          // Floating bottom nav bar — always on top, never blurred
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: BottomNavBar(
              currentIndex: _screenToNav[_currentIndex] ?? 0,
              onTap: _onNavTap,
            ),
          ),
        ],
      ),
    );
  }
}

/// Popup card with arrow and two options
class _CreatePopupCard extends StatelessWidget {
  final bool isDark;
  final VoidCallback onStartScratch;
  final VoidCallback onAiGenerate;

  const _CreatePopupCard({
    required this.isDark,
    required this.onStartScratch,
    required this.onAiGenerate,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Card
          Container(
            width: 260,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark
                    ? AppColors.primary.withAlpha(30)
                    : AppColors.primary.withAlpha(15),
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withAlpha(80)
                      : AppColors.primaryDark.withAlpha(25),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
                BoxShadow(
                  color: AppColors.primary.withAlpha(isDark ? 15 : 8),
                  blurRadius: 60,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _CreateOption(
                  icon: Iconsax.edit_2,
                  label: 'Start from Scratch',
                  subtitle: 'Create a blank checklist',
                  color: AppColors.primary,
                  isDark: isDark,
                  onTap: onStartScratch,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Divider(
                    height: 1,
                    color: isDark
                        ? Colors.white.withAlpha(8)
                        : Colors.black.withAlpha(6),
                  ),
                ),
                _CreateOption(
                  icon: Iconsax.magic_star,
                  label: 'AI Generate',
                  subtitle: 'Let AI build it for you',
                  color: AppColors.info,
                  isDark: isDark,
                  onTap: onAiGenerate,
                ),
              ],
            ),
          ),

          // Arrow pointing down to FAB
          CustomPaint(
            size: const Size(20, 12),
            painter: _ArrowPainter(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderColor: isDark
                  ? AppColors.primary.withAlpha(30)
                  : AppColors.primary.withAlpha(15),
            ),
          ),
        ],
      ),
    );
  }
}

/// Single option row in the create popup
class _CreateOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _CreateOption({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            // Icon container
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withAlpha(isDark ? 50 : 35),
                    color.withAlpha(isDark ? 25 : 15),
                  ],
                ),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 14),
            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.darkTextMuted
                          : AppColors.lightTextMuted,
                    ),
                  ),
                ],
              ),
            ),
            // Arrow
            Icon(
              Iconsax.arrow_right_3,
              size: 16,
              color: isDark
                  ? AppColors.darkTextMuted
                  : AppColors.lightTextMuted,
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for the downward arrow pointing to FAB
class _ArrowPainter extends CustomPainter {
  final Color color;
  final Color borderColor;

  _ArrowPainter({required this.color, required this.borderColor});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();

    // Fill
    canvas.drawPath(path, Paint()..color = color);

    // Border lines (left and right edges only)
    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final borderPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0);
    canvas.drawPath(borderPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
