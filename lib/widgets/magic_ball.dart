import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/board_cell.dart';

// ============================================================
// BOLITA MAGICA ANIMADA
// ============================================================

/// Bolita infantil con personalidad propia.
///
/// Incluye:
/// - Apariencia tridimensional.
/// - Ojos expresivos.
/// - Parpadeo automatico.
/// - Mejillas sonrojadas.
/// - Sonrisa.
/// - Rebotes suaves.
/// - Simbolo de accesibilidad.
/// - Resplandor para poderes especiales.
/// - Animacion de seleccion.
/// - Animacion de explosion.
///
/// No necesita imagenes, fuentes ni archivos externos.
class MagicBall extends StatefulWidget {
  /// Informacion de la bolita proporcionada por el motor.
  final BoardCell ball;

  /// Tamano disponible para dibujar la bolita.
  final double size;

  /// Indica si el jugador selecciono esta bolita.
  final bool selected;

  /// Indica si forma parte de una pista.
  final bool hinted;

  /// Indica si debe reproducir una explosion.
  final bool exploding;

  /// Permite desactivar las animaciones decorativas.
  final bool animationsEnabled;

  /// Permite detener temporalmente los rebotes.
  final bool paused;

  const MagicBall({
    super.key,
    required this.ball,
    required this.size,
    this.selected = false,
    this.hinted = false,
    this.exploding = false,
    this.animationsEnabled = true,
    this.paused = false,
  });

  @override
  State<MagicBall> createState() => _MagicBallState();
}

class _MagicBallState extends State<MagicBall>
    with SingleTickerProviderStateMixin {
  // ==========================================================
  // CONTROL DE ANIMACIONES
  // ==========================================================

  late final AnimationController _controller;

  bool _reduceMotion = false;

  bool get _canAnimate {
    return widget.animationsEnabled &&
        !widget.paused &&
        !_reduceMotion;
  }

  @override
  void initState() {
    super.initState();

    // Cada bolita utiliza una fase diferente.
    // Asi no rebotan todas exactamente al mismo tiempo.
    final double initialPhase =
        (widget.ball.id % 23) / 23.0;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4800),
      value: initialPhase,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Respetamos la configuracion de accesibilidad
    // del dispositivo.
    _reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ??
            false;

    _updateAnimation();
  }

  @override
  void didUpdateWidget(covariant MagicBall oldWidget) {
    super.didUpdateWidget(oldWidget);

    _updateAnimation();
  }

  /// Inicia o detiene las animaciones decorativas.
  void _updateAnimation() {
    if (_canAnimate) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      _controller.stop();
    }
  }

  // ==========================================================
  // INTERFAZ DE LA BOLITA
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final Duration transitionDuration = _canAnimate
        ? const Duration(milliseconds: 220)
        : Duration.zero;

    return Semantics(
      label: widget.ball.label,
      selected: widget.selected,
      child: ExcludeSemantics(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedScale(
            scale: widget.exploding
                ? 0.0
                : widget.selected
                    ? 1.08
                    : 1.0,
            duration: transitionDuration,
            curve: Curves.easeInOut,
            child: AnimatedOpacity(
              opacity: widget.exploding ? 0.0 : 1.0,
              duration: transitionDuration,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (
                  BuildContext context,
                  Widget? child,
                ) {
                  final double phase = _canAnimate
                      ? _controller.value
                      : 0.0;

                  // Rebote vertical suave y continuo.
                  final double bounce = _canAnimate
                      ? math.sin(
                            phase * math.pi * 6,
                          ) *
                          widget.size *
                          0.035
                      : 0.0;

                  // Deformacion ligera para simular
                  // una bolita blandita y elastica.
                  final double squash = _canAnimate
                      ? math.cos(
                            phase * math.pi * 6,
                          ) *
                          0.018
                      : 0.0;

                  // Parpadeo breve cada ciclo.
                  double eyeOpening = 1.0;

                  if (phase > 0.46 && phase < 0.51) {
                    final double blinkProgress =
                        (phase - 0.46) / 0.05;

                    eyeOpening = (
                      1 -
                      math.sin(
                        blinkProgress * math.pi,
                      ) *
                          0.92
                    ).clamp(0.08, 1.0).toDouble();
                  }

                  return Transform.translate(
                    offset: Offset(0, bounce),
                    child: Transform.scale(
                      scaleX: 1 + squash,
                      scaleY: 1 - squash,
                      child: CustomPaint(
                        painter: _MagicBallPainter(
                          ball: widget.ball,
                          selected: widget.selected,
                          hinted: widget.hinted,
                          phase: phase,
                          eyeOpening: eyeOpening,
                        ),
                        size: Size.square(widget.size),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // LIBERACION DE RECURSOS
  // ==========================================================

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }
}

// ============================================================
// DIBUJO DE LA BOLITA
// ============================================================

/// Dibuja todos los elementos utilizando Canvas.
///
/// Esto permite crear personajes originales
/// sin descargar imagenes desde internet.
class _MagicBallPainter extends CustomPainter {
  final BoardCell ball;
  final bool selected;
  final bool hinted;
  final double phase;
  final double eyeOpening;

  const _MagicBallPainter({
    required this.ball,
    required this.selected,
    required this.hinted,
    required this.phase,
    required this.eyeOpening,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Utilizamos coordenadas de 100 por 100.
    // Flutter adapta el dibujo al tamano real.
    canvas.save();

    canvas.scale(
      size.width / 100,
      size.height / 100,
    );

    final Color mainColor = Color(ball.mainColor);

    final Color darkColor = Color.lerp(
      mainColor,
      Colors.black,
      0.28,
    )!;

    final Color lightColor = Color.lerp(
      mainColor,
      Colors.white,
      0.65,
    )!;

    // Dibujamos todos los elementos en orden.
    _drawShadow(canvas);

    if (selected || hinted || ball.isSpecial) {
      _drawGlow(canvas, mainColor);
    }

    _drawBody(
      canvas,
      mainColor,
      lightColor,
      darkColor,
    );

    _drawReflection(canvas);

    _drawCheeks(canvas);

    _drawEyes(canvas);

    _drawMouth(canvas);

    _drawSymbol(canvas);

    if (ball.isSpecial) {
      _drawMagicSparkles(canvas);
    }

    canvas.restore();
  }

  // ==========================================================
  // SOMBRA SUAVE
  // ==========================================================

  void _drawShadow(Canvas canvas) {
    final Paint shadow = Paint()
      ..color = const Color(0x30504770)
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        3,
      );

    canvas.drawOval(
      const Rect.fromLTWH(14, 85, 72, 10),
      shadow,
    );
  }

  // ==========================================================
  // RESPLANDOR MAGICO
  // ==========================================================

  void _drawGlow(
    Canvas canvas,
    Color mainColor,
  ) {
    final double pulse =
        (math.sin(phase * math.pi * 8) + 1) / 2;

    final Color glowColor = selected || hinted
        ? const Color(0xFFFFD740)
        : Color(ball.accentColor);

    final Paint outerGlow = Paint()
      ..color = glowColor.withValues(
        alpha: 0.20 + pulse * 0.18,
      )
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        5,
      );

    canvas.drawCircle(
      const Offset(50, 48),
      45,
      outerGlow,
    );

    final Paint border = Paint()
      ..color = glowColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = selected ? 3.5 : 2.5;

    canvas.drawCircle(
      const Offset(50, 48),
      44,
      border,
    );

    if (hinted) {
      final Paint hintBorder = Paint()
        ..color = mainColor.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;

      canvas.drawCircle(
        const Offset(50, 48),
        47,
        hintBorder,
      );
    }
  }

  // ==========================================================
  // CUERPO TRIDIMENSIONAL
  // ==========================================================

  void _drawBody(
    Canvas canvas,
    Color mainColor,
    Color lightColor,
    Color darkColor,
  ) {
    const Rect bodyRect = Rect.fromLTWH(
      8,
      6,
      84,
      84,
    );

    final Gradient gradient;

    if (ball.isRainbow) {
      gradient = const SweepGradient(
        colors: <Color>[
          Color(0xFFFF5252),
          Color(0xFFFFD93D),
          Color(0xFF2ECC71),
          Color(0xFF3D8BFF),
          Color(0xFFA55EEA),
          Color(0xFFFF80AB),
          Color(0xFFFF5252),
        ],
      );
    } else {
      gradient = RadialGradient(
        center: const Alignment(-0.45, -0.6),
        radius: 1.05,
        colors: <Color>[
          lightColor,
          mainColor,
          mainColor,
          darkColor,
        ],
        stops: const <double>[
          0.0,
          0.35,
          0.72,
          1.0,
        ],
      );
    }

    final Paint bodyPaint = Paint()
      ..shader = gradient.createShader(bodyRect);

    canvas.drawCircle(
      const Offset(50, 48),
      42,
      bodyPaint,
    );

    // Borde inferior que aumenta la sensacion 3D.
    final Paint outline = Paint()
      ..color = darkColor.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    canvas.drawCircle(
      const Offset(50, 48),
      41.4,
      outline,
    );

    // Iluminacion interior en la parte inferior.
    final Paint bottomLight = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      const Rect.fromLTWH(16, 14, 68, 68),
      0.25 * math.pi,
      0.48 * math.pi,
      false,
      bottomLight,
    );
  }

  // ==========================================================
  // REFLEJOS BRILLANTES
  // ==========================================================

  void _drawReflection(Canvas canvas) {
    canvas.save();

    canvas.translate(28, 22);

    canvas.rotate(-0.5);

    final Paint reflection = Paint()
      ..color = const Color(0xDFFFFFFF);

    canvas.drawOval(
      const Rect.fromLTWH(-12, -5, 24, 10),
      reflection,
    );

    canvas.restore();

    final Paint littleReflection = Paint()
      ..color = const Color(0xAFFFFFFF);

    canvas.drawCircle(
      const Offset(16, 34),
      3.3,
      littleReflection,
    );
  }

  // ==========================================================
  // MEJILLAS SONROJADAS
  // ==========================================================

  void _drawCheeks(Canvas canvas) {
    final Paint cheeks = Paint()
      ..color = const Color(0xC8FFB0C3);

    canvas.drawOval(
      const Rect.fromLTWH(16, 54, 17, 10),
      cheeks,
    );

    canvas.drawOval(
      const Rect.fromLTWH(67, 54, 17, 10),
      cheeks,
    );

    final Paint cheekLight = Paint()
      ..color = const Color(0x70FFFFFF);

    canvas.drawOval(
      const Rect.fromLTWH(19, 55, 6, 2.5),
      cheekLight,
    );

    canvas.drawOval(
      const Rect.fromLTWH(70, 55, 6, 2.5),
      cheekLight,
    );
  }

  // ==========================================================
  // OJOS EXPRESIVOS
  // ==========================================================

  void _drawEyes(Canvas canvas) {
    _drawSingleEye(
      canvas,
      const Offset(35, 43),
    );

    _drawSingleEye(
      canvas,
      const Offset(65, 43),
    );
  }

  void _drawSingleEye(
    Canvas canvas,
    Offset center,
  ) {
    canvas.save();

    canvas.translate(center.dx, center.dy);

    // El ojo se comprime verticalmente al parpadear.
    canvas.scale(1, eyeOpening);

    final Paint eyeOutline = Paint()
      ..color = const Color(0x70442D50);

    canvas.drawOval(
      const Rect.fromLTWH(-10, -13, 20, 26),
      eyeOutline,
    );

    final Paint white = Paint()
      ..color = Colors.white;

    canvas.drawOval(
      const Rect.fromLTWH(-9, -12, 18, 24),
      white,
    );

    // Los ojos se desplazan muy ligeramente
    // para dar sensacion de vida.
    final double look =
        math.sin(phase * math.pi * 2) * 1.3;

    final Paint pupil = Paint()
      ..color = const Color(0xFF35243F);

    canvas.drawOval(
      Rect.fromLTWH(
        -4 + look,
        -7,
        10,
        16,
      ),
      pupil,
    );

    // Brillo grande de la pupila.
    canvas.drawCircle(
      Offset(-1 + look, -4),
      2.8,
      white,
    );

    // Segundo brillo mas pequeno.
    canvas.drawCircle(
      Offset(3 + look, 4),
      1.3,
      white,
    );

    canvas.restore();
  }

  // ==========================================================
  // SONRISA FELIZ
  // ==========================================================

  void _drawMouth(Canvas canvas) {
    final Path mouth = Path()
      ..moveTo(37, 59)
      ..quadraticBezierTo(50, 65, 63, 59)
      ..quadraticBezierTo(62, 78, 50, 78)
      ..quadraticBezierTo(38, 78, 37, 59)
      ..close();

    final Paint mouthPaint = Paint()
      ..color = const Color(0xFF63344F);

    canvas.drawPath(
      mouth,
      mouthPaint,
    );

    canvas.save();

    canvas.clipPath(mouth);

    final Paint tongue = Paint()
      ..color = const Color(0xFFFF91B1);

    canvas.drawOval(
      const Rect.fromLTWH(42, 69, 16, 12),
      tongue,
    );

    final Paint tongueLight = Paint()
      ..color = const Color(0xFFFFC3D4);

    canvas.drawOval(
      const Rect.fromLTWH(45, 70, 7, 3),
      tongueLight,
    );

    // Pequenos dientes blancos y redondeados.
    final Paint teeth = Paint()
      ..color = Colors.white;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(42, 60, 16, 5),
        const Radius.circular(2.5),
      ),
      teeth,
    );

    canvas.restore();
  }

  // ==========================================================
  // SIMBOLO DE IDENTIFICACION
  // ==========================================================

  /// Conservamos un simbolo diferente por color.
  ///
  /// Asi no es necesario distinguir los colores
  /// para identificar cada tipo de bolita.
  void _drawSymbol(Canvas canvas) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: ball.symbol,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w900,
          height: 1.0,
          shadows: <Shadow>[
            Shadow(
              color: Color(0x704A3150),
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    painter.layout();

    painter.paint(
      canvas,
      Offset(
        50 - painter.width / 2,
        17 - painter.height / 2,
      ),
    );

    painter.dispose();
  }

  // ==========================================================
  // ESTRELLITAS DE LOS PODERES ESPECIALES
  // ==========================================================

  void _drawMagicSparkles(Canvas canvas) {
    for (int index = 0; index < 3; index++) {
      final double angle =
          phase * math.pi * 2 +
              index * math.pi * 2 / 3;

      final Offset center = Offset(
        50 + math.cos(angle) * 43,
        48 + math.sin(angle) * 43,
      );

      final double pulse =
          (math.sin(
                    phase * math.pi * 6 + index,
                  ) +
                  1) /
              2;

      _drawSparkle(
        canvas,
        center,
        3.5 + pulse * 2,
      );
    }
  }

  /// Dibuja una pequena estrella de cuatro puntas.
  void _drawSparkle(
    Canvas canvas,
    Offset center,
    double radius,
  ) {
    final Path path = Path();

    for (int point = 0; point < 8; point++) {
      final double angle =
          -math.pi / 2 + point * math.pi / 4;

      final double distance =
          point.isEven ? radius : radius * 0.28;

      final Offset vertex = Offset(
        center.dx + math.cos(angle) * distance,
        center.dy + math.sin(angle) * distance,
      );

      if (point == 0) {
        path.moveTo(
          vertex.dx,
          vertex.dy,
        );
      } else {
        path.lineTo(
          vertex.dx,
          vertex.dy,
        );
      }
    }

    path.close();

    final Paint glow = Paint()
      ..color = const Color(0xBFFFF176)
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        3,
      );

    canvas.drawPath(path, glow);

    final Paint star = Paint()
      ..color = const Color(0xFFFFF8C4);

    canvas.drawPath(path, star);
  }

  // ==========================================================
  // OPTIMIZACION
  // ==========================================================

  @override
  bool shouldRepaint(
    covariant _MagicBallPainter oldDelegate,
  ) {
    return oldDelegate.ball != ball ||
        oldDelegate.selected != selected ||
        oldDelegate.hinted != hinted ||
        oldDelegate.phase != phase ||
        oldDelegate.eyeOpening != eyeOpening;
  }
}
