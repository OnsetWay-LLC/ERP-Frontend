// ============================================================================
// 🔐 Premium Login Screen — Desktop-First Enterprise Authentication
// ============================================================================
//
// Clean, professional authentication experience optimized for desktop usage.
// Features:
// - Centered card layout (not split) for better focus
// - Complete frontend validation before API submission
// - Clear error messaging and loading states
// - RTL-friendly design
// - Professional trust signals
// - Smooth tab transitions
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constitem/const_colors.dart';
import '../../../design_system/design_tokens.dart';
import '../../cubit/auth_cubit.dart';
import '../../cubit/auth_state.dart';

// =============================================================================
// Main Login Screen Widget
// =============================================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  // ── Tab state ──────────────────────────────────────────────────────────────
  bool _isLogin = true;
  late AnimationController _tabController;
  late Animation<double> _tabAnimation;

  // ── Login form controllers & state ─────────────────────────────────────────
  final _loginFormKey = GlobalKey<FormState>();
  final _loginEmailCtrl = TextEditingController();
  final _loginPassCtrl = TextEditingController();
  bool _showLoginPass = false;
  bool _loginAutoValidate = false;

  // ── Signup form controllers & state ────────────────────────────────────────
  final _signupFormKey = GlobalKey<FormState>();
  final _signupNameCtrl = TextEditingController();
  final _signupEmailCtrl = TextEditingController();
  final _signupPassCtrl = TextEditingController();
  final _signupConfirmCtrl = TextEditingController();
  bool _showSignupPass = false;
  bool _showSignupConfirm = false;
  bool _signupAutoValidate = false;

  // ── Focus nodes for better keyboard navigation ─────────────────────────────
  final _loginEmailFocus = FocusNode();
  final _loginPassFocus = FocusNode();
  final _signupNameFocus = FocusNode();
  final _signupEmailFocus = FocusNode();
  final _signupPassFocus = FocusNode();
  final _signupConfirmFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _tabController = AnimationController(
      vsync: this,
      duration: DesignMotion.normal,
    );
    _tabAnimation = CurvedAnimation(
      parent: _tabController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmailCtrl.dispose();
    _loginPassCtrl.dispose();
    _signupNameCtrl.dispose();
    _signupEmailCtrl.dispose();
    _signupPassCtrl.dispose();
    _signupConfirmCtrl.dispose();
    _loginEmailFocus.dispose();
    _loginPassFocus.dispose();
    _signupNameFocus.dispose();
    _signupEmailFocus.dispose();
    _signupPassFocus.dispose();
    _signupConfirmFocus.dispose();
    super.dispose();
  }

  void _switchTab(bool toLogin) {
    if (_isLogin == toLogin) return;
    setState(() => _isLogin = toLogin);
    if (toLogin) {
      _tabController.reverse();
    } else {
      _tabController.forward(from: 0);
    }
  }

  // ── Login submission ───────────────────────────────────────────────────────
  void _submitLogin() {
    setState(() => _loginAutoValidate = true);
    
    if (!_loginFormKey.currentState!.validate()) {
      _loginEmailFocus.requestFocus();
      return;
    }

    context.read<AuthCubit>().login(
          email: _loginEmailCtrl.text.trim(),
          password: _loginPassCtrl.text,
        );
  }

  // ── Signup submission ──────────────────────────────────────────────────────
  void _submitSignup() {
    setState(() => _signupAutoValidate = true);
    
    if (!_signupFormKey.currentState!.validate()) {
      _signupNameFocus.requestFocus();
      return;
    }

    context.read<AuthCubit>().signup(
          name: _signupNameCtrl.text.trim(),
          email: _signupEmailCtrl.text.trim(),
          password: _signupPassCtrl.text,
        );
  }

  // ── Validation helpers ─────────────────────────────────────────────────────
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'البريد الإلكتروني مطلوب';
    }
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'صيغة البريد الإلكتروني غير صحيحة';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'كلمة المرور مطلوبة';
    }
    if (value.length < 8) {
      return 'كلمة المرور يجب أن تكون ٨ أحرف على الأقل';
    }
    return null;
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'الاسم مطلوب';
    }
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      return 'الاسم يجب أن يكون حرفين على الأقل';
    }
    if (trimmed.length > 100) {
      return 'الاسم يجب ألا يتجاوز ١٠٠ حرف';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'تأكيد كلمة المرور مطلوب';
    }
    if (value != _signupPassCtrl.text) {
      return 'كلمات المرور غير متطابقة';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              DesignColors.navy900,
              DesignColors.navy800,
              DesignColors.navy700,
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(DesignSpacing.xl),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 480),
              child: _buildAuthCard(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAuthCard() {
    return Container(
      decoration: BoxDecoration(
        color: DesignColors.surface,
        borderRadius: BorderRadius.circular(DesignRadius.xl),
        boxShadow: DesignShadow.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildBrandHeader(),
          _buildTabSwitcher(),
          AnimatedBuilder(
            animation: _tabAnimation,
            builder: (context, child) {
              return ClipRect(
                child: Align(
                  heightFactor: 1.0,
                  child: _isLogin ? _buildLoginForm() : _buildSignupForm(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Container(
      padding: EdgeInsets.fromLTRB(DesignSpacing.xxl, DesignSpacing.xxl, DesignSpacing.xxl, DesignSpacing.lg),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: DesignColors.navy100,
              borderRadius: BorderRadius.circular(DesignRadius.lg),
            ),
            child: Icon(Icons.hub_outlined, size: 36, color: DesignColors.navy700),
          ),
          SizedBox(height: DesignSpacing.lg),
          Text(
            'OnsetWay',
            style: TextStyle(
              fontSize: DesignTypography.displaySm,
              fontWeight: DesignTypography.bold,
              color: DesignColors.textPrimary,
              letterSpacing: DesignTypography.trackingTight,
            ),
          ),
          SizedBox(height: DesignSpacing.xxs),
          Text(
            'Smart ERP System',
            style: TextStyle(fontSize: DesignTypography.bodyMd, color: DesignColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildTabSwitcher() {
    return Container(
      margin: EdgeInsets.fromLTRB(DesignSpacing.xl, 0, DesignSpacing.xl, DesignSpacing.xl),
      decoration: BoxDecoration(
        color: DesignColors.gray100,
        borderRadius: BorderRadius.circular(DesignRadius.md),
      ),
      child: Row(
        children: [
          Expanded(child: _TabButton(label: 'تسجيل الدخول', isSelected: _isLogin, onTap: () => _switchTab(true))),
          Expanded(child: _TabButton(label: 'إنشاء حساب', isSelected: !_isLogin, onTap: () => _switchTab(false))),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: DesignColors.error700,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignRadius.md)),
            ),
          );
        }
      },
      child: Form(
        key: _loginFormKey,
        autovalidateMode: _loginAutoValidate ? AutovalidateMode.always : AutovalidateMode.disabled,
        child: Padding(
          padding: EdgeInsets.fromLTRB(DesignSpacing.xxl, 0, DesignSpacing.xxl, DesignSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTextField(
                controller: _loginEmailCtrl,
                focusNode: _loginEmailFocus,
                label: 'البريد الإلكتروني',
                hint: 'example@company.com',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: _validateEmail,
                onFieldSubmitted: (_) => _loginPassFocus.requestFocus(),
              ),
              SizedBox(height: DesignSpacing.lg),
              _buildTextField(
                controller: _loginPassCtrl,
                focusNode: _loginPassFocus,
                label: 'كلمة المرور',
                hint: '••••••••',
                prefixIcon: Icons.lock_outlined,
                obscureText: !_showLoginPass,
                suffixIcon: IconButton(
                  icon: Icon(_showLoginPass ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20),
                  onPressed: () => setState(() => _showLoginPass = !_showLoginPass),
                ),
                validator: _validatePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submitLogin(),
              ),
              SizedBox(height: DesignSpacing.xxl),
              BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) {
                  final isLoading = state is AuthLoading;
                  return PremiumButton(
                    label: 'تسجيل الدخول',
                    isLoading: isLoading,
                    onPressed: isLoading ? null : _submitLogin,
                    isFullWidth: true,
                    height: DesignSpacing.inputHeight,
                  );
                },
              ),
              SizedBox(height: DesignSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.security, size: 16, color: DesignColors.success600),
                  SizedBox(width: DesignSpacing.xxs),
                  Text('اتصال آمن ومشفّر', style: TextStyle(fontSize: DesignTypography.labelSm, color: DesignColors.textMuted)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSignupForm() {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: DesignColors.error700,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignRadius.md)),
            ),
          );
        } else if (state is AuthSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تم إنشاء الحساب بنجاح'),
              backgroundColor: DesignColors.success600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignRadius.md)),
            ),
          );
        }
      },
      child: Form(
        key: _signupFormKey,
        autovalidateMode: _signupAutoValidate ? AutovalidateMode.always : AutovalidateMode.disabled,
        child: Padding(
          padding: EdgeInsets.fromLTRB(DesignSpacing.xxl, 0, DesignSpacing.xxl, DesignSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTextField(
                controller: _signupNameCtrl,
                focusNode: _signupNameFocus,
                label: 'الاسم الكامل',
                hint: 'الاسم الكامل',
                prefixIcon: Icons.person_outlined,
                textInputAction: TextInputAction.next,
                validator: _validateName,
                onFieldSubmitted: (_) => _signupEmailFocus.requestFocus(),
              ),
              SizedBox(height: DesignSpacing.lg),
              _buildTextField(
                controller: _signupEmailCtrl,
                focusNode: _signupEmailFocus,
                label: 'البريد الإلكتروني',
                hint: 'example@company.com',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: _validateEmail,
                onFieldSubmitted: (_) => _signupPassFocus.requestFocus(),
              ),
              SizedBox(height: DesignSpacing.lg),
              _buildTextField(
                controller: _signupPassCtrl,
                focusNode: _signupPassFocus,
                label: 'كلمة المرور',
                hint: '••••••••',
                prefixIcon: Icons.lock_outlined,
                obscureText: !_showSignupPass,
                suffixIcon: IconButton(
                  icon: Icon(_showSignupPass ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20),
                  onPressed: () => setState(() => _showSignupPass = !_showSignupPass),
                ),
                validator: _validatePassword,
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) => _signupConfirmFocus.requestFocus(),
              ),
              SizedBox(height: DesignSpacing.lg),
              _buildTextField(
                controller: _signupConfirmCtrl,
                focusNode: _signupConfirmFocus,
                label: 'تأكيد كلمة المرور',
                hint: '••••••••',
                prefixIcon: Icons.lock_outlined,
                obscureText: !_showSignupConfirm,
                suffixIcon: IconButton(
                  icon: Icon(_showSignupConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20),
                  onPressed: () => setState(() => _showSignupConfirm = !_showSignupConfirm),
                ),
                validator: _validateConfirmPassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submitSignup(),
              ),
              SizedBox(height: DesignSpacing.xxl),
              BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) {
                  final isLoading = state is AuthLoading;
                  return PremiumButton(
                    label: 'إنشاء حساب',
                    isLoading: isLoading,
                    onPressed: isLoading ? null : _submitSignup,
                    isFullWidth: true,
                    height: DesignSpacing.inputHeight,
                  );
                },
              ),
              SizedBox(height: DesignSpacing.lg),
              Text(
                'بإنشاء حساب، أنت توافق على شروط الاستخدام وسياسة الخصوصية',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: DesignTypography.labelSm, color: DesignColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    FocusNode? focusNode,
    required String label,
    required String hint,
    IconData? prefixIcon,
    Widget? suffixIcon,
    bool obscureText = false,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    String? Function(String?)? validator,
    ValueChanged<String>? onFieldSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: DesignTypography.labelLg, fontWeight: DesignTypography.medium, color: DesignColors.textPrimary)),
        SizedBox(height: DesignSpacing.xs),
        Container(
          decoration: BoxDecoration(
            color: DesignColors.surface,
            borderRadius: BorderRadius.circular(DesignRadius.md),
            border: Border.all(color: DesignColors.borderSubtle, width: 1.5),
          ),
          child: TextFormField(
            controller: controller,
            focusNode: focusNode,
            obscureText: obscureText,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            validator: validator,
            onFieldSubmitted: onFieldSubmitted,
            style: TextStyle(fontSize: DesignTypography.bodyMd, color: DesignColors.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: DesignColors.textMuted),
              prefixIcon: prefixIcon != null ? Padding(padding: EdgeInsets.only(left: DesignSpacing.md), child: Icon(prefixIcon, size: 20, color: DesignColors.iconSecondary)) : null,
              suffixIcon: suffixIcon,
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: DesignSpacing.md, vertical: DesignSpacing.md),
              errorStyle: TextStyle(fontSize: DesignTypography.labelSm, color: DesignColors.error600),
            ),
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// Tab Button Widget
// =============================================================================

class _TabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: DesignMotion.fast,
          padding: EdgeInsets.symmetric(vertical: DesignSpacing.sm),
          decoration: BoxDecoration(
            color: isSelected ? DesignColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(DesignRadius.md),
            boxShadow: isSelected ? DesignShadow.sm : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: DesignTypography.labelLg,
                fontWeight: isSelected ? DesignTypography.semiBold : DesignTypography.medium,
                color: isSelected ? DesignColors.navy700 : DesignColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
