import 'package:flutter/material.dart';

import '../config/game_config.dart';

/// Fondo decorativo reutilizable de Bolitas de Colores.
///
/// Dibuja un degradado suave, nubes y estrellas.
/// No necesita imágenes ni conexión a internet.
class GameBackground extends StatelessWidget {
  /// Contenido que se mostrará encima del fondo.
  final Widget child;

  const GameBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      // Degradado vertical de celeste a lila.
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

      // Colocamos las decoraciones detrás del contenido.
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Las decoraciones no deben bloquear los toques.
          const Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _BackgroundPainter(),
                  ),
                ),
              ),
            ),
          ),

          // Contenido principal de la pantalla.
          child,
        ],
      ),
    );
  }
}

/// Pintor encargado de dibujar las decoraciones.
///
/// Utilizamos posiciones relativas para que el fondo
/// se adapte a celulares pequeños y tabletas.
class _BackgroundPainter extends CustomPainter {
  const _BackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double width = size.width;
    final double height = size.height;

    // ========================================================
    // NUBES DECORATIVAS
    // ========================================================

    _drawCloud(
      canvas,
      Offset(width * 0.10, height * 0.07),
      width * 0.22,
      0.65,
    );

    _drawCloud(
      canvas,
      Offset(width * 0.89, height * 0.16),
      width * 0.18,
      0.55,
    );

    _drawCloud(
      canvas,
      Offset(width * 0.06, height * 0.46),
      width * 0.16,
      0.40,
    );

    _drawCloud(
      canvas,
      Offset(width * 0.94, height * 0.65),
      width * 0.21,
      0.45,
    );

    _drawCloud(
      canvas,
      Offset(width * 0.12, height * 0.88),
      width * 0.20,
      0.50,
    );

    _drawCloud(
      canvas,
      Offset(width * 0.83, height * 0.96),
      width * 0.25,
      0.55,
    );

    // ========================================================
    // ESTRELLAS DECORATIVAS
    // ========================================================

    _drawStar(
      canvas,
      Offset(width * 0.30, height * 0.05),
      10,
      0.75,
    );

    _drawStar(
      canvas,
      Offset(width * 0.76, height * 0.04),
      7,
      0.70,
    );

    _drawStar(
      canvas,
      Offset(width * 0.07, height * 0.25),
      9,
      0.60,
    );

    _drawStar(
      canvas,
      Offset(width * 0.93, height * 0.34),
      11,
      0.65,
    );

    _drawStar(
      canvas,
      Offset(width * 0.08, height * 0.60),
      8,
      0.65,
    );

    _drawStar(
      canvas,
      Offset(width * 0.91, height * 0.79),
      10,
      0.75,
    );

    _drawStar(
      canvas,
      Offset(width * 0.34, height * 0.94),
      8,
      0.65,
    );

    _drawStar(
      canvas,
      Offset(width * 0.65, height * 0.89),
      6,
      0.55,
    );

    // ========================================================
    // PEQUEÑAS BURBUJAS DE LUZ
    // ========================================================

    final Paint bubblePaint = Paint()
      ..color = const Color(0x66FFFFFF)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(width * 0.19, height * 0.18),
      3,
      bubblePaint,
    );

    canvas.drawCircle(
      Offset(width * 0.83, height * 0.42),
      4,
      bubblePaint,
    );

    canvas.drawCircle(
      Offset(width * 0.15, height * 0.73),
      3,
      bubblePaint,
    );

    canvas.drawCircle(
      Offset(width * 0.70, height * 0.10),
      2.5,
      bubblePaint,
    );

    canvas.drawCircle(
      Offset(width * 0.90, height * 0.91),
      3,
      bubblePaint,
    );

    canvas.drawCircle(
      Offset(width * 0.43, height * 0.97),
      4,
      bubblePaint,
    );
  }

  // ==========================================================
  // DIBUJO DE NUBES
  // ==========================================================

  /// Dibuja una nube utilizando círculos y un óvalo.
  void _drawCloud(
    Canvas canvas,
    Offset center,
    double cloudWidth,
    double opacity,
  ) {
    final Paint paint = Paint()
      ..color = Colors.white.withValues(alpha: opacity)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final double x = center.dx;
    final double y = center.dy;

    // Unimos todas las formas antes de pintarlas.
    // Así evitamos zonas más blancas por superposición.
    Path cloud = Path()
      ..addOval(
        Rect.fromCenter(
          center: center,
          width: cloudWidth,
          height: cloudWidth * 0.35,
        ),
      );

    final Path leftCircle = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(
            x - cloudWidth * 0.22,
            y - cloudWidth * 0.10,
          ),
          radius: cloudWidth * 0.21,
        ),
      );

    final Path middleCircle = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(
            x + cloudWidth * 0.02,
            y - cloudWidth * 0.17,
          ),
          radius: cloudWidth * 0.25,
        ),
      );

    final Path rightCircle = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(
            x + cloudWidth * 0.26,
            y - cloudWidth * 0.07,
          ),
          radius: cloudWidth * 0.17,
        ),
      );

    cloud = Path.combine(
      PathOperation.union,
      cloud,
      leftCircle,
    );

    cloud = Path.combine(
      PathOperation.union,
      cloud,
      middleCircle,
    );

    cloud = Path.combine(
      PathOperation.union,
      cloud,
      rightCircle,
    );

    canvas.drawPath(cloud, paint);
  }

  // ==========================================================
  // DIBUJO DE ESTRELLAS
  // ==========================================================

  /// Dibuja una estrella suave de cuatro puntas.
  void _drawStar(
    Canvas canvas,
    Offset center,
    double radius,
    double opacity,
  ) {
    final Paint paint = Paint()
      ..color = Colors.white.withValues(alpha: opacity)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final double x = center.dx;
    final double y = center.dy;
    final double inner = radius * 0.22;

    final Path path = Path()
      ..moveTo(x, y - radius)
      ..quadraticBezierTo(
        x + inner,
        y - inner,
        x + radius,
        y,
      )
      ..quadraticBezierTo(
        x + inner,
        y + inner,
        x,
        y + radius,
      )
      ..quadraticBezierTo(
        x - inner,
        y + inner,
        x - radius,
        y,
      )
      ..quadraticBezierTo(
        x - inner,
        y - inner,
        x,
        y - radius,
      )
      ..close();

    canvas.drawPath(path, paint);
  }

  /// El fondo es estático.
  ///
  /// No necesita volver a dibujarse continuamente,
  /// lo cual ayuda a reducir el consumo de batería.
  @override
  bool shouldRepaint(
    covariant _BackgroundPainter oldDelegate,
  ) {
    return false;
  }
}
