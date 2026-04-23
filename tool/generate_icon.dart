// tool/generate_icon.dart
//
// Generates the kawaii launcher icon programmatically (no Photoshop needed).
// Run with:  dart run tool/generate_icon.dart
//
// Design:
//   • Radial gradient background  #FFD6E0 (center) → #FF4D77 (edge)
//   • White rounded card
//   • Pink 3×3 tic-tac-toe grid
//   • Heart  ♥  in centre cell  (deep pink)
//   • X      ╳  in top-left     (Yuki blue)
//   • O      ○  in bottom-right (Rei purple)
//   • Gold sparkle ✦ stars in corners
//
// Outputs:
//   assets/icon/app_icon.png            – 1024×1024 solid bg  (regular icon)
//   assets/icon/app_icon_foreground.png – 1024×1024 transparent (adaptive layer)

import 'dart:io';
import 'dart:math';

import 'package:image/image.dart' as img;

// ── Canvas ─────────────────────────────────────────────────────────────────
const int _S = 1024;

void main() async {
  Directory('assets/icon').createSync(recursive: true);

  final solid = _buildIcon(transparent: false);
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(solid));
  print('✓  assets/icon/app_icon.png');

  final fg = _buildIcon(transparent: true);
  File(
    'assets/icon/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(fg));
  print('✓  assets/icon/app_icon_foreground.png');

  print('\nDone! Now run:  dart run flutter_launcher_icons');
}

// ── Build icon ──────────────────────────────────────────────────────────────
img.Image _buildIcon({required bool transparent}) {
  final im = img.Image(width: _S, height: _S);
  final cx = _S ~/ 2;
  final cy = _S ~/ 2;

  // ── 1. Background ─────────────────────────────────────────────────────────
  if (transparent) {
    // Fully transparent – content only (foreground layer for adaptive icon)
    for (int y = 0; y < _S; y++) {
      for (int x = 0; x < _S; x++) {
        im.setPixel(x, y, img.ColorRgba8(0, 0, 0, 0));
      }
    }
  } else {
    // Radial gradient: #FFD6E0 at centre → #FF4D77 at edges
    for (int y = 0; y < _S; y++) {
      for (int x = 0; x < _S; x++) {
        final dx = (x - cx) / cx;
        final dy = (y - cy) / cy;
        final t = (sqrt(dx * dx + dy * dy) / sqrt(2)).clamp(0.0, 1.0);
        im.setPixel(
          x,
          y,
          img.ColorRgba8(
            _lerp(0xFF, 0xFF, t), // R: stays at 255
            _lerp(0xD6, 0x4D, t), // G: 214 → 77
            _lerp(0xE0, 0x77, t), // B: 224 → 119
            255,
          ),
        );
      }
    }
  }

  // ── 2. White rounded card ─────────────────────────────────────────────────
  final cardPad = (_S * 0.10).toInt();
  final cardRad = (_S * 0.085).toInt();
  _fillRoundedRect(
    im,
    cardPad,
    cardPad,
    _S - cardPad,
    _S - cardPad,
    cardRad,
    255,
    255,
    255,
    transparent ? 210 : 245,
  );

  // ── 3. Tic-tac-toe grid ───────────────────────────────────────────────────
  final gPad = (_S * 0.22).toInt();
  final gEnd = _S - gPad;
  final gSpan = gEnd - gPad;
  final cell = gSpan ~/ 3;
  final lw = max(7, _S ~/ 78); // line width

  for (int i = 1; i <= 2; i++) {
    final off = gPad + i * cell;
    // Vertical
    img.fillRect(
      im,
      x1: off - lw ~/ 2,
      y1: gPad + lw,
      x2: off + lw ~/ 2,
      y2: gEnd - lw,
      color: img.ColorRgba8(0xFF, 0x8F, 0xAB, 200),
    );
    // Horizontal
    img.fillRect(
      im,
      x1: gPad + lw,
      y1: off - lw ~/ 2,
      x2: gEnd - lw,
      y2: off + lw ~/ 2,
      color: img.ColorRgba8(0xFF, 0x8F, 0xAB, 200),
    );
  }

  // Cell centres
  final c0 = gPad + cell ~/ 2;
  final c1 = gPad + cell + cell ~/ 2;
  final c2 = gPad + 2 * cell + cell ~/ 2;
  final objR = (cell * 0.30).toInt();

  // ── 4. ♥ Heart in centre (1,1) ────────────────────────────────────────────
  _drawHeart(im, c1, c1, objR, 0xFF, 0x4D, 0x77, 255);

  // ── 5. ╳ X in top-left (0,0) ─────────────────────────────────────────────
  _drawX(im, c0, c0, objR, 0x7E, 0xC8, 0xE3, 255);

  // ── 6. ○ O in bottom-right (2,2) ─────────────────────────────────────────
  _drawCircleRing(im, c2, c2, objR, max(4, objR ~/ 5), 0x9B, 0x72, 0xCF, 255);

  // ── 7. ✦ Sparkle stars in corners ────────────────────────────────────────
  _drawStar(
    im,
    (_S * 0.13).toInt(),
    (_S * 0.11).toInt(),
    (_S * 0.038).toInt(),
    0xFF,
    0xF0,
    0x80,
    255,
  );
  _drawStar(
    im,
    (_S * 0.87).toInt(),
    (_S * 0.11).toInt(),
    (_S * 0.030).toInt(),
    0xFF,
    0xF0,
    0x80,
    255,
  );
  _drawStar(
    im,
    (_S * 0.11).toInt(),
    (_S * 0.87).toInt(),
    (_S * 0.025).toInt(),
    0xFF,
    0xF0,
    0x80,
    255,
  );
  _drawStar(
    im,
    (_S * 0.88).toInt(),
    (_S * 0.88).toInt(),
    (_S * 0.033).toInt(),
    0xFF,
    0xF0,
    0x80,
    255,
  );

  return im;
}

// ── Helpers ─────────────────────────────────────────────────────────────────
int _lerp(int a, int b, double t) => (a + (b - a) * t).round().clamp(0, 255);

void _fillRoundedRect(
  img.Image im,
  int x1,
  int y1,
  int x2,
  int y2,
  int r,
  int red,
  int green,
  int blue,
  int alpha,
) {
  final c = img.ColorRgba8(red, green, blue, alpha);
  // Centre horizontal strip
  img.fillRect(im, x1: x1, y1: y1 + r, x2: x2, y2: y2 - r, color: c);
  // Centre vertical strip
  img.fillRect(im, x1: x1 + r, y1: y1, x2: x2 - r, y2: y2, color: c);
  // Four rounded corners
  for (final rec in [
    (x1 + r, y1 + r),
    (x2 - r, y1 + r),
    (x1 + r, y2 - r),
    (x2 - r, y2 - r),
  ]) {
    final (cx, cy) = rec;
    for (int py = cy - r; py <= cy + r; py++) {
      for (int px = cx - r; px <= cx + r; px++) {
        if (px < 0 || py < 0 || px >= im.width || py >= im.height) continue;
        final dx = px - cx;
        final dy = py - cy;
        if (dx * dx + dy * dy <= r * r) im.setPixel(px, py, c);
      }
    }
  }
}

/// Heart curve: (x²+y²-1)³ ≤ x²·y³  (y positive = upward)
void _drawHeart(
  img.Image im,
  int cx,
  int cy,
  int r,
  int red,
  int green,
  int blue,
  int alpha,
) {
  final c = img.ColorRgba8(red, green, blue, alpha);
  final bound = (r * 2.2).ceil();
  for (int py = cy - bound; py <= cy + bound; py++) {
    for (int px = cx - bound; px <= cx + bound; px++) {
      if (px < 0 || py < 0 || px >= im.width || py >= im.height) continue;
      final x = (px - cx) / (r * 0.72);
      final y = (cy - py) / (r * 0.72); // flip y so heart points up
      final v = pow(x * x + y * y - 1, 3) - x * x * pow(y, 3);
      if (v <= 0) im.setPixel(px, py, c);
    }
  }
}

void _drawX(
  img.Image im,
  int cx,
  int cy,
  int r,
  int red,
  int green,
  int blue,
  int alpha,
) {
  final c = img.ColorRgba8(red, green, blue, alpha);
  final thick = max(8, r ~/ 4).toDouble();
  img.drawLine(
    im,
    x1: cx - r,
    y1: cy - r,
    x2: cx + r,
    y2: cy + r,
    color: c,
    thickness: thick,
  );
  img.drawLine(
    im,
    x1: cx + r,
    y1: cy - r,
    x2: cx - r,
    y2: cy + r,
    color: c,
    thickness: thick,
  );
}

void _drawCircleRing(
  img.Image im,
  int cx,
  int cy,
  int r,
  int thick,
  int red,
  int green,
  int blue,
  int alpha,
) {
  final c = img.ColorRgba8(red, green, blue, alpha);
  final outer = (r + thick).toDouble();
  final inner = (r - thick).toDouble();
  for (int py = cy - r - thick; py <= cy + r + thick; py++) {
    for (int px = cx - r - thick; px <= cx + r + thick; px++) {
      if (px < 0 || py < 0 || px >= im.width || py >= im.height) continue;
      final dx = (px - cx).toDouble();
      final dy = (py - cy).toDouble();
      final dist2 = dx * dx + dy * dy;
      if (dist2 <= outer * outer && dist2 >= inner * inner) {
        im.setPixel(px, py, c);
      }
    }
  }
}

/// 4-pointed sparkle star  ✦
void _drawStar(
  img.Image im,
  int cx,
  int cy,
  int r,
  int red,
  int green,
  int blue,
  int alpha,
) {
  final c = img.ColorRgba8(red, green, blue, alpha);
  final thick = max(3, r ~/ 4).toDouble();
  // Cardinal rays (long)
  img.drawLine(
    im,
    x1: cx - r,
    y1: cy,
    x2: cx + r,
    y2: cy,
    color: c,
    thickness: thick,
  );
  img.drawLine(
    im,
    x1: cx,
    y1: cy - r,
    x2: cx,
    y2: cy + r,
    color: c,
    thickness: thick,
  );
  // Diagonal rays (shorter)
  final d = (r * 0.6).toInt();
  final thinThick = max(2, r ~/ 6).toDouble();
  img.drawLine(
    im,
    x1: cx - d,
    y1: cy - d,
    x2: cx + d,
    y2: cy + d,
    color: c,
    thickness: thinThick,
  );
  img.drawLine(
    im,
    x1: cx + d,
    y1: cy - d,
    x2: cx - d,
    y2: cy + d,
    color: c,
    thickness: thinThick,
  );
}
