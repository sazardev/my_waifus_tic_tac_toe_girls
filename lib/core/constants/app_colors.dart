import 'package:flutter/material.dart';

/// Paleta plana y serena de la app.
///
/// Dirección de diseño: superficies sólidas, jerarquía por tono (no por
/// brillo, gradientes, sombras ni bordes) y un único color de marca
/// (rosa) usado con moderación. Sin gradientes, sin sombras, sin bordes:
/// la separación entre elementos se logra solo con tono y espacio.
/// Los tonos `hairline*` quedan solo como color de pistas de progreso.
class AppColors {
  AppColors._();

  // ── Marca ────────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFFFF8FAB);
  static const Color primaryDark = Color(0xFFE0607A);
  static const Color primaryLight = Color(0xFFFFD6E0);
  static const Color secondary = Color(0xFFB39DDB);
  static const Color accent = Color(0xFFFF7BA3);

  // ── Superficies (oscuras, cálidas, muy cercanas entre sí) ────────────────
  /// Fondo de pantalla.
  static const Color bgDark = Color(0xFF171118);

  /// Fondo alternativo / panel inferior.
  static const Color bgMedium = Color(0xFF1E161E);

  /// Superficie de tarjeta estándar.
  static const Color surface = Color(0xFF231A22);

  /// Superficie un escalón por encima (menús, diálogos, chips).
  static const Color surfaceRaised = Color(0xFF2C222B);

  /// Alias histórico de [surface].
  static const Color cardBg = surface;

  // Superficies claras (legado, poco usadas).
  static const Color bgLight = Color(0xFFFFF0F5);
  static const Color surfaceLight = Color(0xFFFFEBF2);

  // ── Líneas ───────────────────────────────────────────────────────────────
  /// Borde hairline: existe, pero apenas se percibe.
  static const Color hairline = Color(0x14FFFFFF);

  /// Hairline un poco más presente (inputs, elementos interactivos).
  static const Color hairlineStrong = Color(0x26FFFFFF);

  // ── Texto ────────────────────────────────────────────────────────────────
  static const Color textOnDark = Color(0xFFFBF3F6);
  static const Color textSecondary = Color(0xFFCDB8C2);
  static const Color textLight = Color(0xFFA68B99);
  static const Color textMedium = Color(0xFF8A6D7B);
  static const Color textDark = Color(0xFF33202B);

  // ── Acentos ──────────────────────────────────────────────────────────────
  /// Dorado champagne suave (antes: amarillo puro muy saturado).
  static const Color gold = Color(0xFFE3B959);
  static const Color goldDark = Color(0xFFB98F3E);

  // ── Estados ──────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF7FBFA3);
  static const Color danger = Color(0xFFE07A7A);
  static const Color locked = Color(0xFF8E7B86);

  // ── Forma ────────────────────────────────────────────────────────────────
  static const double radiusSm = 12;
  static const double radiusMd = 16;
  static const double radiusLg = 20;
  static const double radiusXl = 24;

  /// Decoración de tarjeta plana del sistema: color sólido, sin borde.
  /// La separación entre superficies se logra solo por tono y espacio.
  static BoxDecoration cardDecoration({
    Color color = surface,
    double radius = radiusLg,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
    );
  }
}

/// Espaciado del sistema (múltiplos de 4, escala corta).
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Padding horizontal estándar de pantalla.
  static const double page = 20;
}

bool isTablet(BuildContext context) =>
    MediaQuery.of(context).size.shortestSide >= 600;

double responsiveValue(
  BuildContext context, {
  required double mobile,
  required double tablet,
}) => isTablet(context) ? tablet : mobile;
