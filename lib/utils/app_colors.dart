import 'package:flutter/material.dart';

class AppColors {
  // ═══════════════════════════════════════════════════════
  //  PALETTE (from reference image)
  // ═══════════════════════════════════════════════════════
  static const Color wheat            = Color(0xFFF5DFBB); // warm cream
  static const Color darkCyan         = Color(0xFF0E9594); // bright teal
  static const Color stormyTeal       = Color(0xFF11686A); // deep teal
  static const Color fieryTerracotta  = Color(0xFFF2542D); // bold orange-red
  static const Color espresso         = Color(0xFF562C2C); // dark brown

  // ═══════════════════════════════════════════════════════
  //  LIGHT THEME  — warm neutral base, all 5 colors pop
  // ═══════════════════════════════════════════════════════
  static const Color lightBg          = Color(0xFFFAF5EE); // warm near-white
  static const Color lightSurface     = Color(0xFFFFFFFF);
  static const Color lightCard        = Color(0xFFFFFAF3); // very faint wheat card

  // Section / card accent colors used prominently in light mode
  static const Color lightHeaderBg    = stormyTeal;          // top header teal
  static const Color lightText        = Color(0xFF2B1A1A);   // dark espresso text
  static const Color lightSubtext     = Color(0xFF6B4C4C);   // muted espresso

  // ═══════════════════════════════════════════════════════
  //  DARK THEME  — deep espresso base, all 5 colors pop
  // ═══════════════════════════════════════════════════════
  static const Color darkBg           = Color(0xFF1C0E0E);   // very deep espresso
  static const Color darkSurface      = Color(0xFF2E1818);   // espresso surface
  static const Color darkCard         = Color(0xFF3D2020);   // card on dark
  static const Color darkText         = wheat;               // wheat as dark mode text

  // ═══════════════════════════════════════════════════════
  //  CARD PALETTE — 5 vivid card backgrounds used in grids
  //  Light: full saturation. Dark: slightly muted.
  // ═══════════════════════════════════════════════════════

  // The 5 card accent combos: [background, text/icon color]
  static const List<List<Color>> cardPalette = [
    [fieryTerracotta, Colors.white],   // 🔥 Terracotta card
    [darkCyan,        Colors.white],   // 🩵 Cyan card
    [stormyTeal,      Colors.white],   // 🌊 Teal card
    [wheat,           espresso],       // 🌾 Wheat card (dark text)
    [espresso,        wheat],          // ☕ Espresso card (wheat text)
  ];

  // Dark mode card palette — slightly darker / richer
  static const List<List<Color>> darkCardPalette = [
    [Color(0xFFD43E1E), Colors.white],   // darker terracotta
    [Color(0xFF0A7A7A), Colors.white],   // darker cyan
    [Color(0xFF0D5153), Colors.white],   // darker teal
    [Color(0xFFD4BB8E), espresso],       // muted wheat
    [Color(0xFF3D1515), wheat],          // very dark espresso
  ];

  // Nav bar
  static const Color lightNav         = Color(0xFFFFFFFF);
  static const Color lightNavBorder   = Color(0xFFE8DDD0);
  static const Color darkNav          = Color(0xFF1C0E0E);
  static const Color darkNavBorder    = Color(0xFF3D2020);

  // Utility
  static const Color white            = Colors.white;
  static const Color black            = Colors.black;
}