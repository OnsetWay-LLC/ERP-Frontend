import '';
import 'package:flutter/material.dart';

export 'package:erp_system/constitem/const_colors.dart'
    show AppColors, AppSpacing, AppRadius, AppTypography, AppMotion;

abstract final class AppBrandColors {
  AppBrandColors._();

  // ── Core brand ─────────────────────────────────────────────────────────────
  static const Color primary        = AppColors.primary;           // navy700
  static const Color primaryLight   = AppColors.primaryHover;      // navy600
  static const Color surface        = AppColors.surfaceTertiary;   // gray100 — input fills
  static const Color surfaceCard    = AppColors.cardBackground;    // white
  static const Color border         = AppColors.borderSubtle;      // gray200
  static const Color textPrimary    = AppColors.textPrimary;       // gray900
  static const Color textSecondary  = AppColors.textSecondary;     // gray700
  static const Color textHint       = AppColors.textHint;          // gray600 (textHint = textMuted)
  static const Color success        = AppColors.success;           // success700
  static const Color successLight   = AppColors.successContainer;  // success100
  static const Color error          = AppColors.error;             // error700
  static const Color errorLight     = AppColors.errorContainer;    // error100
  static const Color warning        = AppColors.warning;           // warning700
  static const Color warningLight   = AppColors.warningContainer;  // warning100
  static const Color info           = AppColors.info;              // info700
  static const Color infoLight      = AppColors.infoContainer;     // info100

  // ── Mid-tones from AppColors ────────────────────────────────────────────────
  static const Color iceBlue        = AppColors.primarySoft;       // navy100
  static const Color iceBlueDark    = AppColors.primaryMid;        // navy500

  // ── Sidebar ─────────────────────────────────────────────────────────────────
  // AppColors.primary (navy700) gives a professional mid-navy sidebar
  static const Color sidebarBg     = AppColors.primary;
  static const Color sidebarItem   = AppColors.primarySoft;        // navy100 — unselected text
  static const Color sidebarActive = AppColors.textOnPrimary;      // white   — selected text
}

// =============================================================================
// 📝 AppTextField
// =============================================================================

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final bool obscureText;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final Widget? suffix;
  final int maxLines; // 1. أضفنا المتغير هنا

  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.obscureText = false,
    this.validator,
    this.keyboardType,
    this.suffix,
    this.maxLines = 1, // 2. أضفنا قيمة افتراضية = 1 (مما يجعله اختيارياً)
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines, // 3. نمرر المتغير هنا
      style: const TextStyle(
        fontSize: AppTypography.bodyMd,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(
          color: AppColors.textHint,
          fontSize: AppTypography.bodySm,
        ),
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: AppTypography.labelMd,
        ),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: AppColors.iconSecondary, size: 20)
            : null,
        suffix: suffix,
        filled: true,
        fillColor: AppColors.inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.inputBorder,
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputBorder,
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputBorder,
          borderSide: const BorderSide(color: AppColors.borderFocus, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputBorder,
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputBorder,
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
    );
  }
}
// =============================================================================
// 🔘 AppButton
// =============================================================================

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final Color? color;
  final bool outlined;
  final bool compact; // 1. أضفنا المتغير هنا
  
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.color,
    this.outlined = false,
    this.compact = false, // 2. أضفنا قيمة افتراضية = false (اختياري)
  });

  @override
  Widget build(BuildContext context) {
    final bg = color ?? AppColors.primary;

    if (outlined) {
      return OutlinedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading
            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
            : Icon(icon ?? Icons.check, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: bg,
          side: BorderSide(color: bg),
          // 3. نتحكم في الحجم بناءً على قيمة compact
          padding: EdgeInsets.symmetric(
            horizontal: compact ? AppSpacing.md : AppSpacing.lg,
            vertical: compact ? AppSpacing.xs : AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonBorder),
        ),
      );
    }

    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: AppColors.textOnPrimary,
        disabledBackgroundColor: bg.withOpacity(0.6),
        // 4. نتحكم في الحجم هنا أيضاً بناءً على قيمة compact
        padding: EdgeInsets.symmetric(
          horizontal: compact ? AppSpacing.md : AppSpacing.xl,
          vertical: compact ? AppSpacing.xs : AppSpacing.sm,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonBorder),
        elevation: 0,
      ),
      child: isLoading
          ? const SizedBox(
              width: 20, height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: AppTypography.semiBold,
                    fontSize: AppTypography.labelLg,
                  ),
                ),
              ],
            ),
    );
  }
}
// =============================================================================
// 🏷️ StatusBadge — uses AppColors.getStatusColors() for color-blind safety
// =============================================================================

class StatusBadge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.bg,
    required this.fg,
    this.icon,
  });

  /// Active / inactive from boolean
  factory StatusBadge.fromBool(bool active) => active
      ? StatusBadge(
          label: 'نشط',
          bg: AppColors.statusActiveContainer,
          fg: AppColors.statusActive,
          icon: Icons.check_circle_outline,
        )
      : StatusBadge(
          label: 'غير نشط',
          bg: AppColors.statusInactiveContainer,
          fg: AppColors.statusInactive,
          icon: Icons.cancel_outlined,
        );

  /// Status string → colors via AppColors.getStatusColors()
  factory StatusBadge.fromStatus(String status) {
    final pair = _resolveStatus(status);
    final icon = _resolveIcon(status);
    return StatusBadge(label: pair.label, bg: pair.bg, fg: pair.fg, icon: icon);
  }

  static ({String label, Color fg, Color bg}) _resolveStatus(String status) {
    return switch (status.toLowerCase()) {
      'active' || 'approved' || 'verified'  => (
          label: _statusLabel(status),
          fg: AppColors.statusActive,
          bg: AppColors.statusActiveContainer,
        ),
      'inactive' || 'غير نشط'              => (
          label: 'غير نشط',
          fg: AppColors.statusInactive,
          bg: AppColors.statusInactiveContainer,
        ),
      'pending' || 'معلّق'                  => (
          label: _statusLabel(status),
          fg: AppColors.statusPending,
          bg: AppColors.statusPendingContainer,
        ),
      'generated'                           => (
          label: 'مُولَّد',
          fg: AppColors.info,
          bg: AppColors.infoContainer,
        ),
      'activation_sent' || 'sent'           => (
          label: 'مُرسَل',
          fg: AppColors.primaryMid,
          bg: AppColors.primarySoft,
        ),
      'initialized'                         => (
          label: 'مُهيَّأ',
          fg: AppColors.info,
          bg: AppColors.infoContainer,
        ),
      'rejected'                            => (
          label: 'مرفوض',
          fg: AppColors.statusRejected,
          bg: AppColors.statusRejectedContainer,
        ),
      'review'                              => (
          label: 'قيد المراجعة',
          fg: AppColors.statusReview,
          bg: AppColors.statusReviewContainer,
        ),
      'archived'                            => (
          label: 'مؤرشَف',
          fg: AppColors.statusArchived,
          bg: AppColors.statusArchivedContainer,
        ),
      'draft'                               => (
          label: 'مسودة',
          fg: AppColors.statusDraft,
          bg: AppColors.statusDraftContainer,
        ),
      _                                     => (
          label: status,
          fg: AppColors.neutral,
          bg: AppColors.neutralContainer,
        ),
    };
  }

  static IconData _resolveIcon(String status) {
    return switch (status.toLowerCase()) {
      'active' || 'approved' || 'verified' => Icons.check_circle_outline,
      'inactive'           => Icons.cancel_outlined,
      'pending'            => Icons.schedule_outlined,
      'generated'          => Icons.key_outlined,
      'activation_sent' || 'sent' => Icons.send_outlined,
      'initialized'        => Icons.settings_outlined,
      'rejected'           => Icons.block_outlined,
      'review'             => Icons.rate_review_outlined,
      'archived'           => Icons.archive_outlined,
      _                    => Icons.circle_outlined,
    };
  }

  static String _statusLabel(String status) {
    return switch (status.toLowerCase()) {
      'active'          => 'نشط',
      'approved'        => 'موافق عليه',
      'verified'        => 'مُتحقَّق منه',
      'pending'         => 'معلّق',
      'activation_sent' => 'مُرسَل',
      _                 => status,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxxs + 1),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.badgeBorder),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: fg),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: AppTypography.labelSm,
              fontWeight: AppTypography.semiBold,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// 📦 AppCard
// =============================================================================

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double? width;

  const AppCard({super.key, required this.child, this.padding, this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppColors.elevation2,
      ),
      child: child,
    );
  }
}

// =============================================================================
// 📌 PageHeader
// =============================================================================

class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;

  const PageHeader({super.key, required this.title, this.subtitle, this.action});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: AppTypography.headingLg,
                  fontWeight: AppTypography.bold,
                  color: AppColors.textHeading,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: AppTypography.bodySm,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (action != null) action!,
      ],
    );
  }
}

// =============================================================================
// 📭 EmptyState
// =============================================================================

class EmptyState extends StatelessWidget {
  final String message;
  final IconData icon;
  const EmptyState({super.key, required this.message, this.icon = Icons.inbox_outlined});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: AppColors.iconDisabled),
          const SizedBox(height: AppSpacing.md),
          Text(message, style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: AppTypography.bodyMd,
          )),
        ],
      ),
    );
  }
}

// =============================================================================
// ❌ ErrorState
// =============================================================================

class ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const ErrorState({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: AppTypography.bodySm,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.md),
              AppButton(label: 'إعادة المحاولة', onPressed: onRetry, icon: Icons.refresh),
            ],
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// 🗑️ Confirm Dialog
// =============================================================================

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'تأكيد',
  Color? confirmColor,
}) async {
  return await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: AppRadius.dialogBorder),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: AppTypography.headingSm,
          fontWeight: AppTypography.bold,
        ),
      ),
      content: Text(
        message,
        style: const TextStyle(
          fontSize: AppTypography.bodySm,
          color: AppColors.textMuted,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: confirmColor ?? AppColors.error,
            shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonBorder),
          ),
          child: Text(
            confirmLabel,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ],
    ),
  ) ?? false;
}

// =============================================================================
// 🔽 AppDropdown
// =============================================================================

class AppDropdown<T> extends StatelessWidget {
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String label;
  final String? hint;

  const AppDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.label,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: onChanged,
      style: const TextStyle(
        fontSize: AppTypography.bodyMd,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: AppTypography.labelMd,
        ),
        filled: true,
        fillColor: AppColors.inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.inputBorder,
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputBorder,
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputBorder,
          borderSide: const BorderSide(color: AppColors.borderFocus, width: 1.5),
        ),
      ),
    );
  }
}
