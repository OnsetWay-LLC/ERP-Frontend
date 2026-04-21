// ============================================================================
// 🎨 Premium UI Components — Desktop-First Enterprise Widgets
// ============================================================================
//
// Professional, reusable widgets for the OnsetWay ERP system.
// Optimized for desktop usage, RTL support, and accessibility.
// ============================================================================

import 'package:flutter/material.dart';
import '../../design_system/design_tokens.dart';

// =============================================================================
// 🔘 PremiumButton — Professional button variants
// =============================================================================

enum PremiumButtonType { primary, secondary, outlined, text, destructive }

class PremiumButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final PremiumButtonType type;
  final bool isLoading;
  final bool isFullWidth;
  final double? width;
  final double height;
  final String? tooltip;

  const PremiumButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.type = PremiumButtonType.primary,
    this.isLoading = false,
    this.isFullWidth = false,
    this.width,
    this.height = DesignSpacing.buttonHeight,
    this.tooltip,
  });

  @override
  State<PremiumButton> createState() => _PremiumButtonState();
}

class _PremiumButtonState extends State<PremiumButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null && !widget.isLoading;
    
    Color backgroundColor;
    Color foregroundColor;
    Color borderColor;
    List<BoxShadow> shadow;

    switch (widget.type) {
      case PremiumButtonType.primary:
        backgroundColor = isEnabled ? DesignColors.navy700 : DesignColors.gray400;
        if (_isHovered && isEnabled) backgroundColor = DesignColors.navy600;
        foregroundColor = DesignColors.white;
        borderColor = Colors.transparent;
        shadow = isEnabled ? DesignShadow.sm : DesignShadow.none;
        break;
        
      case PremiumButtonType.secondary:
        backgroundColor = isEnabled ? DesignColors.navy100 : DesignColors.gray200;
        if (_isHovered && isEnabled) backgroundColor = DesignColors.navy200;
        foregroundColor = DesignColors.navy700;
        borderColor = Colors.transparent;
        shadow = DesignShadow.none;
        break;
        
      case PremiumButtonType.outlined:
        backgroundColor = Colors.transparent;
        foregroundColor = isEnabled ? DesignColors.navy700 : DesignColors.gray400;
        borderColor = isEnabled ? DesignColors.navy700 : DesignColors.gray300;
        if (_isHovered && isEnabled) backgroundColor = DesignColors.navy50;
        shadow = DesignShadow.none;
        break;
        
      case PremiumButtonType.text:
        backgroundColor = Colors.transparent;
        foregroundColor = isEnabled ? DesignColors.navy700 : DesignColors.gray400;
        borderColor = Colors.transparent;
        if (_isHovered && isEnabled) backgroundColor = DesignColors.navy50;
        shadow = DesignShadow.none;
        break;
        
      case PremiumButtonType.destructive:
        backgroundColor = isEnabled ? DesignColors.error700 : DesignColors.gray400;
        if (_isHovered && isEnabled) backgroundColor = DesignColors.error600;
        foregroundColor = DesignColors.white;
        borderColor = Colors.transparent;
        shadow = isEnabled ? DesignShadow.sm : DesignShadow.none;
        break;
    }

    final button = MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: isEnabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: AnimatedContainer(
        duration: DesignMotion.fast,
        height: widget.height,
        width: widget.isFullWidth ? double.infinity : widget.width,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(DesignRadius.button),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: shadow,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isEnabled ? widget.onPressed : null,
            borderRadius: BorderRadius.circular(DesignRadius.button),
            splashColor: DesignColors.navy700.withOpacity(0.1),
            highlightColor: Colors.transparent,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.icon != null ? DesignSpacing.md : DesignSpacing.lg,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.isLoading) ...[
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
                      ),
                    ),
                    if (widget.label.isNotEmpty) SizedBox(width: DesignSpacing.sm),
                  ] else if (widget.icon != null) ...[
                    Icon(widget.icon, size: 20, color: foregroundColor),
                    SizedBox(width: DesignSpacing.sm),
                  ],
                  if (widget.label.isNotEmpty)
                    Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: DesignTypography.labelLg,
                        fontWeight: DesignTypography.semiBold,
                        color: foregroundColor,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return widget.tooltip != null
        ? Tooltip(message: widget.tooltip!, child: button)
        : button;
  }
}

// =============================================================================
// 📦 PremiumCard — Elevated card container
// =============================================================================

class PremiumCard extends StatelessWidget {
  final Widget child;
  final Widget? header;
  final Widget? footer;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color? color;
  final bool showBorder;
  final List<BoxShadow>? shadow;
  final VoidCallback? onTap;

  const PremiumCard({
    super.key,
    required this.child,
    this.header,
    this.footer,
    this.padding = const EdgeInsets.all(DesignSpacing.lg),
    this.margin = EdgeInsets.zero,
    this.color,
    this.showBorder = true,
    this.shadow,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) ...[
          DefaultTextStyle.merge(
            style: TextStyle(
              fontSize: DesignTypography.headingSm,
              fontWeight: DesignTypography.semiBold,
              color: DesignColors.textPrimary,
            ),
            child: Container(
              padding: EdgeInsets.fromLTRB(
                padding.horizontal,
                padding.vertical,
                padding.horizontal,
                DesignSpacing.sm,
              ),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: DesignColors.borderSubtle, width: 1),
                ),
              ),
              child: header!,
            ),
          ),
          Divider(height: 1, color: DesignColors.borderSubtle),
        ],
        Expanded(
          flex: 1,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
        if (footer != null) ...[
          Divider(height: 1, color: DesignColors.borderSubtle),
          Container(
            padding: EdgeInsets.fromLTRB(
              padding.horizontal,
              DesignSpacing.sm,
              padding.horizontal,
              padding.vertical,
            ),
            child: footer,
          ),
        ],
      ],
    );

    final card = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? DesignColors.surface,
        borderRadius: BorderRadius.circular(DesignRadius.card),
        border: showBorder ? Border.all(color: DesignColors.borderSubtle, width: 1) : null,
        boxShadow: shadow ?? DesignShadow.sm,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(DesignRadius.card),
        child: onTap != null
            ? Material(
                color: Colors.transparent,
                child: InkWell(onTap: onTap, child: cardContent),
              )
            : cardContent,
      ),
    );

    return card;
  }
}

// =============================================================================
// 🏷️ PremiumBadge — Status badge/pill
// =============================================================================

class PremiumBadge extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final bool useStatusColors;
  final String statusValue;

  const PremiumBadge({
    super.key,
    required this.label,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.useStatusColors = false,
    this.statusValue = '',
  });

  @override
  Widget build(BuildContext context) {
    Color bg, fg, border;

    if (useStatusColors && statusValue.isNotEmpty) {
      final colors = DesignColors.getStatusColors(statusValue);
      bg = backgroundColor ?? colors.bg;
      fg = foregroundColor ?? colors.fg;
      border = borderColor ?? colors.border;
    } else {
      bg = backgroundColor ?? DesignColors.gray100;
      fg = foregroundColor ?? DesignColors.gray700;
      border = borderColor ?? DesignColors.gray400;
    }

    return Container(
      height: DesignSpacing.badgeHeight,
      padding: EdgeInsets.symmetric(horizontal: DesignSpacing.sm),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DesignRadius.badge),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            SizedBox(width: DesignSpacing.xxs),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: DesignTypography.labelSm,
              fontWeight: DesignTypography.semiBold,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// 💬 PremiumDialog — Professional modal dialog
// =============================================================================

class PremiumDialog extends StatelessWidget {
  final String title;
  final Widget content;
  final Widget? actions;
  final VoidCallback? onClose;
  final double width;
  final bool showCloseButton;
  final bool isDismissible;

  const PremiumDialog({
    super.key,
    required this.title,
    required this.content,
    this.actions,
    this.onClose,
    this.width = DesignSpacing.formMaxWidth,
    this.showCloseButton = true,
    this.isDismissible = true,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: DesignSpacing.xl,
        vertical: DesignSpacing.xxl,
      ),
      child: Container(
        width: width,
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
        decoration: BoxDecoration(
          color: DesignColors.surface,
          borderRadius: BorderRadius.circular(DesignRadius.dialog),
          boxShadow: DesignShadow.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: EdgeInsets.fromLTRB(DesignSpacing.xl, DesignSpacing.lg, DesignSpacing.md, DesignSpacing.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: DesignTypography.headingMd,
                        fontWeight: DesignTypography.bold,
                        color: DesignColors.textPrimary,
                      ),
                    ),
                  ),
                  if (showCloseButton)
                    IconButton(
                      icon: Icon(Icons.close, size: 20, color: DesignColors.iconSecondary),
                      onPressed: onClose ?? () => Navigator.pop(context),
                      padding: EdgeInsets.all(DesignSpacing.xs),
                      constraints: BoxConstraints(),
                    ),
                ],
              ),
            ),
            Divider(height: 1, color: DesignColors.borderSubtle),
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(DesignSpacing.xl),
                child: content,
              ),
            ),
            // Actions
            if (actions != null) ...[
              Divider(height: 1, color: DesignColors.borderSubtle),
              Container(
                padding: EdgeInsets.fromLTRB(DesignSpacing.xl, DesignSpacing.md, DesignSpacing.xl, DesignSpacing.lg),
                alignment: Alignment.centerRight,
                child: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// 📊 PremiumDataTable — Professional data table with sticky headers
// =============================================================================

class PremiumDataTable extends StatelessWidget {
  final List<String> columnHeaders;
  final List<double>? columnFlex;
  final int rowCount;
  final Widget Function(int rowIndex) buildRow;
  final VoidCallback? onHeaderSort;
  final int? sortColumnIndex;
  final bool ascending;
  final bool showHeader;
  final double rowHeight;
  final Color? headerColor;

  const PremiumDataTable({
    super.key,
    required this.columnHeaders,
    this.columnFlex,
    required this.rowCount,
    required this.buildRow,
    this.onHeaderSort,
    this.sortColumnIndex,
    this.ascending = true,
    this.showHeader = true,
    this.rowHeight = DesignSpacing.tableRowHeight,
    this.headerColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showHeader)
          Container(
            padding: EdgeInsets.symmetric(horizontal: DesignSpacing.md),
            decoration: BoxDecoration(
              color: headerColor ?? DesignColors.surfaceSecondary,
              border: Border(bottom: BorderSide(color: DesignColors.borderSubtle, width: 1.5)),
            ),
            child: Row(
              children: List.generate(columnHeaders.length, (index) {
                final flex = columnFlex?[index] ?? 1.0;
                return Expanded(
                  flex: flex.toInt(),
                  child: MouseRegion(
                    cursor: onHeaderSort != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
                    child: Container(
                      height: rowHeight,
                      padding: EdgeInsets.symmetric(horizontal: DesignSpacing.sm),
                      child: Row(
                        children: [
                          Text(
                            columnHeaders[index],
                            style: TextStyle(
                              fontSize: DesignTypography.tableHeader,
                              fontWeight: DesignTypography.semiBold,
                              color: DesignColors.textSecondary,
                              letterSpacing: DesignTypography.trackingWide,
                            ),
                          ),
                          if (onHeaderSort != null && sortColumnIndex == index)
                            Icon(
                              ascending ? Icons.arrow_upward : Icons.arrow_downward,
                              size: 16,
                              color: DesignColors.iconPrimary,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        Expanded(
          child: ListView.separated(
            itemCount: rowCount,
            separatorBuilder: (_, __) => Divider(height: 1, color: DesignColors.borderSubtle),
            itemBuilder: (context, index) => buildRow(index),
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// 📑 PremiumPageHeader — Consistent page header with actions
// =============================================================================

class PremiumPageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;
  final List<Widget>? actions;
  final IconData? icon;
  final Widget? leading;

  const PremiumPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.actions,
    this.icon,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leading != null) ...[
          leading!,
          SizedBox(width: DesignSpacing.lg),
        ],
        if (icon != null) ...[
          Container(
            padding: EdgeInsets.all(DesignSpacing.sm),
            decoration: BoxDecoration(
              color: DesignColors.navy100,
              borderRadius: BorderRadius.circular(DesignRadius.md),
            ),
            child: Icon(icon, color: DesignColors.navy700, size: 24),
          ),
          SizedBox(width: DesignSpacing.lg),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: DesignTypography.headingLg,
                  fontWeight: DesignTypography.bold,
                  color: DesignColors.textPrimary,
                ),
              ),
              if (subtitle != null) ...[
                SizedBox(height: DesignSpacing.xxs),
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: DesignTypography.bodyMd,
                    color: DesignColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (action != null) ...[
          SizedBox(width: DesignSpacing.lg),
          action!,
        ],
        if (actions != null) ...[
          SizedBox(width: DesignSpacing.lg),
          Row(children: actions!),
        ],
      ],
    );
  }
}

// =============================================================================
// 🌫️ PremiumEmptyState — Elegant empty state
// =============================================================================

class PremiumEmptyState extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? action;
  final double? width;

  const PremiumEmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.action,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width ?? 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon ?? Icons.inbox_outlined,
              size: 64,
              color: DesignColors.iconDisabled,
            ),
            SizedBox(height: DesignSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: DesignTypography.headingSm,
                fontWeight: DesignTypography.semiBold,
                color: DesignColors.textPrimary,
              ),
            ),
            if (subtitle != null) ...[
              SizedBox(height: DesignSpacing.xs),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: DesignTypography.bodyMd,
                  color: DesignColors.textSecondary,
                ),
              ),
            ],
            if (action != null) ...[
              SizedBox(height: DesignSpacing.xl),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// ⚠️ PremiumErrorState — Error state with retry
// =============================================================================

class PremiumErrorState extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final String? actionLabel;

  const PremiumErrorState({
    super.key,
    required this.message,
    this.onRetry,
    this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: DesignColors.error700,
            ),
            SizedBox(height: DesignSpacing.lg),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: DesignTypography.headingSm,
                fontWeight: DesignTypography.semiBold,
                color: DesignColors.textPrimary,
              ),
            ),
            if (onRetry != null) ...[
              SizedBox(height: DesignSpacing.xl),
              PremiumButton(
                label: actionLabel ?? 'إعادة المحاولة',
                icon: Icons.refresh,
                onPressed: onRetry,
                type: PremiumButtonType.secondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// 🔄 PremiumSkeleton — Loading skeleton placeholder
// =============================================================================

class PremiumSkeleton extends StatefulWidget {
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final bool isCircular;

  const PremiumSkeleton({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.isCircular = false,
  });

  @override
  State<PremiumSkeleton> createState() => _PremiumSkeletonState();
}

class _PremiumSkeletonState extends State<PremiumSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1500),
    );
    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ??
                (widget.isCircular
                    ? BorderRadius.circular(widget.height ?? 0 / 2)
                    : BorderRadius.circular(DesignRadius.sm)),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                DesignColors.gray200,
                DesignColors.gray100,
                DesignColors.gray300.withOpacity(_animation.value.clamp(0.0, 1.0)),
                DesignColors.gray200,
              ],
              stops: const [0.0, 0.3, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}

// =============================================================================
// 🔍 PremiumSearchField — Search input with icon
// =============================================================================

class PremiumSearchField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final bool autofocus;
  final FocusNode? focusNode;

  const PremiumSearchField({
    super.key,
    required this.controller,
    this.hint = 'بحث...',
    this.onChanged,
    this.onClear,
    this.autofocus = false,
    this.focusNode,
  });

  @override
  State<PremiumSearchField> createState() => _PremiumSearchFieldState();
}

class _PremiumSearchFieldState extends State<PremiumSearchField> {
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _hasText = widget.controller.text.isNotEmpty;
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    setState(() => _hasText = widget.controller.text.isNotEmpty);
    widget.onChanged?.call(widget.controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: DesignSpacing.inputHeight,
      decoration: BoxDecoration(
        color: DesignColors.surface,
        borderRadius: BorderRadius.circular(DesignRadius.input),
        border: Border.all(color: DesignColors.borderSubtle, width: 1.5),
      ),
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.only(left: DesignSpacing.md),
            child: Icon(Icons.search, size: 20, color: DesignColors.iconSecondary),
          ),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              autofocus: widget.autofocus,
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: TextStyle(color: DesignColors.textMuted),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: DesignSpacing.md,
                  vertical: DesignSpacing.sm,
                ),
              ),
              style: TextStyle(
                fontSize: DesignTypography.bodyMd,
                color: DesignColors.textPrimary,
              ),
            ),
          ),
          if (_hasText)
            Padding(
              padding: EdgeInsets.only(right: DesignSpacing.xs),
              child: IconButton(
                icon: Icon(Icons.clear, size: 18, color: DesignColors.iconSecondary),
                onPressed: () {
                  widget.controller.clear();
                  widget.onClear?.call();
                },
                padding: EdgeInsets.all(DesignSpacing.xxs),
                constraints: BoxConstraints(),
              ),
            ),
        ],
      ),
    );
  }
}
