import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../config/game_config.dart';

/// Fondo infantil de Bolitas de Colores.
///
/// Todos los dibujos se generan mediante código.
/// No utiliza imágenes externas ni necesita internet.
class GameBackground extends StatelessWidget {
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
          // Las decoraciones no bloquean los controles.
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

          // Contenido principal del juego.
          child,
        ],
      ),
    );
  }
}

/// Dibuja un pequeño mundo de fantasía para niños.
class _ToddlerBackgroundPainter extends CustomPainter {
  const _ToddlerBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Tamaño adaptable para celulares y tabletas.
    final double unit = math.min(w, h) / 360;

    // ========================================================
    // ARCOÍRIS Y SOL
    // ========================================================

    _drawRainbow(
      canvas,
      Offset(w * 0.23, h * 0.24),
      105 * unit,
    );

    _drawSun(
      canvas,
      Offset(w * 0.83, h * 0.11),
      33 * unit,
    );

    // ========================================================
    // NUBES ESPONJOSAS
    // ========================================================

    _drawCloud(
      canvas,
      Offset(w * 0.11, h * 0.08),
      90 * unit,
    );

    _drawCloud(
      canvas,
      Offset(w * 0.42, h * 0.24),
      80 * unit,
    );

    _drawCloud(
      canvas,
      Offset(w * 0.94, h * 0.32),
      90 * unit,
    );

    _drawCloud(
      canvas,
      Offset(w * 0.05, h * 0.53),
      65 * unit,
    );

    _drawCloud(
      canvas,
      Offset(w * 0.95, h * 0.65),
      75 * unit,
    );

    // ========================================================
    // ESTRELLITAS
    // ========================================================

    const Color starColor = Color(0xFFFFF0A0);

    _drawStar(
      canvas,
      Offset(w * 0.42, h * 0.06),
      10 * unit,
      starColor,
    );

    _drawStar(
      canvas,
      Offset(w * 0.61, h * 0.13),
      8 * unit,
      Colors.white,
    );

    _drawStar(
      canvas,
      Offset(w * 0.07, h * 0.34),
      9 * unit,
      starColor,
    );

    _drawStar(
      canvas,
      Offset(w * 0.93, h * 0.45),
      10 * unit,
      starColor,
    );

    _drawStar(
      canvas,
      Offset(w * 0.10, h * 0.71),
      8 * unit,
      Colors.white,
    );

    _drawStar(
      canvas,
      Offset(w * 0.86, h * 0.76),
      9 * unit,
      starColor,
    );

    // ========================================================
    // BURBUJAS BRILLANTES
    // ========================================================

    _drawBubble(
      canvas,
      Offset(w * 0.30, h * 0.10),
      7 * unit,
    );

    _drawBubble(
      canvas,
      Offset(w * 0.69, h * 0.29),
      6 * unit,
    );

    _drawBubble(
      canvas,
      Offset(w * 0.08, h * 0.43),
      8 * unit,
    );

    _drawBubble(
      canvas,
      Offset(w * 0.90, h * 0.55),
      7 * unit,
    );

    // ========================================================
    // COLINAS DE COLORES
    // ========================================================

    _drawHill(
      canvas,
      size,
      0.87,
      const Color(0xFFB8EBBC),
    );

    _drawHill(
      canvas,
      size,
      0.92,
      const Color(0xFF91DDB6),
    );

    _drawHill(
      canvas,
      size,
      0.97,
      const Color(0xFFAFE6AB),
    );

    // ========================================================
    // MARIPOSAS
    // ========================================================

    _drawButterfly(
      canvas,
      Offset(w * 0.12, h * 0.80),
      0.9 * unit,
      const Color(0xFFFF91B9),
      -0.3,
    );

    _drawButterfly(
      canvas,
      Offset(w * 0.87, h * 0.83),
      1.1 * unit,
      const Color(0xFFB69AFB),
      0.3,
    );

    // ========================================================
    // FLORES
    // ========================================================

    _drawFlower(
      canvas,
      Offset(w * 0.08, h * 0.91),
      12 * unit,
      const Color(0xFFFF8DB5),
    );

    _drawFlower(
      canvas,
      Offset(w * 0.24, h * 0.95),
      10 * unit,
      const Color(0xFFFFCE55),
    );

    _drawFlower(
      canvas,
      Offset(w * 0.76, h * 0.91),
      11 * unit,
      const Color(0xFFBA93EF),
    );

    _drawFlower(
      canvas,
      Offset(w * 0.92, h * 0.95),
      13 * unit,
      const Color(0xFFFF8F9E),
    );
  }

  // ==========================================================
  // ARCOÍRIS
  // ==========================================================

  void _drawRainbow(
    Canvas canvas,
    Offset center,
    double radius,
  ) {
    const List<Color> colors = <Color>[
      Color(0xFFFF7993),
      Color(0xFFFFB65C),
      Color(0xFFFFE67A),
      Color(0xFF80DDA2),
      Color(0xFF77BCFF),
      Color(0xFFB69AFB),
    ];

    final double strokeWidth = radius * 0.095;

    for (int i = 0; i < colors.length; i++) {
      final double currentRadius =
          radius - i * strokeWidth;

      final Paint paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 0.5
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true;

      canvas.drawArc(
        Rect.fromCircle(
          center: center,
          radius: currentRadius,
        ),
        math.pi,
        math.pi,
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
    // Rayos redondeados del sol.
    final Paint rayPaint = Paint()
      ..color = const Color(0xFFFFD75D)
      ..strokeWidth = radius * 0.17
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    for (int i = 0; i < 12; i++) {
      final double angle = i * math.pi / 6;

      final Offset start = Offset(
        center.dx + radius * 1.19 * math.cos(angle),
        center.dy + radius * 1.19 * math.sin(angle),
      );

      final Offset end = Offset(
        center.dx + radius * 1.49 * math.cos(angle),
        center.dy + radius * 1.49 * math.sin(angle),
      );

      canvas.drawLine(start, end, rayPaint);
    }

    // Cuerpo del sol con degradado.
    final Paint sunPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.4, -0.5),
        colors: <Color>[
          Color(0xFFFFF5BC),
          Color(0xFFFFD13D),
        ],
      ).createShader(
        Rect.fromCircle(
          center: center,
          radius: radius,
        ),
      );

    canvas.drawCircle(center, radius, sunPaint);

    // Ojos.
    final Paint eyePaint = Paint()
      ..color = const Color(0xFF845932);

    for (final int side in <int>[-1, 1]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            center.dx + side * radius * 0.32,
            center.dy - radius * 0.15,
          ),
          width: radius * 0.17,
          height: radius * 0.26,
        ),
        eyePaint,
      );
    }

    // Mejillas rosadas.
    final Paint blushPaint = Paint()
      ..color = const Color(0x99FF9D9D);

    for (final int side in <int>[-1, 1]) {
      canvas.drawCircle(
        Offset(
          center.dx + side * radius * 0.48,
          center.dy + radius * 0.19,
        ),
        radius * 0.15,
        blushPaint,
      );
    }

    // Sonrisa.
    final Paint smilePaint = Paint()
      ..color = const Color(0xFF845932)
      ..strokeWidth = radius * 0.08
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final Path smile = Path()
      ..moveTo(
        center.dx - radius * 0.28,
        center.dy + radius * 0.16,
      )
      ..quadraticBezierTo(
        center.dx,
        center.dy + radius * 0.55,
        center.dx + radius * 0.28,
        center.dy + radius * 0.16,
      );

    canvas.drawPath(smile, smilePaint);
  }

  // ==========================================================
  // NUBES ESPONJOSAS
  // ==========================================================

  void _drawCloud(
    Canvas canvas,
    Offset center,
    double width,
  ) {
    final Paint paint = Paint()
      ..color = const Color(0xEEFFFFFF)
      ..isAntiAlias = true;

    Path cloud = Path()
      ..addOval(
        Rect.fromCenter(
          center: center,
          width: width,
          height: width * 0.36,
        ),
      );

    final List<Offset> offsets = <Offset>[
      Offset(-width * 0.23, -width * 0.12),
      Offset(width * 0.02, -width * 0.18),
      Offset(width * 0.26, -width * 0.08),
    ];

    final List<double> radii = <double>[
      width * 0.20,
      width * 0.25,
      width * 0.17,
    ];

    for (int i = 0; i < offsets.length; i++) {
      final Path circle = Path()
        ..addOval(
          Rect.fromCircle(
            center: center + offsets[i],
            radius: radii[i],
          ),
        );

      cloud = Path.combine(
        PathOperation.union,
        cloud,
        circle,
      );
    }

    // Sombra delicada bajo la nube.
    final Paint shadowPaint = Paint()
      ..color = const Color(0x167654A5)
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        5,
      );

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
  ) {
    final Path star = Path();

    for (int i = 0; i < 10; i++) {
      final double angle =
          -math.pi / 2 + i * math.pi / 5;

      final double distance =
          i.isEven ? radius : radius * 0.45;

      final double x =
          center.dx + distance * math.cos(angle);

      final double y =
          center.dy + distance * math.sin(angle);

      if (i == 0) {
        star.moveTo(x, y);
      } else {
        star.lineTo(x, y);
      }
    }

    star.close();

    final Paint fillPaint = Paint()
      ..color = color
      ..isAntiAlias = true;

    final Paint borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    canvas.drawPath(star, fillPaint);
    canvas.drawPath(star, borderPaint);
  }

  // ==========================================================
  // BURBUJAS
  // ==========================================================

  void _drawBubble(
    Canvas canvas,
    Offset center,
    double radius,
  ) {
    final Paint fillPaint = Paint()
      ..color = const Color(0x44FFFFFF);

    final Paint borderPaint = Paint()
      ..color = const Color(0xAAFFFFFF)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final Paint shinePaint = Paint()
      ..color = const Color(0xCCFFFFFF);

    canvas.drawCircle(center, radius, fillPaint);
    canvas.drawCircle(center, radius, borderPaint);

    canvas.drawCircle(
      center + Offset(-radius * 0.3, -radius * 0.3),
      radius * 0.25,
      shinePaint,
    );
  }

  // ==========================================================
  // COLINAS
  // ==========================================================

  void _drawHill(
    Canvas canvas,
    Size size,
    double heightFactor,
    Color color,
  ) {
    final double w = size.width;
    final double h = size.height;
    final double y = h * heightFactor;

    final Path hill = Path()
      ..moveTo(0, h)
      ..lineTo(0, y)
      ..quadraticBezierTo(
        w * 0.24,
        y - h * 0.11,
        w * 0.50,
        y,
      )
      ..quadraticBezierTo(
        w * 0.77,
        y + h * 0.07,
        w,
        y - h * 0.04,
      )
      ..lineTo(w, h)
      ..close();

    final Paint paint = Paint()..color = color;

    canvas.drawPath(hill, paint);
  }

  // ==========================================================
  // FLORES
  // ==========================================================

  void _drawFlower(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
  ) {
    final Paint stemPaint = Paint()
      ..color = const Color(0xFF4AA66A)
      ..strokeWidth = radius * 0.26
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      center,
      center + Offset(0, radius * 2.1),
      stemPaint,
    );

    final Paint leafPaint = Paint()
      ..color = const Color(0xFF68C984);

    canvas.drawOval(
      Rect.fromCenter(
        center: center + Offset(
          radius * 0.5,
          radius * 1.5,
        ),
        width: radius,
        height: radius * 0.5,
      ),
      leafPaint,
    );

    final Paint petalPaint = Paint()
      ..color = color;

    // Cinco pétalos alrededor del centro.
    for (int i = 0; i < 5; i++) {
      final double angle =
          i * 2 * math.pi / 5 - math.pi / 2;

      final Offset petalCenter = center + Offset(
        radius * 0.72 * math.cos(angle),
        radius * 0.72 * math.sin(angle),
      );

      canvas.drawCircle(
        petalCenter,
        radius * 0.53,
        petalPaint,
      );
    }

    final Paint flowerCenter = Paint()
      ..color = const Color(0xFFFFF19A);

    canvas.drawCircle(
      center,
      radius * 0.43,
      flowerCenter,
    );
  }

  // ==========================================================
  // MARIPOSAS
  // ==========================================================

  void _drawButterfly(
    Canvas canvas,
    Offset center,
    double scale,
    Color color,
    double rotation,
  ) {
    canvas.save();

    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    canvas.scale(scale);

    final Paint upperWing = Paint()
      ..color = color;

    final Paint lowerWing = Paint()
      ..color = const Color(0xFFFFD8A0);

    final Paint bodyPaint = Paint()
      ..color = const Color(0xFF655079);

    final Paint decorationPaint = Paint()
      ..color = const Color(0xAAFFFFFF);

    for (final int side in <int>[-1, 1]) {
      // Alas superiores.
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(side * 10.0, -7),
          width: 20,
          height: 29,
        ),
        upperWing,
      );

      // Alas inferiores.
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(side * 8.0, 9),
          width: 16,
          height: 19,
        ),
        lowerWing,
      );

      // Pequeños reflejos de las alas.
      canvas.drawCircle(
        Offset(side * 12.0, -9),
        3,
        decorationPaint,
      );
    }

    // Cuerpo de la mariposa.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: 6,
        height: 24,
      ),
      bodyPaint,
    );

    // Antenas.
    final Paint antennaPaint = Paint()
      ..color = const Color(0xFF655079)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      const Offset(-1, -10),
      const Offset(-6, -17),
      antennaPaint,
    );

    canvas.drawLine(
      const Offset(1, -10),
      const Offset(6, -17),
      antennaPaint,
    );

    canvas.restore();
  }

  // El fondo es estático para ahorrar batería.
  @override
  bool shouldRepaint(
    covariant _ToddlerBackgroundPainter oldDelegate,
  ) {
    return false;
  }
}
