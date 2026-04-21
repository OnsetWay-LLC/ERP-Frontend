// ============================================================================
// 📝 Premium Form Widgets — Desktop-optimized with Full Validation
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../design_system/design_tokens.dart';

// =============================================================================
// Form Validator Utilities — Centralized, Reusable Validation Logic
// =============================================================================

abstract final class FormValidators {
  FormValidators._();

  /// Email validation with proper format checking
  static String? email(String? value, {String fieldName = 'البريد الإلكتروني'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName مطلوب';
    }
    // Basic email pattern - allows most valid emails
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'صيغة $fieldName غير صحيحة';
    }
    return null;
  }

  /// Required field validation
  static String? required(String? value, {String fieldName = 'هذا الحقل'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName مطلوب';
    }
    return null;
  }

  /// Name validation (letters, spaces, Arabic characters, min/max length)
  static String? name(String? value, {
    int minLength = 2,
    int maxLength = 100,
    String fieldName = 'الاسم',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName مطلوب';
    }
    final trimmed = value.trim();
    if (trimmed.length < minLength) {
      return '$fieldName يجب أن يكون ${minLength} أحرف على الأقل';
    }
    if (trimmed.length > maxLength) {
      return '$fieldName يجب ألا يتجاوز $maxLength حرف';
    }
    // Allow letters, spaces, Arabic characters, hyphens, apostrophes
    final nameRegex = RegExp(r"^[\p{L}\p{M}'\\-\\s]+$", unicode: true);
    if (!nameRegex.hasMatch(trimmed)) {
      return '$fieldName يحتوي على أحرف غير صالحة';
    }
    return null;
  }

  /// Password validation with strength requirements
  static String? password(String? value, {
    int minLength = 8,
    bool requireSpecialChar = false,
    String fieldName = 'كلمة المرور',
  }) {
    if (value == null || value.isEmpty) {
      return '$fieldName مطلوبة';
    }
    if (value.length < minLength) {
      return '$fieldName يجب أن تكون $minLength أحرف على الأقل';
    }
    if (requireSpecialChar) {
      final hasSpecial = RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value);
      if (!hasSpecial) {
        return '$fieldName يجب أن تحتوي على رمز خاص واحد على الأقل';
      }
    }
    return null;
  }

  /// Confirm password validation
  static String? confirmPassword(String? value, String password, {String fieldName = 'تأكيد كلمة المرور'}) {
    if (value == null || value.isEmpty) {
      return '$fieldName مطلوب';
    }
    if (value != password) {
      return 'كلمات المرور غير متطابقة';
    }
    return null;
  }

  /// Phone number validation (Gulf region focused, flexible)
  static String? phone(String? value, {String fieldName = 'رقم الهاتف'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName مطلوب';
    }
    final trimmed = value.trim().replaceAll(RegExp(r'[\s\-()]'), '');
    // Allow + at start, then digits only
    final phoneRegex = RegExp(r'^\+?[0-9]{8,15}$');
    if (!phoneRegex.hasMatch(trimmed)) {
      return 'صيغة $fieldName غير صحيحة (8-15 رقم)';
    }
    return null;
  }

  /// Numeric validation with optional min/max
  static String? numeric(String? value, {
    num? min,
    num? max,
    bool allowDecimal = false,
    String fieldName = 'الرقم',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName مطلوب';
    }
    final trimmed = value.trim();
    final isValid = allowDecimal
        ? double.tryParse(trimmed) != null
        : int.tryParse(trimmed) != null;
    if (!isValid) {
      return 'يرجى إدخال $fieldName بشكل صحيح';
    }
    final numValue = allowDecimal ? double.parse(trimmed) : int.parse(trimmed);
    if (min != null && numValue < min) {
      return '$fieldName يجب أن يكون ${min} على الأقل';
    }
    if (max != null && numValue > max) {
      return '$fieldName يجب ألا يتجاوز $max';
    }
    return null;
  }

  /// Integer validation
  static String? integer(String? value, {
    int? min,
    int? max,
    String fieldName = 'الرقم',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName مطلوب';
    }
    final intValue = int.tryParse(value.trim());
    if (intValue == null) {
      return 'يرجى إدخال رقم صحيح';
    }
    if (min != null && intValue < min) {
      return '$fieldName يجب أن يكون ${min} على الأقل';
    }
    if (max != null && intValue > max) {
      return '$fieldName يجب ألا يتجاوز $max';
    }
    return null;
  }

  /// URL validation
  static String? url(String? value, {String fieldName = 'الرابط'}) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional by default
    }
    final urlRegex = RegExp(r'^https?://[\\w\\-._~:/?#\\[\\]@!$&\'()*+,;=%]+$');
    if (!urlRegex.hasMatch(value.trim())) {
      return 'صيغة $fieldName غير صحيحة';
    }
    return null;
  }

  /// Length validation
  static String? minLength(String? value, int length, {String fieldName = 'هذا الحقل'}) {
    if (value == null || value.isEmpty) {
      return null; // Use required() for that
    }
    if (value.length < length) {
      return '$fieldName يجب أن يكون $length أحرف على الأقل';
    }
    return null;
  }

  static String? maxLength(String? value, int length, {String fieldName = 'هذا الحقل'}) {
    if (value == null || value.isEmpty) {
      return null;
    }
    if (value.length > length) {
      return '$fieldName يجب ألا يتجاوز $length حرف';
    }
    return null;
  }

  /// Dropdown/selection validation
  static String? selected<T>(T? value, {String fieldName = 'الاختيار'}) {
    if (value == null) {
      return 'يرجى اختيار $fieldName';
    }
    return null;
  }

  /// Custom regex validation
  static String? pattern(String? value, RegExp pattern, String message, {String fieldName = 'هذا الحقل'}) {
    if (value == null || value.isEmpty) {
      return null;
    }
    if (!pattern.hasMatch(value)) {
      return message;
    }
    return null;
  }
}

// =============================================================================
// 📝 PremiumTextField — Enhanced with floating label and validation
// =============================================================================

class PremiumTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? errorText;
  final IconData? prefixIcon;
  final Widget? suffix;
  final Widget? prefix;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onFieldSubmitted;
  final int maxLines;
  final int? maxLength;
  final bool enabled;
  final bool autofocus;
  final List<TextInputFormatter>? inputFormatters;
  final Color? fillColor;
  final bool filled;
  final EdgeInsetsGeometry? contentPadding;
  final TextCapitalization textCapitalization;
  final FocusNode? focusNode;

  const PremiumTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.errorText,
    this.prefixIcon,
    this.suffix,
    this.prefix,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onEditingComplete,
    this.onFieldSubmitted,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
    this.autofocus = false,
    this.inputFormatters,
    this.fillColor,
    this.filled = true,
    this.contentPadding,
    this.textCapitalization = TextCapitalization.none,
    this.focusNode,
  });

  @override
  State<PremiumTextField> createState() => _PremiumTextFieldState();
}

class _PremiumTextFieldState extends State<PremiumTextField> {
  bool _hasError = false;
  String? _errorMessage;
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
  }

  void _validate() {
    if (widget.validator != null) {
      final error = widget.validator!(widget.controller.text);
      setState(() {
        _hasError = error != null;
        _errorMessage = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          obscureText: _obscureText,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          maxLines: widget.maxLines,
          maxLength: widget.maxLength,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          inputFormatters: widget.inputFormatters,
          textCapitalization: widget.textCapitalization,
          style: TextStyle(
            fontSize: DesignTypography.bodyMd,
            fontWeight: DesignTypography.regular,
            color: widget.enabled ? DesignColors.textPrimary : DesignColors.textDisabled,
          ),
          onChanged: (value) {
            if (_hasError) _validate();
            widget.onChanged?.call(value);
          },
          onEditingComplete: widget.onEditingComplete,
          onFieldSubmitted: widget.onFieldSubmitted,
          validator: (value) {
            final error = widget.validator?.call(value);
            setState(() {
              _hasError = error != null;
              _errorMessage = error;
            });
            return error;
          },
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            errorText: widget.errorText ?? _errorMessage,
            prefixIcon: widget.prefixIcon != null
                ? Icon(widget.prefixIcon, size: 20, color: DesignColors.iconSecondary)
                : null,
            prefix: widget.prefix,
            suffix: widget.obscureText
                ? IconButton(
                    icon: Icon(
                      _obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      size: 18,
                      color: DesignColors.iconSecondary,
                    ),
                    onPressed: () => setState(() => _obscureText = !_obscureText),
                  )
                : widget.suffix,
            filled: widget.filled,
            fillColor: widget.enabled
                ? (widget.fillColor ?? DesignColors.inputFill)
                : DesignColors.inputFillDisabled,
            contentPadding: widget.contentPadding ??
                EdgeInsets.symmetric(
                  horizontal: DesignSpacing.md,
                  vertical: widget.maxLines > 1 ? DesignSpacing.sm : DesignSpacing.sm,
                ),
            border: OutlineInputBorder(
              borderRadius: DesignRadius.inputBorder,
              borderSide: BorderSide(color: DesignColors.inputBorder, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: DesignRadius.inputBorder,
              borderSide: BorderSide(color: DesignColors.inputBorder, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: DesignRadius.inputBorder,
              borderSide: BorderSide(color: DesignColors.inputBorderFocused, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: DesignRadius.inputBorder,
              borderSide: BorderSide(color: DesignColors.inputBorderError, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: DesignRadius.inputBorder,
              borderSide: BorderSide(color: DesignColors.inputBorderError, width: 1.5),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: DesignRadius.inputBorder,
              borderSide: BorderSide(color: DesignColors.borderSubtle, width: 1),
            ),
            labelStyle: TextStyle(
              fontSize: DesignTypography.labelMd,
              color: widget.enabled ? DesignColors.textSecondary : DesignColors.textDisabled,
            ),
            hintStyle: TextStyle(
              fontSize: DesignTypography.bodySm,
              color: DesignColors.inputPlaceholder,
            ),
            errorStyle: TextStyle(
              fontSize: DesignTypography.labelSm,
              color: DesignColors.error600,
            ),
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// 📋 PremiumDropdown — Enhanced dropdown with validation
// =============================================================================

class PremiumDropdown<T> extends StatefulWidget {
  final T? value;
  final String label;
  final String? hint;
  final String? errorText;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? Function(T?)? validator;
  final bool enabled;
  final IconData? prefixIcon;
  final bool filled;
  final Color? fillColor;

  const PremiumDropdown({
    super.key,
    this.value,
    required this.label,
    this.hint,
    this.errorText,
    required this.items,
    this.onChanged,
    this.validator,
    this.enabled = true,
    this.prefixIcon,
    this.filled = true,
    this.fillColor,
  });

  @override
  State<PremiumDropdown<T>> createState() => _PremiumDropdownState<T>();
}

class _PremiumDropdownState<T> extends State<PremiumDropdown<T>> {
  T? _currentValue;
  String? _errorMessage;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.value;
  }

  @override
  void didUpdateWidget(PremiumDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _currentValue = widget.value;
    }
  }

  void _validate() {
    if (widget.validator != null) {
      final error = widget.validator!(_currentValue);
      setState(() {
        _hasError = error != null;
        _errorMessage = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: DesignSpacing.md),
          decoration: BoxDecoration(
            color: widget.enabled
                ? (widget.fillColor ?? DesignColors.inputFill)
                : DesignColors.inputFillDisabled,
            borderRadius: DesignRadius.inputBorder,
            border: Border.all(
              color: _hasError
                  ? DesignColors.inputBorderError
                  : widget.enabled
                      ? DesignColors.inputBorder
                      : DesignColors.borderSubtle,
              width: _hasError ? 1 : 1,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: _currentValue,
              isExpanded: true,
              enabled: widget.enabled,
              hint: Text(
                widget.hint ?? 'اختر ${widget.label}',
                style: TextStyle(
                  fontSize: DesignTypography.bodySm,
                  color: DesignColors.inputPlaceholder,
                ),
              ),
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: DesignColors.iconSecondary,
                size: 20,
              ),
              style: TextStyle(
                fontSize: DesignTypography.bodyMd,
                color: widget.enabled ? DesignColors.textPrimary : DesignColors.textDisabled,
              ),
              items: widget.items,
              onChanged: widget.enabled
                  ? (value) {
                      setState(() => _currentValue = value);
                      if (_hasError) _validate();
                      widget.onChanged?.call(value);
                    }
                  : null,
            ),
          ),
        ),
        if (_hasError || widget.errorText != null)
          Padding(
            padding: EdgeInsets.only(top: DesignSpacing.xxs),
            child: Text(
              widget.errorText ?? _errorMessage ?? '',
              style: TextStyle(
                fontSize: DesignTypography.labelSm,
                color: DesignColors.error600,
              ),
            ),
          ),
      ],
    );
  }
}

// =============================================================================
// ✅ PremiumCheckbox — Enhanced checkbox with label
// =============================================================================

class PremiumCheckbox extends StatelessWidget {
  final bool value;
  final String label;
  final ValueChanged<bool?> onChanged;
  final String? errorText;
  final bool enabled;

  const PremiumCheckbox({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
    this.errorText,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Transform.scale(
              scale: 1.1,
              child: Checkbox(
                value: value,
                onChanged: enabled ? onChanged : null,
                activeColor: DesignColors.navy700,
                checkColor: DesignColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(DesignRadius.xs),
                ),
                side: BorderSide(
                  color: errorText != null
                      ? DesignColors.error600
                      : DesignColors.borderDefault,
                  width: 1.5,
                ),
              ),
            ),
            SizedBox(width: DesignSpacing.sm),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: DesignTypography.bodyMd,
                  color: enabled ? DesignColors.textPrimary : DesignColors.textDisabled,
                ),
              ),
            ),
          ],
        ),
        if (errorText != null)
          Padding(
            padding: EdgeInsets.only(top: DesignSpacing.xxs, left: 32),
            child: Text(
              errorText!,
              style: TextStyle(
                fontSize: DesignTypography.labelSm,
                color: DesignColors.error600,
              ),
            ),
          ),
      ],
    );
  }
}

// =============================================================================
// 🔀 PremiumSwitch — Enhanced switch with label
// =============================================================================

class PremiumSwitch extends StatelessWidget {
  final bool value;
  final String label;
  final String? sublabel;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  const PremiumSwitch({
    super.key,
    required this.value,
    required this.label,
    this.sublabel,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: DesignTypography.bodyMd,
                  fontWeight: enabled ? DesignTypography.medium : DesignTypography.regular,
                  color: enabled ? DesignColors.textPrimary : DesignColors.textDisabled,
                ),
              ),
              if (sublabel != null) ...[
                SizedBox(height: DesignSpacing.xxs),
                Text(
                  sublabel!,
                  style: TextStyle(
                    fontSize: DesignTypography.bodySm,
                    color: DesignColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
        Switch.adaptive(
          value: value,
          onChanged: enabled ? onChanged : null,
          activeColor: DesignColors.success600,
          activeTrackColor: DesignColors.success100,
          inactiveThumbColor: DesignColors.gray400,
          inactiveTrackColor: DesignColors.gray200,
        ),
      ],
    );
  }
}
