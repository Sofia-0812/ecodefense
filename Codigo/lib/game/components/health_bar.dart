import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// HealthBar draws a health bar with a numeric / percentage label to the right.
/// It reads current/max health through callbacks so it always shows up-to-date values.
class HealthBar extends PositionComponent {
  final int Function() getCurrentHealth;
  final int Function() getMaxHealth;
  final double barWidth;
  final double barHeight;

  HealthBar({
    required this.getCurrentHealth,
    required this.getMaxHealth,
    this.barWidth = 48,
    this.barHeight = 8,
    Vector2? position,
  }) : super(
          size: Vector2(barWidth, barHeight),
          position: position ?? Vector2.zero(),
        );

  final Paint _bgPaint = Paint()..color = const Color(0xFF555555);
  final Paint _borderPaint = Paint()
    ..style = PaintingStyle.stroke
    ..color = const Color(0xFF462A17)
    ..strokeWidth = 1.5;

  // vibrant green to stand out on green maps
  static const Color _vividGreen = Color(0xFF39D353);
  static const Color _dangerRed = Color(0xFFD32F2F);

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final int maxH = getMaxHealth();
    final int curH = getCurrentHealth();
    final double pct = maxH > 0 ? (curH / maxH).clamp(0.0, 1.0) : 0.0;

    final Rect bgRect = Rect.fromLTWH(0, 0, barWidth, barHeight);
    final Rect fgRect = Rect.fromLTWH(0, 0, barWidth * pct, barHeight);

    // choose foreground color (red if below 25%)
    final Paint fgPaint = Paint()..color = (pct <= 0.25 ? _dangerRed : _vividGreen);

    // background
    canvas.drawRRect(RRect.fromRectAndRadius(bgRect, const Radius.circular(4)), _bgPaint);
    // foreground
    canvas.drawRRect(RRect.fromRectAndRadius(fgRect, const Radius.circular(4)), fgPaint);
    // border
    canvas.drawRRect(RRect.fromRectAndRadius(bgRect, const Radius.circular(4)), _borderPaint);

    // no text displayed — only the bar to keep HUD clean and compact
  }

  @override
  void update(double dt) {
    super.update(dt);
    // nothing else — bar reads via callbacks each frame when rendered
  }
}
