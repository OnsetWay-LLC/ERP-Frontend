// ============================================================================
// 🎨 OnsetWay Design System v2.0 — Premium Enterprise ERP
// ============================================================================
//
// A refined, professional design system for desktop-first enterprise applications.
// Optimized for long working sessions, high information density, and RTL support.
// ============================================================================

import 'package:flutter/material.dart';

// =============================================================================
// 📐 Enhanced Spacing Scale — Desktop-optimized 8pt grid
// =============================================================================

abstract final class DesignSpacing {
  DesignSpacing._();

  // Base scale (4px increments)
  static const double xxxs = 2.0;   // Icon-to-label micro gaps
  static const double xxs = 4.0;    // Tight inline gaps
  static const double xs = 8.0;     // Compact padding
  static const double sm = 12.0;    // Form field internal gaps
  static const double md = 16.0;    // Default component padding
  static const double lg = 20.0;    // Card internal padding
  static const double xl = 24.0;    // Section gaps, dialog padding
  static const double xxl = 32.0;   // Major section separation
  static const double xxxl = 40.0;  // Page-level rhythm
  static const double h1 = 48.0;    // Hero sections

  // Desktop-specific semantic spacing
  static const double sidebarWidth = 260.0;        // Expanded sidebar
  static const double sidebarCollapsed = 64.0;     // Mini sidebar
  static const double appBarHeight = 56.0;         // Top bar height
  static const double contentMaxWidth = 1400.0;    // Max content width
  static const double formMaxWidth = 600.0;        // Dialog/form max width
  static const double tableRowHeight = 56.0;       // Minimum row height
  static const double denseRowHeight = 44.0;       // Dense table rows

  // Component heights
  static const double inputHeight = 48.0;
  static const double inputHeightDense = 40.0;
  static const double buttonHeight = 44.0;
  static const double chipHeight = 32.0;
  static const double badgeHeight = 24.0;

  // Avatars
  static const double avatarSm = 32.0;
  static const double avatarMd = 40.0;
  static const double avatarLg = 56.0;
}

// =============================================================================
// 🔵 Enhanced Radius Scale — Professional rounded corners
// =============================================================================

abstract final class DesignRadius {
  DesignRadius._();

  static const double xs = 4.0;     // Subtle rounding, tables
  static const double sm = 6.0;     // Badges, chips
  static const double md = 8.0;     // Inputs, buttons (default)
  static const double lg = 12.0;    // Cards, dialogs
  static const double xl = 16.0;    // Large modals
  static const double xxl = 24.0;   // Hero cards
  static const double full = 999.0; // Pills

  // Semantic aliases
  static const double button = md;
  static const double input = md;
  static const double card = lg;
  static const double dialog = lg;
  static const double tooltip = sm;
  static const double badge = sm;
  static const double chip = full;
  static const double avatar = full;
  static const double tableCell = xs;

  static BorderRadius get cardBorder => BorderRadius.circular(card);
  static BorderRadius get dialogBorder => BorderRadius.circular(dialog);
  static BorderRadius get buttonBorder => BorderRadius.circular(button);
  static BorderRadius get inputBorder => BorderRadius.circular(input);
  static BorderRadius get chipBorder => BorderRadius.circular(chip);
  static BorderRadius get badgeBorder => BorderRadius.circular(badge);
}

// =============================================================================
// 🔤 Enhanced Typography — Clear hierarchy for data-dense interfaces
// =============================================================================

abstract final class DesignTypography {
  DesignTypography._();

  // Font sizes
  static const double displayLg = 32.0;
  static const double displayMd = 28.0;
  static const double displaySm = 24.0;
  static const double headingLg = 22.0;   // Page titles
  static const double headingMd = 18.0;   // Section headers
  static const double headingSm = 16.0;   // Card titles
  static const double titleLg = 16.0;
  static const double titleMd = 14.0;
  static const double titleSm = 12.0;
  static const double bodyLg = 15.0;
  static const double bodyMd = 14.0;      // Default body
  static const double bodySm = 13.0;
  static const double labelLg = 14.0;     // Button text
  static const double labelMd = 12.0;     // Secondary labels
  static const double labelSm = 11.0;     // Badges, tags
  static const double overline = 10.0;
  static const double caption = 11.0;
  static const double code = 13.0;

  // Font weights
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  static const FontWeight extraBold = FontWeight.w800;

  // Line heights (desktop-optimized for readability)
  static const double lineHeightTight = 1.25;
  static const double lineHeightNormal = 1.5;
  static const double lineHeightRelaxed = 1.6;

  // Letter spacing
  static const double trackingTight = -0.5;
  static const double trackingNormal = 0.0;
  static const double trackingWide = 0.3;
  static const double trackingWidest = 0.8;

  // Table-specific typography
  static const double tableHeader = 11.0;
  static const double tableCell = 13.0;
}

// =============================================================================
// 🎨 Premium Color Palette — Navy-based professional scheme
// =============================================================================

abstract final class DesignColors {
  DesignColors._();

  // ── Brand Navy Scale ───────────────────────────────────────────────────────
  static const Color navy900 = Color(0xFF0A1929);   // Darkest
  static const Color navy800 = Color(0xFF1E3A5F);
  static const Color navy700 = Color(0xFF2F496E);   // Primary brand
  static const Color navy600 = Color(0xFF3D5A80);   // Hover state
  static const Color navy500 = Color(0xFF4A6B8A);
  static const Color navy400 = Color(0xFF6D8FAD);
  static const Color navy300 = Color(0xFF94AFC9);
  static const Color navy200 = Color(0xFFB8CFE5);
  static const Color navy100 = Color(0xFFDCE8F3);   // Soft backgrounds
  static const Color navy50 = Color(0xFFF0F4F9);

  // ── Neutral Grayscale ──────────────────────────────────────────────────────
  static const Color gray900 = Color(0xFF1A202C);   // Text primary
  static const Color gray800 = Color(0xFF2D3748);
  static const Color gray700 = Color(0xFF4A5568);   // Text secondary
  static const Color gray600 = Color(0xFF718096);   // Text muted
  static const Color gray500 = Color(0xFFA0AEC0);
  static const Color gray400 = Color(0xFFCBD5E0);
  static const Color gray300 = Color(0xFFE2E8F0);   // Borders
  static const Color gray200 = Color(0xFFEDF2F7);   // Surface tertiary
  static const Color gray100 = Color(0xFFF7FAFC);   // Surface secondary
  static const Color gray50 = Color(0xFFFAFAFA);
  static const Color white = Color(0xFFFFFFFF);

  // ── Semantic Colors ────────────────────────────────────────────────────────
  // Success
  static const Color success700 = Color(0xFF059669);
  static const Color success600 = Color(0xFF10B981);
  static const Color success100 = Color(0xFFD1FAE5);
  
  // Error
  static const Color error700 = Color(0xFFDC2626);
  static const Color error600 = Color(0xFFEF4444);
  static const Color error100 = Color(0xFFFEE2E2);
  
  // Warning
  static const Color warning700 = Color(0xFFD97706);
  static const Color warning600 = Color(0xFFF59E0B);
  static const Color warning100 = Color(0xFFFEF3C7);
  
  // Info
  static const Color info700 = Color(0xFF0284C7);
  static const Color info600 = Color(0xFF0EA5E9);
  static const Color info100 = Color(0xFFE0F2FE);

  // ── Surface Colors (Light Mode) ────────────────────────────────────────────
  static const Color surface = white;
  static const Color surfaceSecondary = gray100;
  static const Color surfaceTertiary = gray200;
  static const Color surfaceRaised = white;
  
  // ── Background Colors ──────────────────────────────────────────────────────
  static const Color background = gray50;
  static const Color backgroundSurface = gray100;
  
  // ── Border Colors ──────────────────────────────────────────────────────────
  static const Color borderSubtle = gray300;
  static const Color borderDefault = gray400;
  static const Color borderFocus = navy600;
  
  // ── Text Colors ────────────────────────────────────────────────────────────
  static const Color textPrimary = gray900;
  static const Color textSecondary = gray700;
  static const Color textMuted = gray600;
  static const Color textDisabled = gray500;
  static const Color textInverse = white;
  static const Color textOnPrimary = white;
  
  // ── Icon Colors ────────────────────────────────────────────────────────────
  static const Color iconPrimary = gray700;
  static const Color iconSecondary = gray600;
  static const Color iconDisabled = gray400;
  static const Color iconOnPrimary = white;
  
  // ── Input Colors ───────────────────────────────────────────────────────────
  static const Color inputFill = surface;
  static const Color inputFillDisabled = gray100;
  static const Color inputBorder = gray300;
  static const Color inputBorderFocused = navy600;
  static const Color inputBorderError = error600;
  static const Color inputText = textPrimary;
  static const Color inputPlaceholder = textMuted;
  
  // ── Sidebar Colors ─────────────────────────────────────────────────────────
  static const Color sidebarBg = navy700;
  static const Color sidebarItemHover = Color(0x1AFFFFFF);
  static const Color sidebarItemSelected = Color(0x26FFFFFF);
  static const Color sidebarText = navy100;
  static const Color sidebarTextActive = white;
  static const Color sidebarIcon = navy200;
  static const Color sidebarIconActive = white;

  // ── AppBar Colors ──────────────────────────────────────────────────────────
  static const Color appBarBg = surface;
  static const Color appBarBorder = borderSubtle;
  
  // ── Shadow Colors ──────────────────────────────────────────────────────────
  static const Color shadowColor = Color(0x1A000000);
  static const Color shadowColorHeavy = Color(0x26000000);
  
  // ── Overlay/Backdrop ───────────────────────────────────────────────────────
  static const Color overlay = Color(0x66000000);
  static const Color backdrop = Color(0x8A000000);

  // ── Helper Methods ─────────────────────────────────────────────────────────
  
  /// Get status colors for badges
  static ({Color bg, Color fg, Color border}) getStatusColors(String status) {
    return switch (status.toLowerCase()) {
      'active' || 'activated' || 'verified' || 'success' => (
        bg: success100,
        fg: success700,
        border: success600,
      ),
      'inactive' || 'expired' || 'error' || 'failed' => (
        bg: error100,
        fg: error700,
        border: error600,
      ),
      'pending' || 'waiting' || 'processing' => (
        bg: warning100,
        fg: warning700,
        border: warning600,
      ),
      'email_verified' || 'partial' => (
        bg: info100,
        fg: info700,
        border: info600,
      ),
      'initialized' || 'draft' => (
        bg: gray200,
        fg: gray700,
        border: gray600,
      ),
      _ => (
        bg: gray100,
        fg: gray700,
        border: gray500,
      ),
    };
  }

  /// Get action type colors for logs
  static ({Color bg, Color fg, IconData icon}) getActionColors(String action) {
    return switch (action.toLowerCase()) {
      'generated' || 'create' => (
        bg: warning100,
        fg: warning700,
        icon: Icons.vpn_key_outlined,
      ),
      'sent' || 'send' => (
        bg: info100,
        fg: info700,
        icon: Icons.send_outlined,
      ),
      'verified' || 'verify' || 'success' => (
        bg: success100,
        fg: success700,
        icon: Icons.verified_user_outlined,
      ),
      'deleted' || 'remove' => (
        bg: error100,
        fg: error700,
        icon: Icons.delete_outline,
      ),
      'updated' || 'edit' => (
        bg: navy100,
        fg: navy700,
        icon: Icons.edit_outlined,
      ),
      _ => (
        bg: gray100,
        fg: gray700,
        icon: Icons.info_outline,
      ),
    };
  }
}

// =============================================================================
// 🌑 Dark Mode Colors (Future-ready)
// =============================================================================

abstract final class DesignColorsDark {
  DesignColorsDark._();

  // Surfaces
  static const Color surface = Color(0xFF1A202C);
  static const Color surfaceSecondary = Color(0xFF2D3748);
  static const Color surfaceTertiary = Color(0xFF4A5568);
  static const Color background = Color(0xFF171923);
  
  // Text
  static const Color textPrimary = Color(0xFFF7FAFC);
  static const Color textSecondary = Color(0xFFE2E8F0);
  static const Color textMuted = Color(0xFFA0AEC0);
  
  // Borders
  static const Color borderSubtle = Color(0xFF4A5568);
  static const Color borderDefault = Color(0xFF718096);
  
  // Semantic (adjusted for dark mode contrast)
  static const Color success = Color(0xFF34D399);
  static const Color error = Color(0xFFFC8181);
  static const Color warning = Color(0xFFFBBF24);
  static const Color info = Color(0xFF63B3ED);
}

// =============================================================================
// 🎬 Motion & Animation — ERP-appropriate, no bounce
// =============================================================================

abstract final class DesignMotion {
  DesignMotion._();

  // Duration tokens
  static const Duration instant = Duration(milliseconds: 50);
  static const Duration micro = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 300);
  static const Duration slower = Duration(milliseconds: 400);

  // Curves (no bounce/elastic for professional feel)
  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve easeInOut = Curves.easeInOut;
  static const Curve easeIn = Curves.easeIn;
  static const Curve standard = Curves.easeOutCubic;
  static const Curve decelerate = Curves.decelerate;
  static const Curve linear = Curves.linear;

  // Reduced motion helper
  static Duration duration(BuildContext context, Duration d) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return reduce ? Duration.zero : d;
  }

  static Curve curve(BuildContext context, Curve c) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return reduce ? Curves.linear : c;
  }
}

// =============================================================================
// 💠 Elevation & Shadows — Subtle depth for desktop
// =============================================================================

abstract final class DesignShadow {
  DesignShadow._();

  static const List<BoxShadow> none = [];

  static const List<BoxShadow> xs = [
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 2),
  ];

  static const List<BoxShadow> sm = [
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x08000000), offset: Offset(0, 2), blurRadius: 4),
  ];

  static const List<BoxShadow> md = [
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 2), blurRadius: 4),
    BoxShadow(color: Color(0x08000000), offset: Offset(0, 4), blurRadius: 8),
  ];

  static const List<BoxShadow> lg = [
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 4), blurRadius: 8),
    BoxShadow(color: Color(0x08000000), offset: Offset(0, 8), blurRadius: 16),
  ];

  static const List<BoxShadow> xl = [
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 8), blurRadius: 16),
    BoxShadow(color: Color(0x08000000), offset: Offset(0, 16), blurRadius: 32),
  ];

  static const List<BoxShadow> dialog = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 12), blurRadius: 24),
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 24), blurRadius: 48),
  ];

  // Sidebar elevation
  static const List<BoxShadow> sidebar = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(2, 0), blurRadius: 8),
  ];
}
