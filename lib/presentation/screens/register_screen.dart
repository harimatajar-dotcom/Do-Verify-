import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/utils/responsive.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _agreeToTerms = false;
  bool _isLoading = false;
  int _passwordStrength = 0;
  String? _nameError;
  String? _emailError;
  String? _passwordError;

  // Emerald theme colors matching the login screen
  static const Color _emeraldDark = Color(0xFF059669);
  static const Color _emeraldMain = Color(0xFF10B981);
  static const Color _emeraldLight = Color(0xFF34D399);

  // Animation controllers
  late AnimationController _waveController;
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_updatePasswordStrength);
    _initAnimations();
  }

  void _initAnimations() {
    // Wave animation - smooth infinite flow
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
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _waveController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  void _updatePasswordStrength() {
    final password = _passwordController.text;
    int strength = 0;

    if (password.length >= 6) strength++;
    if (password.length >= 8) strength++;
    if (RegExp(r'[A-Z]').hasMatch(password)) strength++;
    if (RegExp(r'[0-9]').hasMatch(password)) strength++;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) strength++;

    setState(() {
      _passwordStrength = strength > 4 ? 4 : strength;
    });
  }

  Color _getStrengthColor(int index) {
    if (index >= _passwordStrength) {
      return AppColors.gray300;
    }
    switch (_passwordStrength) {
      case 1:
        return AppColors.error;
      case 2:
        return AppColors.warning;
      case 3:
        return _emeraldDark;
      case 4:
        return AppColors.success;
      default:
        return AppColors.gray300;
    }
  }

  String _getStrengthText() {
    switch (_passwordStrength) {
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Strong';
      default:
        return '';
    }
  }

  void _handleRegister() async {
    setState(() {
      _nameError = null;
      _emailError = null;
      _passwordError = null;
    });

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    bool hasError = false;

    if (name.isEmpty) {
      setState(() => _nameError = 'Please enter your name');
      hasError = true;
    }

    if (email.isEmpty || !email.contains('@')) {
      setState(() => _emailError = 'Please enter a valid email address');
      hasError = true;
    }

    if (password.length < 6) {
      setState(() => _passwordError = 'Password must be at least 6 characters');
      hasError = true;
    }

    if (!_agreeToTerms) {
      _showToast('Please agree to the Terms of Service');
      hasError = true;
    }

    if (hasError) return;

    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.register(name, email, password);

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (success) {
      _showToast('Account created successfully!');
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/main');
    } else {
      _showToast(authProvider.error ?? 'Registration failed. Please try again.');
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        ),
      ),
    );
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
        color: isDark ? AppColors.darkBackground : Colors.white,
        child: Stack(
          children: [
            // Top wave decoration only
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: AnimatedBuilder(
                animation: _waveController,
                builder: (context, child) {
                  return CustomPaint(
                    size: Size(size.width, 200),
                    painter: _TopWavePainter(
                      animationValue: _waveController.value,
                      isDark: isDark,
                    ),
                  );
                },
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
                      SizedBox(height: r.h(50)),
                      _buildLogo(r),
                      SizedBox(height: r.h(24)),
                      Text(
                        'Create Account',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: r.sp(26),
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.darkTextPrimary : const Color(0xFF1F2937),
                        ),
                      ),
                      SizedBox(height: r.h(8)),
                      Text(
                        'Sign up to get started with Do Verify',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: r.sp(14),
                          color: isDark ? AppColors.darkTextMuted : const Color(0xFF6B7280),
                        ),
                      ),
                      SizedBox(height: r.h(28)),
                      // Name field
                      _buildLabel('Full Name', isDark, r),
                      SizedBox(height: r.h(8)),
                      _buildNameField(isDark, r),
                      if (_nameError != null) ...[
                        SizedBox(height: r.h(6)),
                        Text(
                          _nameError!,
                          style: TextStyle(fontSize: r.sp(12), color: Colors.red),
                        ),
                      ],
                      SizedBox(height: r.h(16)),
                      // Email field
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
                      SizedBox(height: r.h(16)),
                      // Password field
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
                      SizedBox(height: r.h(10)),
                      // Password strength indicator
                      _buildPasswordStrengthIndicator(isDark, r),
                      SizedBox(height: r.h(16)),
                      // Terms checkbox
                      _buildTermsCheckbox(isDark, r),
                      SizedBox(height: r.h(24)),
                      // Sign up button
                      _buildSignUpButton(r, isDark),
                      SizedBox(height: r.h(28)),
                      // Sign in link
                      _buildSignInRow(isDark, r),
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

  Widget _buildNameField(bool isDark, Responsive r) {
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
      controller: _nameController,
      style: TextStyle(
        fontSize: r.sp(15),
        color: isDark ? AppColors.darkTextPrimary : const Color(0xFF1F2937),
      ),
      decoration: InputDecoration(
        hintText: 'Enter your full name',
        hintStyle: TextStyle(
          color: isDark ? AppColors.darkTextMuted : const Color(0xFF9CA3AF),
          fontSize: r.sp(15),
        ),
        filled: true,
        fillColor: isDark
            ? AppColors.darkSurface.withAlpha(230)
            : const Color(0xFFECFDF5).withAlpha(230),
        border: normalBorder,
        enabledBorder: _nameError != null ? errorBorder : normalBorder,
        focusedBorder: _nameError != null ? errorBorder : OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: _emeraldDark, width: 1.5),
        ),
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder,
        contentPadding: EdgeInsets.symmetric(horizontal: r.w(16), vertical: r.h(16)),
        prefixIcon: Padding(
          padding: EdgeInsets.only(left: r.w(16), right: r.w(12)),
          child: Icon(
            Icons.person_outline_rounded,
            color: _nameError != null
                ? Colors.red
                : (isDark ? AppColors.darkTextMuted : const Color(0xFF9CA3AF)),
            size: r.w(20),
          ),
        ),
        prefixIconConstraints: BoxConstraints(minWidth: r.w(48)),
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
            : const Color(0xFFECFDF5).withAlpha(230),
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
        hintText: 'Create a password',
        hintStyle: TextStyle(
          color: isDark ? AppColors.darkTextMuted : const Color(0xFF9CA3AF),
          fontSize: r.sp(15),
        ),
        filled: true,
        fillColor: isDark
            ? AppColors.darkSurface.withAlpha(230)
            : const Color(0xFFECFDF5).withAlpha(230),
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
            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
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

  Widget _buildPasswordStrengthIndicator(bool isDark, Responsive r) {
    if (_passwordController.text.isEmpty) return const SizedBox.shrink();

    return Row(
      children: [
        Expanded(
          child: Row(
            children: List.generate(4, (index) {
              return Expanded(
                child: Container(
                  height: r.h(4),
                  margin: EdgeInsets.only(right: index < 3 ? r.w(4) : 0),
                  decoration: BoxDecoration(
                    color: _getStrengthColor(index),
                    borderRadius: BorderRadius.circular(r.r(2)),
                  ),
                ),
              );
            }),
          ),
        ),
        SizedBox(width: r.w(12)),
        Text(
          _getStrengthText(),
          style: TextStyle(
            fontSize: r.sp(12),
            fontWeight: FontWeight.w500,
            color: _getStrengthColor(_passwordStrength - 1),
          ),
        ),
      ],
    );
  }

  Widget _buildTermsCheckbox(bool isDark, Responsive r) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: r.w(20),
          height: r.w(20),
          child: Checkbox(
            value: _agreeToTerms,
            onChanged: (value) => setState(() => _agreeToTerms = value ?? false),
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
        SizedBox(width: r.w(12)),
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _agreeToTerms = !_agreeToTerms),
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: r.sp(13),
                  color: isDark ? AppColors.darkTextSecondary : const Color(0xFF6B7280),
                ),
                children: [
                  const TextSpan(text: 'I agree to the '),
                  TextSpan(
                    text: 'Terms of Service',
                    style: TextStyle(
                      color: _emeraldDark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const TextSpan(text: ' and '),
                  TextSpan(
                    text: 'Privacy Policy',
                    style: TextStyle(
                      color: _emeraldDark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSignUpButton(Responsive r, bool isDark) {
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
              onTap: _isLoading ? null : _handleRegister,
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
                        'Create Account',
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

  Widget _buildSignInRow(bool isDark, Responsive r) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account? ',
          style: TextStyle(
            fontSize: r.sp(14),
            color: isDark ? AppColors.darkTextMuted : const Color(0xFF6B7280),
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Text(
            'Sign In',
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

// Top wave painter - same style as login screen
class _TopWavePainter extends CustomPainter {
  final double animationValue;
  final bool isDark;

  _TopWavePainter({
    required this.animationValue,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    const emeraldDark = Color(0xFF059669);
    const emeraldMain = Color(0xFF10B981);
    const emeraldLight = Color(0xFF34D399);

    final phase = animationValue * 2 * math.pi;

    // First wave layer (back)
    final path1 = Path();
    path1.moveTo(0, 0);
    path1.lineTo(0, size.height * 0.6);

    for (double x = 0; x <= size.width; x += 1) {
      final y = size.height * 0.6 +
          math.sin((x / size.width * 2 * math.pi) + phase) * 20 +
          math.sin((x / size.width * 4 * math.pi) + phase * 2) * 10;
      path1.lineTo(x, y);
    }

    path1.lineTo(size.width, 0);
    path1.close();

    paint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        isDark ? emeraldDark.withAlpha(51) : emeraldDark.withAlpha(38),
        isDark ? emeraldMain.withAlpha(25) : emeraldMain.withAlpha(20),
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
          math.cos((x / size.width * 3 * math.pi) + phase) * 8;
      path2.lineTo(x, y);
    }

    path2.lineTo(size.width, 0);
    path2.close();

    paint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        isDark ? emeraldLight.withAlpha(38) : emeraldLight.withAlpha(30),
        isDark ? emeraldDark.withAlpha(13) : emeraldDark.withAlpha(10),
      ],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant _TopWavePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
