import 'dart:math' as math;
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../data/services/auth_service.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;
  String? _emailError;
  String? _passwordError;

  // Emerald theme colors (Do Verify Design System)
  static const Color _emeraldDark = Color(0xFF059669);  // emerald-600
  static const Color _emeraldMain = Color(0xFF10B981);  // emerald-500
  static const Color _emeraldLight = Color(0xFF34D399); // emerald-400

  // Animation controllers
  late AnimationController _waveController;
  late AnimationController _shimmerController;

  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _loadRememberMe();
  }

  Future<void> _loadRememberMe() async {
    final rememberMe = await _authService.getRememberMe();
    final savedEmail = await _authService.getSavedEmail();
    final savedPassword = await _authService.getSavedPassword();

    debugPrint('🔐 ========== LOADING REMEMBER ME ==========');
    debugPrint('🔐 Remember Me: $rememberMe');
    debugPrint('📧 Saved Email: $savedEmail');
    debugPrint('🔑 Saved Password: ${savedPassword != null ? "***" : "null"}');
    debugPrint('🔐 ==========================================');

    if (mounted) {
      setState(() {
        _rememberMe = rememberMe;
        if (savedEmail != null && savedEmail.isNotEmpty) {
          _emailController.text = savedEmail;
          debugPrint('✅ Email set to field');
        }
        if (savedPassword != null && savedPassword.isNotEmpty) {
          _passwordController.text = savedPassword;
          debugPrint('✅ Password set to field');
        }
      });
    }
  }

  void _initAnimations() {
    // Wave animation - smooth infinite flow (longer duration = smoother)
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    // Shimmer animation for subtle glow effects
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _waveController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _handleLogin() async {
    setState(() {
      _emailError = null;
      _passwordError = null;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    bool hasError = false;

    if (email.isEmpty || !email.contains('@')) {
      setState(() => _emailError = 'Please enter a valid email address');
      hasError = true;
    }

    if (password.isEmpty || password.length < 6) {
      setState(() => _passwordError = 'Password must be at least 6 characters');
      hasError = true;
    }

    if (hasError) return;

    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.login(email, password);

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (success) {
      // Save Remember Me preference with credentials
      debugPrint('🔐 ========== SAVING CREDENTIALS ==========');
      debugPrint('🔐 Remember Me checked: $_rememberMe');
      debugPrint('📧 Email to save: $email');
      debugPrint('🔑 Password to save: ***');
      await _authService.saveRememberMe(_rememberMe, email, password);
      debugPrint('✅ Credentials saved successfully');
      debugPrint('🔐 ==========================================');
      _showToast('Login successful!');
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/main');
    } else {
      _showToast(authProvider.error ?? 'Login failed. Please try again.');
    }
  }

  void _handleForgotPassword() {
    final email = _emailController.text.trim();
    if (email.isNotEmpty && email.contains('@')) {
      _showToast('Password reset link sent to $email');
    } else {
      _showToast('Please enter your email first');
    }
  }

  OverlayEntry? _overlayEntry;

  void _showToast(String message) {
    // Remove existing toast if any
    _overlayEntry?.remove();
    _overlayEntry = null;

    _overlayEntry = OverlayEntry(
      builder: (context) => _TopToast(
        message: message,
        onDismiss: () {
          _overlayEntry?.remove();
          _overlayEntry = null;
        },
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final r = context.responsive;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.82, 1.0], // White until 82%, then color for bottom wave area only
            colors: isDark
                ? [
                    AppColors.darkBackground,
                    AppColors.darkBackground,
                    const Color(0xFF059669).withAlpha(80), // emerald-600
                  ]
                : [
                    Colors.white,
                    Colors.white,
                    const Color(0xFF10B981).withAlpha(65), // emerald-500
                  ],
          ),
        ),
        child: Stack(
        children: [
          // Top wave decoration
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _waveController,
              builder: (context, child) {
                return CustomPaint(
                  size: Size(size.width, 200),
                  painter: WavePainter(
                    animationValue: _waveController.value,
                    isDark: isDark,
                    isTop: true,
                  ),
                );
              },
            ),
          ),

          // Bottom wave decoration - fills entire bottom portion
          Positioned.fill(
            top: size.height * 0.80, // Start from 80% down the screen
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _waveController,
                builder: (context, child) {
                  return Container(
                    width: double.infinity,
                    height: double.infinity,
                    child: CustomPaint(
                      painter: BottomWavePainter(
                        animationValue: _waveController.value,
                        isDark: isDark,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: r.w(24)),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: r.h(60)),
                    _buildLogo(r),
                    SizedBox(height: r.h(28)),
                    Text(
                      'Welcome Back',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: r.sp(26),
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.darkTextPrimary : const Color(0xFF1F2937),
                      ),
                    ),
                    SizedBox(height: r.h(8)),
                    Text(
                      'Log in to continue with Do Verify',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: r.sp(14),
                        color: isDark ? AppColors.darkTextMuted : const Color(0xFF6B7280),
                      ),
                    ),
                    SizedBox(height: r.h(36)),
                    _buildLabel('Email', isDark, r),
                    SizedBox(height: r.h(8)),
                    _buildEmailField(isDark, r),
                    if (_emailError != null) ...[
                      SizedBox(height: r.h(6)),
                      Text(
                        _emailError!,
                        style: TextStyle(fontSize: r.sp(12), color: Colors.red),
                      ),
                    ],
                    SizedBox(height: r.h(20)),
                    _buildLabel('Password', isDark, r),
                    SizedBox(height: r.h(8)),
                    _buildPasswordField(isDark, r),
                    if (_passwordError != null) ...[
                      SizedBox(height: r.h(6)),
                      Text(
                        _passwordError!,
                        style: TextStyle(fontSize: r.sp(12), color: Colors.red),
                      ),
                    ],
                    SizedBox(height: r.h(16)),
                    _buildRememberForgotRow(isDark, r),
                    SizedBox(height: r.h(28)),
                    _buildSignInButton(r, isDark),
                    SizedBox(height: r.h(32)),
                    // _buildSignUpRow(isDark, r),
                    SizedBox(height: r.h(40)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildLogo(Responsive r) {
    return Center(
      child: AnimatedBuilder(
        animation: _shimmerController,
        builder: (context, child) {
          return Container(
            width: r.w(80),
            height: r.w(80),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(_emeraldDark, _emeraldMain, _shimmerController.value * 0.5)!,
                  Color.lerp(_emeraldLight, _emeraldDark, _shimmerController.value * 0.5)!,
                ],
              ),
              borderRadius: BorderRadius.circular(r.r(20)),
              boxShadow: [
                BoxShadow(
                  color: _emeraldDark.withAlpha((76 + (25 * _shimmerController.value)).toInt()),
                  blurRadius: r.w(24 + 4 * _shimmerController.value),
                  offset: Offset(0, r.h(8)),
                ),
              ],
            ),
            child: Icon(
              Icons.check_rounded,
              size: r.w(44),
              color: Colors.white,
            ),
          );
        },
      ),
    );
  }

  Widget _buildLabel(String text, bool isDark, Responsive r) {
    return Text(
      text,
      style: TextStyle(
        fontSize: r.sp(14),
        fontWeight: FontWeight.w600,
        color: isDark ? AppColors.darkTextPrimary : const Color(0xFF374151),
      ),
    );
  }

  Widget _buildEmailField(bool isDark, Responsive r) {
    final borderRadius = BorderRadius.circular(r.r(26));
    final normalBorder = OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(
        color: isDark ? AppColors.darkBorder : const Color(0xFFE5E7EB),
        width: 1,
      ),
    );
    final errorBorder = OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: const BorderSide(color: Colors.red, width: 1.5),
    );

    return TextField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      style: TextStyle(
        fontSize: r.sp(15),
        color: isDark ? AppColors.darkTextPrimary : const Color(0xFF1F2937),
      ),
      decoration: InputDecoration(
        hintText: 'Enter your email',
        hintStyle: TextStyle(
          color: isDark ? AppColors.darkTextMuted : const Color(0xFF9CA3AF),
          fontSize: r.sp(15),
        ),
        filled: true,
        fillColor: isDark
            ? AppColors.darkSurface.withAlpha(230)
            : const Color(0xFFECFDF5).withAlpha(230), // emerald-50
        border: normalBorder,
        enabledBorder: _emailError != null ? errorBorder : normalBorder,
        focusedBorder: _emailError != null ? errorBorder : OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: _emeraldDark, width: 1.5),
        ),
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder,
        contentPadding: EdgeInsets.symmetric(horizontal: r.w(16), vertical: r.h(16)),
        prefixIcon: Padding(
          padding: EdgeInsets.only(left: r.w(16), right: r.w(12)),
          child: Icon(
            Icons.email_outlined,
            color: _emailError != null
                ? Colors.red
                : (isDark ? AppColors.darkTextMuted : const Color(0xFF9CA3AF)),
            size: r.w(20),
          ),
        ),
        prefixIconConstraints: BoxConstraints(minWidth: r.w(48)),
      ),
    );
  }

  Widget _buildPasswordField(bool isDark, Responsive r) {
    final borderRadius = BorderRadius.circular(r.r(26));
    final normalBorder = OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(
        color: isDark ? AppColors.darkBorder : const Color(0xFFE5E7EB),
        width: 1,
      ),
    );
    final errorBorder = OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: const BorderSide(color: Colors.red, width: 1.5),
    );

    return TextField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      style: TextStyle(
        fontSize: r.sp(15),
        color: isDark ? AppColors.darkTextPrimary : const Color(0xFF1F2937),
      ),
      decoration: InputDecoration(
        hintText: 'Enter your password',
        hintStyle: TextStyle(
          color: isDark ? AppColors.darkTextMuted : const Color(0xFF9CA3AF),
          fontSize: r.sp(15),
        ),
        filled: true,
        fillColor: isDark
            ? AppColors.darkSurface.withAlpha(230)
            : const Color(0xFFECFDF5).withAlpha(230), // emerald-50
        border: normalBorder,
        enabledBorder: _passwordError != null ? errorBorder : normalBorder,
        focusedBorder: _passwordError != null ? errorBorder : OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: _emeraldDark, width: 1.5),
        ),
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder,
        contentPadding: EdgeInsets.symmetric(horizontal: r.w(16), vertical: r.h(16)),
        prefixIcon: Padding(
          padding: EdgeInsets.only(left: r.w(16), right: r.w(12)),
          child: Icon(
            Icons.lock_outline_rounded,
            color: _passwordError != null
                ? Colors.red
                : (isDark ? AppColors.darkTextMuted : const Color(0xFF9CA3AF)),
            size: r.w(20),
          ),
        ),
        prefixIconConstraints: BoxConstraints(minWidth: r.w(48)),
        suffixIcon: Padding(
          padding: EdgeInsets.only(right: r.w(8)),
          child: IconButton(
            onPressed: _togglePasswordVisibility,
            icon: Icon(
              _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              color: _passwordError != null ? Colors.red : _emeraldDark,
              size: r.w(20),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRememberForgotRow(bool isDark, Responsive r) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            SizedBox(
              width: r.w(20),
              height: r.w(20),
              child: Checkbox(
                value: _rememberMe,
                onChanged: (value) => setState(() => _rememberMe = value ?? false),
                activeColor: _emeraldDark,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
                side: BorderSide(
                  color: isDark ? AppColors.darkTextMuted : const Color(0xFF9CA3AF),
                  width: 1.5,
                ),
              ),
            ),
            SizedBox(width: r.w(8)),
            Text(
              'Remember me',
              style: TextStyle(
                fontSize: r.sp(13),
                color: isDark ? AppColors.darkTextSecondary : const Color(0xFF6B7280),
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: _handleForgotPassword,
          child: Text(
            'Forgot password?',
            style: TextStyle(
              fontSize: r.sp(13),
              fontWeight: FontWeight.w500,
              color: _emeraldDark,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSignInButton(Responsive r, bool isDark) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Container(
          height: r.h(52),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [_emeraldDark, _emeraldMain, _emeraldLight],
              stops: [
                0.0,
                0.5 + (_shimmerController.value * 0.1),
                1.0,
              ],
            ),
            borderRadius: BorderRadius.circular(r.r(26)),
            boxShadow: [
              BoxShadow(
                color: _emeraldDark.withAlpha(102),
                blurRadius: r.w(16),
                offset: Offset(0, r.h(6)),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _isLoading ? null : _handleLogin,
              borderRadius: BorderRadius.circular(r.r(26)),
              child: Center(
                child: _isLoading
                    ? SizedBox(
                        width: r.w(22),
                        height: r.w(22),
                        child: const CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        'Log In',
                        style: TextStyle(
                          fontSize: r.sp(16),
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSignUpRow(bool isDark, Responsive r) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account? ",
          style: TextStyle(
            fontSize: r.sp(14),
            color: isDark ? AppColors.darkTextMuted : const Color(0xFF6B7280),
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.of(context).pushNamed('/register'),
          child: Text(
            'Sign Up',
            style: TextStyle(
              fontSize: r.sp(14),
              fontWeight: FontWeight.w600,
              color: _emeraldDark,
            ),
          ),
        ),
      ],
    );
  }
}

// Custom wave painter for smooth flowing waves
class WavePainter extends CustomPainter {
  final double animationValue;
  final bool isDark;
  final bool isTop;

  WavePainter({
    required this.animationValue,
    required this.isDark,
    required this.isTop,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Colors for gradient - Emerald theme
    const emeraldDark = Color(0xFF059669);
    const emeraldMain = Color(0xFF10B981);
    const emeraldLight = Color(0xFF34D399);

    if (isTop) {
      // Top waves - flowing down
      _drawTopWaves(canvas, size, paint, emeraldDark, emeraldMain, emeraldLight);
    } else {
      // Bottom waves - flowing up
      _drawBottomWaves(canvas, size, paint, emeraldDark, emeraldMain, emeraldLight);
    }
  }

  void _drawTopWaves(Canvas canvas, Size size, Paint paint, Color c1, Color c2, Color c3) {
    // Use 2*pi*animationValue for seamless looping (sin(0) = sin(2π))
    final phase = animationValue * 2 * math.pi;

    // First wave layer (back)
    final path1 = Path();
    path1.moveTo(0, 0);
    path1.lineTo(0, size.height * 0.6);

    for (double x = 0; x <= size.width; x += 1) {
      final y = size.height * 0.6 +
          math.sin((x / size.width * 2 * math.pi) + phase) * 20 +
          math.sin((x / size.width * 4 * math.pi) + phase * 2) * 10; // Integer multiplier (2)
      path1.lineTo(x, y);
    }

    path1.lineTo(size.width, 0);
    path1.close();

    paint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        isDark ? c1.withAlpha(51) : c1.withAlpha(38),
        isDark ? c2.withAlpha(25) : c2.withAlpha(20),
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(path1, paint);

    // Second wave layer (front)
    final path2 = Path();
    path2.moveTo(0, 0);
    path2.lineTo(0, size.height * 0.4);

    for (double x = 0; x <= size.width; x += 1) {
      final y = size.height * 0.4 +
          math.sin((x / size.width * 2 * math.pi) + phase + math.pi / 2) * 15 +
          math.cos((x / size.width * 3 * math.pi) + phase) * 8; // Same phase, no fractional multiplier
      path2.lineTo(x, y);
    }

    path2.lineTo(size.width, 0);
    path2.close();

    paint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        isDark ? c3.withAlpha(38) : c3.withAlpha(30),
        isDark ? c1.withAlpha(13) : c1.withAlpha(10),
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(path2, paint);
  }

  void _drawBottomWaves(Canvas canvas, Size size, Paint paint, Color c1, Color c2, Color c3) {
    // Use 2*pi*animationValue for seamless looping
    final phase = animationValue * 2 * math.pi;

    // First wave layer (back)
    final path1 = Path();
    path1.moveTo(0, size.height);
    path1.lineTo(0, size.height * 0.4);

    for (double x = 0; x <= size.width; x += 1) {
      final y = size.height * 0.4 +
          math.sin((x / size.width * 2 * math.pi) - phase) * 20 +
          math.cos((x / size.width * 3 * math.pi) - phase) * 12; // Same phase, no fractional multiplier
      path1.lineTo(x, y);
    }

    path1.lineTo(size.width, size.height);
    path1.close();

    paint.shader = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [
        isDark ? c2.withAlpha(51) : c2.withAlpha(38),
        isDark ? c3.withAlpha(25) : c3.withAlpha(20),
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(path1, paint);

    // Second wave layer (front)
    final path2 = Path();
    path2.moveTo(0, size.height);
    path2.lineTo(0, size.height * 0.6);

    for (double x = 0; x <= size.width; x += 1) {
      final y = size.height * 0.6 +
          math.sin((x / size.width * 2 * math.pi) - phase + math.pi / 3) * 15 +
          math.sin((x / size.width * 4 * math.pi) - phase * 2) * 8; // Integer multiplier (2)
      path2.lineTo(x, y);
    }

    path2.lineTo(size.width, size.height);
    path2.close();

    paint.shader = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [
        isDark ? c1.withAlpha(38) : c1.withAlpha(30),
        isDark ? c2.withAlpha(13) : c2.withAlpha(10),
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant WavePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

// Separate painter for bottom wave - simple animated waves with seamless looping
class BottomWavePainter extends CustomPainter {
  final double animationValue;
  final bool isDark;

  BottomWavePainter({
    required this.animationValue,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const emeraldMain = Color(0xFF10B981);
    const emeraldLight = Color(0xFF34D399);

    // Use 2*pi*animationValue for seamless looping (sin(0) = sin(2π))
    final phase = animationValue * 2 * math.pi;

    // First wave (back layer)
    final paint1 = Paint()..style = PaintingStyle.fill;
    paint1.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        isDark ? emeraldLight.withAlpha(40) : emeraldLight.withAlpha(35),
        isDark ? emeraldMain.withAlpha(70) : emeraldMain.withAlpha(60),
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path1 = Path();
    path1.moveTo(0, 20);
    for (double x = 0; x <= size.width; x += 1) {
      final y = 20 +
          math.sin((x / size.width * 2 * math.pi) - phase) * 15 +
          math.cos((x / size.width * 3 * math.pi) - phase) * 10;
      path1.lineTo(x, y);
    }
    path1.lineTo(size.width, size.height + 10);
    path1.lineTo(0, size.height + 10);
    path1.close();
    canvas.drawPath(path1, paint1);

    // Second wave (front layer) - starts at 40% of wave area
    final paint2 = Paint()..style = PaintingStyle.fill;
    paint2.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        isDark ? emeraldMain.withAlpha(50) : emeraldMain.withAlpha(45),
        isDark ? emeraldMain.withAlpha(80) : emeraldMain.withAlpha(70),
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path2 = Path();
    final baseY2 = size.height * 0.4; // 40% of wave area
    // Start from the actual wave position at x=0
    double startY = baseY2 + math.sin(-phase + math.pi / 3) * 12 + math.sin(-phase * 2) * 6;
    path2.moveTo(0, startY);
    for (double x = 0; x <= size.width; x += 1) {
      final y = baseY2 +
          math.sin((x / size.width * 2 * math.pi) - phase + math.pi / 3) * 12 +
          math.sin((x / size.width * 4 * math.pi) - phase * 2) * 6;
      path2.lineTo(x, y);
    }
    path2.lineTo(size.width, size.height + 10);
    path2.lineTo(0, size.height + 10);
    path2.close();
    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(covariant BottomWavePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

/// Custom top toast with smooth slide animation
class _TopToast extends StatefulWidget {
  final String message;
  final VoidCallback onDismiss;

  const _TopToast({
    required this.message,
    required this.onDismiss,
  });

  @override
  State<_TopToast> createState() => _TopToastState();
}

class _TopToastState extends State<_TopToast> with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _scaleController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _floatAnimation;

  // Theme colors
  static const Color _emeraldDark = Color(0xFF1D4ED8);
  static const Color _emeraldMain = Color(0xFF2563EB);
  static const Color _emeraldLight = Color(0xFF3B82F6);

  @override
  void initState() {
    super.initState();

    // Main slide controller with spring curve
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    // Subtle floating animation
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    // Slide from top with elastic bounce
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.elasticOut,
    ));

    // Fade in
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    ));

    // Scale pop effect
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.elasticOut,
    ));

    // Subtle floating bob animation
    _floatAnimation = Tween<double>(
      begin: -3.0,
      end: 3.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));

    _slideController.forward();
    _scaleController.repeat(reverse: true);

    // Auto dismiss after 3.5 seconds
    Future.delayed(const Duration(milliseconds: 3500), () {
      if (mounted) {
        _dismiss();
      }
    });
  }

  void _dismiss() async {
    _scaleController.stop();
    await _slideController.reverse();
    widget.onDismiss();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return AnimatedBuilder(
      animation: Listenable.merge([_slideController, _scaleController]),
      builder: (context, child) {
        return Positioned(
          top: topPadding + 16 + _floatAnimation.value,
          left: 20,
          right: 20,
          child: SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Material(
                  color: Colors.transparent,
                  child: GestureDetector(
                    onTap: _dismiss,
                    onVerticalDragEnd: (details) {
                      if (details.velocity.pixelsPerSecond.dy < 0) {
                        _dismiss();
                      }
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                          decoration: BoxDecoration(
                            // Liquid glass gradient - very transparent
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              stops: const [0.0, 0.3, 0.6, 1.0],
                              colors: [
                                Colors.white.withAlpha(90),
                                _emeraldMain.withAlpha(70),
                                _emeraldLight.withAlpha(60),
                                Colors.white.withAlpha(50),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            // Glass edge highlight
                            border: Border.all(
                              color: Colors.white.withAlpha(150),
                              width: 1.5,
                            ),
                            boxShadow: [
                              // Outer glow
                              BoxShadow(
                                color: _emeraldLight.withAlpha(50),
                                blurRadius: 40,
                                spreadRadius: 0,
                                offset: const Offset(0, 15),
                              ),
                              // Inner subtle shadow
                              BoxShadow(
                                color: Colors.black.withAlpha(20),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              // Top shine reflection
                              Positioned(
                                top: -20,
                                left: 20,
                                right: 20,
                                child: Container(
                                  height: 30,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.white.withAlpha(60),
                                        Colors.white.withAlpha(0),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              ),
                              // Content
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withAlpha(40),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.info_outline_rounded,
                                      color: Colors.white.withAlpha(230),
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Flexible(
                                    child: Text(
                                      widget.message,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white.withAlpha(240),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.2,
                                        shadows: [
                                          Shadow(
                                            color: _emeraldDark.withAlpha(100),
                                            blurRadius: 10,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
