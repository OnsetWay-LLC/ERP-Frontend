import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../animations/fade_up_widget.dart';
import '../animations/slide_in_text_widget.dart';
import '../animations/draw_line_widget.dart';
import '../animations/shine_text_widget.dart';
import '../animations/pulse_travel_widget.dart';

class LogoTextSection extends StatelessWidget {
  const LogoTextSection({super.key});

  static const Color _iceBlue = Color(0xFF7BBDE8);
  static const Color _offWhite = Color(0xFFF8F7F3);
  static const Color _beige = Color(0xCCC2B2A3);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── "OW" — gradient text via Paint.shader (no ShaderMask, no halo) ──
        SlideInTextWidget(
          delay: const Duration(milliseconds: 300),
          child: ShineTextWidget(fontSize: 148),
        ),

        // ── Gap so divider never looks like an underscore ──────────────────
        const SizedBox(height: 12),

        // ── Divider: draw animation + travelling pulse dot ─────────────────
        DrawLineWidget(
          delay: const Duration(milliseconds: 800),
          child: const PulseTravelWidget(),
        ),

        const SizedBox(height: 20),

        // ── "ONSET WAY" ───────────────────────────────────────────────────
        FadeUpWidget(
          delay: const Duration(milliseconds: 1000),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'ONSET',
                style: GoogleFonts.montserrat(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: _offWhite,
                  letterSpacing: 10,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'WAY',
                style: GoogleFonts.montserrat(
                  fontSize: 26,
                  fontWeight: FontWeight.w300,
                  color: _iceBlue,
                  letterSpacing: 10,
                  shadows: const [
                    Shadow(color: Color(0x667BBDE8), blurRadius: 16),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // ── "SMART ERP SYSTEM" ────────────────────────────────────────────
        FadeUpWidget(
          delay: const Duration(milliseconds: 1200),
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'SMART ',
                  style: GoogleFonts.shareTechMono(
                    fontSize: 11.5,
                    letterSpacing: 9,
                    color: _beige,
                  ),
                ),
                TextSpan(
                  text: 'ERP',
                  style: GoogleFonts.shareTechMono(
                    fontSize: 11.5,
                    letterSpacing: 9,
                    color: _iceBlue,
                    fontWeight: FontWeight.bold,
                    shadows: const [
                      Shadow(color: Color(0x447BBDE8), blurRadius: 10),
                    ],
                  ),
                ),
                TextSpan(
                  text: ' SYSTEM',
                  style: GoogleFonts.shareTechMono(
                    fontSize: 11.5,
                    letterSpacing: 9,
                    color: _beige,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
