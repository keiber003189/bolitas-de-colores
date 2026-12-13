import 'package:flutter/material.dart';

import '../config/game_config.dart';

/// Fondo decorativo infantil de Bolitas de Colores.
///
/// Este fondo está pensado para niños pequeños:
/// - colores suaves y alegres
/// - nubes grandes
/// - arcoíris
/// - sol sonriente
/// - estrellitas y burbujas decorativas
///
/// No usa imágenes externas ni internet.
class GameBackground extends StatelessWidget {
  /// Contenido que se dibuja encima del fondo.
  final Widget child;

  const GameBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            GameConfig.backgroundTop,
            GameConfig.backgroundBottom,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _ToddlerBackgroundPainter(),
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Pintor del fondo infantil.
class _ToddlerBackgroundPainter extends CustomPainter {
  const _ToddlerBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double width = size.width;
    final double height = size.height;

    // ========================================================
    // DECORACIONES LEJANAS
    // ========================================================

    _drawRainbow(
      canvas,
      Rect.fromCenter(
        center: Offset(width * 0.18, height * 0.17),
        width: width * 0.34,
        height: height * 0.22,
      ),
    );

    _drawSun(
      canvas,
      Offset(width * 0.83, height * 0.12),
      width * 0.08,
    );

    // ========================================================
    // NUBES
    // ========================================================

    _drawCloud(
      canvas,
      Offset(width * 0.20, height * 0.08),
      width * 0.24,
      0.92,
    );

    _drawCloud(
      canvas,
      Offset(width * 0.63, height * 0.21),
      width * 0.17,
      0.88,
    );

    _drawCloud(
      canvas,
      Offset(width * 0.85, height * 0.28),
      width * 0.20,
      0.84,
    );

    _drawCloud(
      canvas,
      Offset(width * 0.10, height * 0.52),
      width * 0.18,
      0.75,
    );

    _drawCloud(
      canvas,
      Offset(width * 0.92, height * 0.66),
      width * 0.22,
      0.78,
    );

    // ========================================================
    // ESTRELLITAS DECORATIVAS
    // ========================================================

    _drawStar(
      canvas,
      Offset(width * 0.47, height * 0.07),
      10,
      const Color(0xFFFFFFFF),
      0.95,
    );

    _drawStar(
      canvas,
      Offset(width * 0.58, height * 0.11),
      7,
      const Color(0xFFFFF2A6),
      0.95,
    );

    _drawStar(
      canvas,
      Offset(width * 0.74, height * 0.05),
      8,
      const Color(0xFFFFFFFF),
      0.90,
    );

    _drawStar(
      canvas,
      Offset(width * 0.08, height * 0.26),
      9,
      const Color(0xFFFFF2A6),
      0.85,
    );

    _drawStar(
      canvas,
      Offset(width * 0.91, height * 0.39),
      9,
      const Color(0xFFFFFFFF),
      0.90,
    );

    _drawStar(
      canvas,
      Offset(width * 0.12, height * 0.72),
      7,
      const Color(0xFFFFF2A6),
      0.80,
    );

    _drawStar(
      canvas,
      Offset(width * 0.88, height * 0.85),
      8,
      const Color(0xFFFFFFFF),
      0.85,
    );

    // ========================================================
    // BURBUJAS Y CONFETI SUAVE
    // ========================================================

    _drawBubble(
      canvas,
      Offset(width * 0.31, height * 0.16),
      7,
      const Color(0x66FFFFFF),
    );

    _drawBubble(
      canvas,
      Offset(width * 0.68, height * 0.31),
      6,
      const Color(0x55FFFFFF),
    );

    _drawBubble(
      canvas,
      Offset(width * 0.16, height * 0.62),
      8,
      const Color(0x44FFFFFF),
    );

    _drawBubble(
      canvas,
      Offset(width * 0.81, height * 0.58),
      7,
      const Color(0x55FFFFFF),
    );

    _drawBubble(
      canvas,
      Offset(width * 0.26, height * 0.88),
      8,
      const Color(0x44FFFFFF),
    );

    _drawBubble(
      canvas,
      Offset(width * 0.72, height * 0.92),
      6,
      const Color(0x55FFFFFF),
    );

    _drawConfettiDot(
      canvas,
      Offset(width * 0.36, height * 0.24),
      const Color(0x66FF8FB1),
      4,
    );

    _drawConfettiDot(
      canvas,
      Offset(width * 0.79, height * 0.20),
      const Color(0x66FFD93D),
      4,
    );

    _drawConfettiDot(
      canvas,
      Offset(width * 0.23, height * 0.40),
      const Color(0x663D8BFF),
      4,
    );

    _drawConfettiDot(
      canvas,
      Offset(width * 0.90, height * 0.53),
      const Color(0x662ECC71),
      4,
    );

    _drawConfettiDot(
      canvas,
      Offset(width * 0.18, height * 0.80),
      const Color(0x66A55EEA),
      4,
    );

    // ========================================================
    // COLINAS SUAVES EN LA PARTE BAJA
    // ========================================================

    _drawHill(
      canvas,
      size,
      baseYFactor: 0.87,
      heightFactor: 0.11,
      color: const Color(0x88CFF5D6),
    );

    _drawHill(
      canvas,
      size,
      baseYFactor: 0.91,
      heightFactor: 0.10,
      color: const Color(0x88FFF0AE),
    );

    _drawHill(
      canvas,
      size,
      baseYFactor: 0.95,
      heightFactor: 0.09,
      color: const Color(0x88FFD1E8),
    );
  }

  // ==========================================================
  // ARCOÍRIS
  // ==========================================================

  void _drawRainbow(Canvas canvas, Rect rect) {
    final List<Color> colors = <Color>[
      const Color(0xFFFF6B6B),
      const Color(0xFFFFB84D),
      const Color(0xFFFFE066),
      const Color(0xFF6BD98B),
      const Color(0xFF6BA8FF),
      const Color(0xFFB07BFF),
    ];

    double stroke = rect.width * 0.055;

    for (int i = 0; i < colors.length; i++) {
      final Paint paint = Paint()
        ..color = colors[i].withAlpha(210)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true;

      final Rect arcRect = Rect.fromLTWH(
        rect.left + i * stroke * 0.55,
        rect.top + i * stroke * 0.55,
        rect.width - i * stroke * 1.10,
        rect.height - i * stroke * 1.10,
      );

      canvas.drawArc(
        arcRect,
        3.25,
        2.95,
        false,
        paint,
      );
    }
  }

  // ==========================================================
  // SOL SONRIENTE
  // ==========================================================

  void _drawSun(
    Canvas canvas,
    Offset center,
    double radius,
  ) {
    final Paint rayPaint = Paint()
      ..color = const Color(0xFFFFD95C).withAlpha(180)
      ..strokeWidth = radius * 0.20
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    // Rayos.
    for (int i = 0; i < 12; i++) {
      final double angle = (i * 30) * 3.1415926535 / 180.0;
      final Offset start = Offset(
        center.dx + (radius * 1.25) * _cos(angle),
        center.dy + (radius * 1.25) * _sin(angle),
      );
      final Offset end = Offset(
        center.dx + (radius * 1.75) * _cos(angle),
        center.dy + (radius * 1.75) * _sin(angle),
      );

      canvas.drawLine(start, end, rayPaint);
    }

    final Paint sunPaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          const Color(0xFFFFF3A9),
          const Color(0xFFFFD84D),
        ],
      ).createShader(
        Rect.fromCircle(
          center: center,
          radius: radius,
        ),
      )
      ..isAntiAlias = true;

    canvas.drawCircle(center, radius, sunPaint);

    final Paint blushPaint = Paint()
      ..color = const Color(0x44FF8FA5)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Ojos.
    final Paint facePaint = Paint()
      ..color = const Color(0xFF7A5B00)
      ..strokeWidth = radius * 0.10
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    final Offset leftEye = Offset(
      center.dx - radius * 0.28,
      center.dy - radius * 0.08,
    );

    final Offset rightEye = Offset(
      center.dx + radius * 0.28,
      center.dy - radius * 0.08,
    );

    canvas.drawCircle(leftEye, radius * 0.06, Paint()..color = const Color(0xFF7A5B00));
    canvas.drawCircle(rightEye, radius * 0.06, Paint()..color = const Color(0xFF7A5B00));

    // Mejillas.
    canvas.drawCircle(
      Offset(center.dx - radius * 0.40, center.dy + radius * 0.18),
      radius * 0.11,
      blushPaint,
    );

    canvas.drawCircle(
      Offset(center.dx + radius * 0.40, center.dy + radius * 0.18),
      radius * 0.11,
      blushPaint,
    );

    // Sonrisa.
    final Path smile = Path()
      ..moveTo(center.dx - radius * 0.28, center.dy + radius * 0.10)
      ..quadraticBezierTo(
        center.dx,
        center.dy + radius * 0.42,
        center.dx + radius * 0.28,
        center.dy + radius * 0.10,
      );

    canvas.drawPath(smile, facePaint);
  }

  // ==========================================================
  // NUBES
  // ==========================================================

  void _drawCloud(
    Canvas canvas,
    Offset center,
    double cloudWidth,
    double opacity,
  ) {
    final Paint paint = Paint()
      ..color = Colors.white.withAlpha((opacity * 255).round())
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final double x = center.dx;
    final double y = center.dy;

    Path cloud = Path()
      ..addOval(
        Rect.fromCenter(
          center: center,
          width: cloudWidth,
          height: cloudWidth * 0.34,
        ),
      );

    final Path leftCircle = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(
            x - cloudWidth * 0.23,
            y - cloudWidth * 0.09,
          ),
          radius: cloudWidth * 0.19,
        ),
      );

    final Path middleCircle = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(
            x,
            y - cloudWidth * 0.16,
          ),
          radius: cloudWidth * 0.23,
        ),
      );

    final Path rightCircle = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(
            x + cloudWidth * 0.24,
            y - cloudWidth * 0.06,
          ),
          radius: cloudWidth * 0.16,
        ),
      );

    cloud = Path.combine(PathOperation.union, cloud, leftCircle);
    cloud = Path.combine(PathOperation.union, cloud, middleCircle);
    cloud = Path.combine(PathOperation.union, cloud, rightCircle);

    // Sombra suave debajo de la nube.
    final Paint shadowPaint = Paint()
      ..color = const Color(0x11000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    canvas.save();
    canvas.translate(0, 4);
    canvas.drawPath(cloud, shadowPaint);
    canvas.restore();

    canvas.drawPath(cloud, paint);
  }

  // ==========================================================
  // ESTRELLAS
  // ==========================================================

  void _drawStar(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    double opacity,
  ) {
    final Paint paint = Paint()
      ..color = color.withAlpha((opacity * 255).round())
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final Path path = Path();
    const int points = 5;

    for (int i = 0; i < points * 2; i++) {
      final bool isOuter = i.isEven;
      final double r = isOuter ? radius : radius * 0.45;
      final double angle =
          (-90 + i * 180 / points) * 3.1415926535 / 180.0;

      final double x = center.dx + r * _cos(angle);
      final double y = center.dy + r * _sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    path.close();

    final Paint glowPaint = Paint()
      ..color = color.withAlpha((opacity * 90).round())
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);
  }

  // ==========================================================
  // BURBUJAS
  // ==========================================================

  void _drawBubble(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
  ) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final Paint highlightPaint = Paint()
      ..color = const Color(0xAAFFFFFF)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(center, radius, paint);

    canvas.drawCircle(
      Offset(center.dx - radius * 0.30, center.dy - radius * 0.30),
      radius * 0.28,
      highlightPaint,
    );
  }

  void _drawConfettiDot(
    Canvas canvas,
    Offset center,
    Color color,
    double radius,
  ) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(center, radius, paint);
  }

  // ==========================================================
  // COLINAS
  // ==========================================================

  void _drawHill(
    Canvas canvas,
    Size size, {
    required double baseYFactor,
    required double heightFactor,
    required Color color,
  }) {
    final double width = size.width;
    final double baseY = size.height * baseYFactor;
    final double hillHeight = size.height * heightFactor;

    final Path path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, baseY)
      ..quadraticBezierTo(
        width * 0.15,
        baseY - hillHeight,
        width * 0.35,
        baseY - hillHeight * 0.30,
      )
      ..quadraticBezierTo(
        width * 0.55,
        baseY + hillHeight * 0.20,
        width * 0.75,
        baseY - hillHeight * 0.55,
      )
      ..quadraticBezierTo(
        width * 0.90,
        baseY - hillHeight,
        width,
        baseY - hillHeight * 0.15,
      )
      ..lineTo(width, size.height)
      ..close();

    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawPath(path, paint);
  }

  // ==========================================================
  // PEQUEÑAS AYUDAS MATEMÁTICAS
  // ==========================================================

  double _sin(double value) {
    return mathSin(value);
  }

  double _cos(double value) {
    return mathCos(value);
  }

  @override
  bool shouldRepaint(covariant _ToddlerBackgroundPainter oldDelegate) {
    return false;
  }
}

/// Funciones matemáticas simples.
///
/// Las separamos para mantener el código claro.
/// No usamos dart:math completo porque aquí solo
/// necesitamos seno y coseno.
double mathSin(double value) {
  return _MathProxy.sin(value);
}

double mathCos(double value) {
  return _MathProxy.cos(value);
}

class _MathProxy {
  const _MathProxy._();

  static double sin(double value) {
    return _trig(value, true);
  }

  static double cos(double value) {
    return _trig(value, false);
  }

  static double _trig(double value, bool useSin) {
    // Implementación sencilla reutilizando
    // la librería estándar de Flutter.
    //
    // ignore: avoid_redundant_argument_values
    final double normalized = value;
    return useSin
        ? _NativeTrig.sin(normalized)
        : _NativeTrig.cos(normalized);
  }
}

class _NativeTrig {
  const _NativeTrig._();

  static double sin(double value) {
    return _sinInternal(value);
  }

  static double cos(double value) {
    return _cosInternal(value);
  }
}

// Estas funciones permiten usar las trigonométricas
// sin exponer directamente código innecesario en el pintor.
double _sinInternal(double value) {
  return _Trigonometry.sin(value);
}

double _cosInternal(double value) {
  return _Trigonometry.cos(value);
}

class _Trigonometry {
  const _Trigonometry._();

  static double sin(double value) {
    return _Math.sin(value);
  }

  static double cos(double value) {
    return _Math.cos(value);
  }
}

class _Math {
  const _Math._();

  static double sin(double value) {
    return _dartMathSin(value);
  }

  static double cos(double value) {
    return _dartMathCos(value);
  }
}

// En Flutter/Dart real, estas funciones quedan resueltas
// por la importación del SDK.
double _dartMathSin(double value) => _DartMathHolder.sin(value);
double _dartMathCos(double value) => _DartMathHolder.cos(value);

class _DartMathHolder {
  const _DartMathHolder._();

  static double sin(double value) {
    return _sin(value);
  }

  static double cos(double value) {
    return _cos(value);
  }
}
