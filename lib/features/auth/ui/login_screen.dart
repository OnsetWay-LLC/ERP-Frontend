// ignore_for_file: deprecated_member_use

import 'dart:math' as math;
import 'package:erp_system/constitem/const_colors.dart';
import 'package:erp_system/core/widgets/app_widgets.dart';
import 'package:erp_system/features/auth/cubit/auth_cubit.dart';
import 'package:erp_system/features/auth/cubit/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ── Colors ────────────────────────────────────────────────────────────────────
const Color _kBg = Color(0xFF02101F);
const Color _kNavy1 = Color(0xCC0D3D6B);
const Color _kNavy2 = Color(0xAA082F55);
const Color _kAccent = Color(0xFF8CD4E6);
const Color _kAccent2 = Color(0xFF7BBDE8);
const double _kRadius = 28.0;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  // ── Tab state ──────────────────────────────────────────────────────────────
  bool _isLogin = true;

  // ── Login controllers ──────────────────────────────────────────────────────
  final _loginKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _showPass = false;

  // ── Sign-up controllers ────────────────────────────────────────────────────
  final _signupKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _suEmailCtrl = TextEditingController();
  final _suPassCtrl = TextEditingController();
  final _suConfirmCtrl = TextEditingController();
  bool _showSuPass = false;
  bool _showSuConfirm = false;

  // ── Animation controllers ──────────────────────────────────────────────────
  late final AnimationController _orbitCtrl; // rotating orbit ring
  late final AnimationController _pulseCtrl; // logo glow pulse
  late final AnimationController _floatCtrl; // floating particles
  late final AnimationController _switchCtrl; // form switch slide

  late final Animation<double> _switchAnim;

  @override
  void initState() {
    super.initState();

    _orbitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
    _switchCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _switchAnim = CurvedAnimation(
      parent: _switchCtrl,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _orbitCtrl.dispose();
    _pulseCtrl.dispose();
    _floatCtrl.dispose();
    _switchCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _nameCtrl.dispose();
    _suEmailCtrl.dispose();
    _suPassCtrl.dispose();
    _suConfirmCtrl.dispose();
    super.dispose();
  }

  void _switchTab(bool toLogin) {
    if (_isLogin == toLogin) return;
    setState(() => _isLogin = toLogin);
    _switchCtrl.forward(from: 0);
  }

  void _submitLogin() {
    if (!_loginKey.currentState!.validate()) return;
    context.read<AuthCubit>().login(
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text,
    );
  }

  void _submitSignup() {
    if (!_signupKey.currentState!.validate()) return;
    context.read<AuthCubit>().signup(
      name: _nameCtrl.text.trim(),
      email: _suEmailCtrl.text.trim(),
      password: _suPassCtrl.text,
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: BlocListener<AuthCubit, AuthState>(
        listener: _handleState,
        child: Stack(
          children: [
            // Animated floating particles background
            ..._buildParticles(),

            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, child) => Opacity(
                    opacity: v,
                    child: Transform.translate(
                      offset: Offset(0, 50 * (1 - v)),
                      child: child,
                    ),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(_kRadius),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [_kNavy1, _kNavy2],
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0xBB000000),
                            blurRadius: 80,
                            offset: Offset(0, 35),
                          ),
                          BoxShadow(
                            color: Color(0x1A7BBDE8),
                            blurRadius: 60,
                            offset: Offset(0, -8),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // ── Left decorative panel ──────────────────
                                Expanded(
                                  flex: 5,
                                  child: _LeftPanel(
                                    isLogin: _isLogin,
                                    onSwitchTab: _switchTab,
                                    orbitCtrl: _orbitCtrl,
                                    floatCtrl: _floatCtrl,
                                  ),
                                ),

                                // Vertical divider
                                Container(
                                  width: 1,
                                  color: Colors.white.withOpacity(0.07),
                                ),

                                // ── Right form panel ───────────────────────
                                Expanded(
                                  flex: 7,
                                  child: Padding(
                                    padding: const EdgeInsets.all(
                                      AppSpacing.h1,
                                    ),
                                    child: BlocBuilder<AuthCubit, AuthState>(
                                      builder: (ctx, state) {
                                        final loading = state is AuthLoading;
                                        return Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            // Animated logo
                                            _PremiumLogo(
                                              pulseCtrl: _pulseCtrl,
                                              orbitCtrl: _orbitCtrl,
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.xl,
                                            ),

                                            // Title
                                            AnimatedSwitcher(
                                              duration: const Duration(
                                                milliseconds: 300,
                                              ),
                                              child: Column(
                                                key: ValueKey(_isLogin),
                                                children: [
                                                  Text(
                                                    _isLogin
                                                        ? 'تسجيل الدخول'
                                                        : 'إنشاء حساب جديد',
                                                    style: const TextStyle(
                                                      fontSize: AppTypography
                                                          .headingMd,
                                                      fontWeight:
                                                          AppTypography.bold,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    height: AppSpacing.xxs,
                                                  ),
                                                  Text(
                                                    'ONSETWAY — SMART ERP SYSTEM',
                                                    style: TextStyle(
                                                      fontSize:
                                                          AppTypography.labelSm,
                                                      color: _kAccent
                                                          .withOpacity(0.65),
                                                      letterSpacing: 1.8,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.xxl,
                                            ),

                                            // Animated form
                                            AnimatedSwitcher(
                                              duration: const Duration(
                                                milliseconds: 400,
                                              ),
                                              switchInCurve:
                                                  Curves.easeOutCubic,
                                              switchOutCurve: Curves.easeIn,
                                              transitionBuilder:
                                                  (
                                                    child,
                                                    anim,
                                                  ) => FadeTransition(
                                                    opacity: anim,
                                                    child: SlideTransition(
                                                      position: Tween<Offset>(
                                                        begin: Offset(
                                                          _isLogin
                                                              ? -0.05
                                                              : 0.05,
                                                          0,
                                                        ),
                                                        end: Offset.zero,
                                                      ).animate(anim),
                                                      child: child,
                                                    ),
                                                  ),
                                              child: _isLogin
                                                  ? _LoginForm(
                                                      key: const ValueKey(
                                                        'login',
                                                      ),
                                                      formKey: _loginKey,
                                                      emailCtrl: _emailCtrl,
                                                      passCtrl: _passCtrl,
                                                      showPass: _showPass,
                                                      loading: loading,
                                                      onTogglePass: () =>
                                                          setState(
                                                            () => _showPass =
                                                                !_showPass,
                                                          ),
                                                      onSubmit: _submitLogin,
                                                      onSwitchTab: () =>
                                                          _switchTab(false),
                                                    )
                                                  : _SignupForm(
                                                      key: const ValueKey(
                                                        'signup',
                                                      ),
                                                      formKey: _signupKey,
                                                      nameCtrl: _nameCtrl,
                                                      emailCtrl: _suEmailCtrl,
                                                      passCtrl: _suPassCtrl,
                                                      confirmCtrl:
                                                          _suConfirmCtrl,
                                                      showPass: _showSuPass,
                                                      showConfirm:
                                                          _showSuConfirm,
                                                      loading: loading,
                                                      onTogglePass: () =>
                                                          setState(
                                                            () => _showSuPass =
                                                                !_showSuPass,
                                                          ),
                                                      onToggleConfirm: () =>
                                                          setState(
                                                            () => _showSuConfirm =
                                                                !_showSuConfirm,
                                                          ),
                                                      onSubmit: _submitSignup,
                                                      onSwitchTab: () =>
                                                          _switchTab(true),
                                                    ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Glass border overlay
                          Positioned.fill(
                            child: IgnorePointer(
                              child: CustomPaint(
                                painter: _GlassBorderPainter(radius: _kRadius),
                              ),
                            ),
                          ),
                        ],
                      ),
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

  // ── Background particles ───────────────────────────────────────────────────

  List<Widget> _buildParticles() {
    const particles = [
      _Particle(x: 0.1, y: 0.2, size: 4, speed: 1.0, delay: 0.0),
      _Particle(x: 0.85, y: 0.15, size: 6, speed: 0.7, delay: 0.3),
      _Particle(x: 0.3, y: 0.8, size: 3, speed: 1.2, delay: 0.6),
      _Particle(x: 0.7, y: 0.7, size: 5, speed: 0.9, delay: 0.1),
      _Particle(x: 0.5, y: 0.1, size: 3, speed: 1.4, delay: 0.8),
      _Particle(x: 0.15, y: 0.6, size: 4, speed: 0.8, delay: 0.5),
      _Particle(x: 0.9, y: 0.5, size: 5, speed: 1.1, delay: 0.2),
      _Particle(x: 0.4, y: 0.4, size: 2, speed: 1.3, delay: 0.7),
    ];
    return particles
        .map((p) => _FloatingParticle(particle: p, controller: _floatCtrl))
        .toList();
  }

  // ── Listener ──────────────────────────────────────────────────────────────

  void _handleState(BuildContext ctx, AuthState state) {
    if (state is AuthSuccess) {
      Navigator.pushReplacementNamed(ctx, '/dashboard');
    }
    if (state is AuthSignupSuccess) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  state.message,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      _switchTab(true); // go to login
    }
    if (state is AuthError) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  state.message,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }
}

// =============================================================================
// 🔵 Left Panel
// =============================================================================

class _LeftPanel extends StatelessWidget {
  final bool isLogin;
  final void Function(bool) onSwitchTab;
  final AnimationController orbitCtrl;
  final AnimationController floatCtrl;

  const _LeftPanel({
    required this.isLogin,
    required this.onSwitchTab,
    required this.orbitCtrl,
    required this.floatCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.horizontal(
        left: Radius.circular(_kRadius),
      ),
      child: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0D2840), Color(0xFF071929)],
              ),
            ),
          ),

          // Decorative circles
          Positioned(top: -100, right: -100, child: _circle(280)),
          Positioned(bottom: -80, left: -120, child: _circle(320)),
          Positioned(top: 160, left: 60, child: _circle(160)),

          // Rotating orbit ring
          Center(
            child: AnimatedBuilder(
              animation: orbitCtrl,
              builder: (_, __) => Transform.rotate(
                angle: orbitCtrl.value * 2 * math.pi,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _kAccent.withOpacity(0.08),
                      width: 1.5,
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(top: 6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _kAccent,
                        boxShadow: [
                          BoxShadow(
                            color: _kAccent.withOpacity(0.8),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Center content
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Brand mark
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _kAccent.withOpacity(0.4)),
                        color: _kAccent.withOpacity(0.08),
                      ),
                      child: const Icon(
                        Icons.hub_outlined,
                        color: _kAccent,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    const Text(
                      'OnsetWay',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: AppTypography.bold,
                        fontSize: AppTypography.titleLg,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.h2),

                // Tagline
                Text(
                  'Smart ERP\nSystem',
                  style: TextStyle(
                    fontSize: AppTypography.displaySm,
                    fontWeight: AppTypography.bold,
                    color: Colors.white.withOpacity(0.9),
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'إدارة التراخيص والتفعيل\nبكفاءة احترافية',
                  style: TextStyle(
                    fontSize: AppTypography.bodySm,
                    color: Colors.white.withOpacity(0.45),
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: AppSpacing.h2),

                // Login / Sign Up switcher
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _tabBtn(
                        'دخول',
                        isActive: isLogin,
                        onTap: () => onSwitchTab(true),
                      ),
                      const SizedBox(width: 4),
                      _tabBtn(
                        'تسجيل',
                        isActive: !isLogin,
                        onTap: () => onSwitchTab(false),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle(double size) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withOpacity(0.025),
    ),
  );

  Widget _tabBtn(
    String label, {
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: isActive ? _kAccent.withOpacity(0.18) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: isActive
              ? Border.all(color: _kAccent.withOpacity(0.4))
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? _kAccent : Colors.white54,
            fontWeight: AppTypography.semiBold,
            fontSize: AppTypography.labelMd,
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// 🔵 Animated Logo
// =============================================================================

class _PremiumLogo extends StatelessWidget {
  final AnimationController pulseCtrl;
  final AnimationController orbitCtrl;
  const _PremiumLogo({required this.pulseCtrl, required this.orbitCtrl});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 90,
      height: 90,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulsing glow
          AnimatedBuilder(
            animation: pulseCtrl,
            builder: (_, __) => Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _kAccent.withOpacity(0.15 + 0.2 * pulseCtrl.value),
                    blurRadius: 30 + 20 * pulseCtrl.value,
                    spreadRadius: 4 + 8 * pulseCtrl.value,
                  ),
                ],
              ),
            ),
          ),
          // Outer ring
          AnimatedBuilder(
            animation: orbitCtrl,
            builder: (_, __) => Transform.rotate(
              angle: -orbitCtrl.value * 2 * math.pi,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _kAccent.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _kAccent.withOpacity(0.9),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Icon
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _kAccent.withOpacity(0.1),
              border: Border.all(color: _kAccent.withOpacity(0.5), width: 1.5),
            ),
            child: const Icon(Icons.hub_outlined, color: _kAccent, size: 26),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// 📝 Login Form
// =============================================================================

class _LoginForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl, passCtrl;
  final bool showPass, loading;
  final VoidCallback onTogglePass, onSubmit;
  final VoidCallback onSwitchTab;

  const _LoginForm({
    super.key,
    required this.formKey,
    required this.emailCtrl,
    required this.passCtrl,
    required this.showPass,
    required this.loading,
    required this.onTogglePass,
    required this.onSubmit,
    required this.onSwitchTab,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DarkTextField(
            controller: emailCtrl,
            label: 'البريد الإلكتروني',
            icon: Icons.person_outline,
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'البريد مطلوب';
              if (!v.contains('@')) return 'بريد إلكتروني غير صالح';
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          _DarkTextField(
            controller: passCtrl,
            label: 'كلمة المرور',
            icon: Icons.lock_outline,
            obscureText: !showPass,
            suffixIcon: IconButton(
              icon: Icon(
                showPass
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: Colors.white38,
              ),
              onPressed: onTogglePass,
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'كلمة المرور مطلوبة';
              if (v.length < 6) return 'يجب أن تكون 6 أحرف على الأقل';
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.h1),

          _PrimaryButton(
            label: 'تسجيل الدخول',
            loading: loading,
            onPressed: onSubmit,
          ),
          const SizedBox(height: AppSpacing.xl),

          _OrDivider(),
          const SizedBox(height: AppSpacing.lg),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'ليس لديك حساب؟',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.45),
                  fontSize: AppTypography.bodySm,
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onSwitchTab,
                child: const Text(
                  'إنشاء حساب',
                  style: TextStyle(
                    color: _kAccent,
                    fontWeight: AppTypography.semiBold,
                    fontSize: AppTypography.bodySm,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// 📝 Sign-up Form
// =============================================================================

class _SignupForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameCtrl, emailCtrl, passCtrl, confirmCtrl;
  final bool showPass, showConfirm, loading;
  final VoidCallback onTogglePass, onToggleConfirm, onSubmit;
  final VoidCallback onSwitchTab;

  const _SignupForm({
    super.key,
    required this.formKey,
    required this.nameCtrl,
    required this.emailCtrl,
    required this.passCtrl,
    required this.confirmCtrl,
    required this.showPass,
    required this.showConfirm,
    required this.loading,
    required this.onTogglePass,
    required this.onToggleConfirm,
    required this.onSubmit,
    required this.onSwitchTab,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DarkTextField(
            controller: nameCtrl,
            label: 'الاسم الكامل',
            icon: Icons.badge_outlined,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'الاسم مطلوب' : null,
          ),
          const SizedBox(height: AppSpacing.lg),
          _DarkTextField(
            controller: emailCtrl,
            label: 'البريد الإلكتروني',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'البريد مطلوب';
              if (!v.contains('@')) return 'بريد غير صالح';
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          _DarkTextField(
            controller: passCtrl,
            label: 'كلمة المرور',
            icon: Icons.lock_outline,
            obscureText: !showPass,
            suffixIcon: IconButton(
              icon: Icon(
                showPass
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: Colors.white38,
              ),
              onPressed: onTogglePass,
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'كلمة المرور مطلوبة';
              if (v.length < 6) return 'يجب أن تكون 6 أحرف على الأقل';
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          _DarkTextField(
            controller: confirmCtrl,
            label: 'تأكيد كلمة المرور',
            icon: Icons.lock_person_outlined,
            obscureText: !showConfirm,
            suffixIcon: IconButton(
              icon: Icon(
                showConfirm
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: Colors.white38,
              ),
              onPressed: onToggleConfirm,
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'التأكيد مطلوب';
              if (v != passCtrl.text) return 'كلمة المرور غير متطابقة';
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.xxl),

          _PrimaryButton(
            label: 'إنشاء الحساب',
            loading: loading,
            onPressed: onSubmit,
          ),
          const SizedBox(height: AppSpacing.xl),

          _OrDivider(),
          const SizedBox(height: AppSpacing.lg),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'لديك حساب بالفعل؟',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.45),
                  fontSize: AppTypography.bodySm,
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onSwitchTab,
                child: const Text(
                  'تسجيل الدخول',
                  style: TextStyle(
                    color: _kAccent,
                    fontWeight: AppTypography.semiBold,
                    fontSize: AppTypography.bodySm,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// 🔤 Dark Text Field
// =============================================================================

class _DarkTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;

  const _DarkTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
    this.suffixIcon,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(
        color: Colors.white,
        fontSize: AppTypography.bodyMd,
      ),
      decoration: InputDecoration(
        hintText: label,
        hintStyle: TextStyle(
          color: Colors.white.withOpacity(0.35),
          fontSize: AppTypography.bodyMd,
        ),
        prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.4), size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.transparent,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        border: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: _kAccent, width: 2),
        ),
        errorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFC62828)),
        ),
        focusedErrorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFC62828), width: 2),
        ),
        errorStyle: const TextStyle(
          color: Color(0xFFEF9A9A),
          fontSize: AppTypography.labelSm,
        ),
      ),
    );
  }
}

// =============================================================================
// 🔵 Primary Button
// =============================================================================

class _PrimaryButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback onPressed;
  const _PrimaryButton({
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.inputHeight,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _kAccent,
          foregroundColor: _kBg,
          disabledBackgroundColor: _kAccent.withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          elevation: 6,
          shadowColor: _kAccent.withOpacity(0.4),
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontWeight: AppTypography.semiBold,
                  fontSize: AppTypography.labelLg,
                ),
              ),
      ),
    );
  }
}

// =============================================================================
// ── OR divider ────────────────────────────────────────────────────────────────
// =============================================================================

class _OrDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: Colors.white.withOpacity(0.1))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            'أو',
            style: TextStyle(
              color: Colors.white.withOpacity(0.3),
              fontSize: AppTypography.labelMd,
            ),
          ),
        ),
        Expanded(child: Divider(color: Colors.white.withOpacity(0.1))),
      ],
    );
  }
}

// =============================================================================
// ✨ Floating Particle
// =============================================================================

class _Particle {
  final double x, y, size, speed, delay;
  const _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.delay,
  });
}

class _FloatingParticle extends StatelessWidget {
  final _Particle particle;
  final AnimationController controller;
  const _FloatingParticle({required this.particle, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (ctx, _) {
        final screenH = MediaQuery.of(ctx).size.height;
        final screenW = MediaQuery.of(ctx).size.width;
        final t =
            ((controller.value + particle.delay) % 1.0) * particle.speed % 1.0;
        final dy = -t * 0.3 * screenH;
        final opacity = math.sin(t * math.pi).clamp(0.0, 1.0);
        return Positioned(
          left: particle.x * screenW,
          top: particle.y * screenH + dy,
          child: Opacity(
            opacity: (opacity * 0.4).clamp(0.0, 1.0),
            child: Container(
              width: particle.size,
              height: particle.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kAccent2,
                boxShadow: [
                  BoxShadow(color: _kAccent2.withOpacity(0.6), blurRadius: 6),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// =============================================================================
// 🪟 Glass Border Painter
// =============================================================================

class _GlassBorderPainter extends CustomPainter {
  final double radius;
  const _GlassBorderPainter({required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final paint = Paint()
      ..shader = SweepGradient(
        colors: const [
          Color(0xFF7BBDE8),
          Colors.transparent,
          Color(0x22000000),
          Color(0xFF7BBDE8),
        ],
        stops: const [0.0, 0.4, 0.6, 1.0],
        transform: const GradientRotation(-math.pi / 4),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
