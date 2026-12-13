import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../config/game_config.dart';

/// Bolita infantil con apariencia tridimensional.
///
/// Incluye brillo, sombra, símbolo de accesibilidad,
/// rebote suave y celebración con estrellas.
///
/// No necesita imágenes ni paquetes externos.
class ColorBall extends StatefulWidget {
  /// Identificador del color, entre cero y cuatro.
  final int colorIndex;

  /// Diámetro de la bolita.
  final double size;

  /// Posición utilizada para alternar el rebote.
  final int bounceIndex;

  /// Indica si la animación de rebote está habilitada.
  final bool bouncing;

  /// Indica si la fila está siendo arrastrada.
  final bool isDragging;

  /// Indica si la columna está completa.
  final bool isCompleted;

  /// Permite activar las estrellas de celebración.
  final bool celebrate;

  const ColorBall({
    super.key,
    required this.colorIndex,
    required this.size,
    this.bounceIndex = 0,
    this.bouncing = true,
    this.isDragging = false,
    this.isCompleted = false,
    this.celebrate = false,
  }) : assert(colorIndex >= 0 && colorIndex < 5),
       assert(size > 0);

  @override
  State<ColorBall> createState() => _ColorBallState();
}

class _ColorBallState extends State<ColorBall>
    with TickerProviderStateMixin {
  // Controlador del rebote continuo.
  late final AnimationController _bounceController;

  // Controlador de las estrellas de celebración.
  late final AnimationController _celebrationController;

  // Preferencia de accesibilidad del dispositivo.
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();

    // Cada rebote tarda aproximadamente un segundo
    // y medio en completar su ciclo.
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Las estrellas aparecen durante un periodo corto.
    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    // Alternamos el inicio del rebote entre las bolitas.
    _bounceController.value =
        (widget.bounceIndex * 0.13) % 1.0;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Respetamos la configuración de accesibilidad.
    _reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ??
            false;

    _updateBounce();

    if (widget.celebrate &&
        !_reduceMotion &&
        !_celebrationController.isAnimating &&
        _celebrationController.value == 0) {
      _celebrationController.forward();
    }

    if (_reduceMotion) {
      _celebrationController.stop();
    }
  }

  @override
  void didUpdateWidget(covariant ColorBall oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Detenemos o reanudamos el rebote según
    // el estado de la interacción.
    _updateBounce();

    // Las estrellas se activan al recibir
    // una nueva orden de celebración.
    if (widget.celebrate &&
        !oldWidget.celebrate &&
        !_reduceMotion) {
      _celebrationController.forward(from: 0);
    }

    // Preparamos el controlador para otra celebración.
    if (!widget.celebrate && oldWidget.celebrate) {
      _celebrationController.reset();
    }
  }

  // ==========================================================
  // CONTROL DEL REBOTE
  // ==========================================================

  void _updateBounce() {
    final bool shouldBounce =
        widget.bouncing &&
        !widget.isDragging &&
        !widget.isCompleted &&
        !_reduceMotion;

    if (shouldBounce) {
      if (!_bounceController.isAnimating) {
        _bounceController.repeat();
      }
    } else {
      _bounceController.stop();
    }
  }

  // ==========================================================
  // CONSTRUCCIÓN DE LA BOLITA
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final Color mainColor =
        GameConfig.ballColors[widget.colorIndex];

    final Color darkColor =
        GameConfig.ballDarkColors[widget.colorIndex];

    final String symbol =
        GameConfig.ballSymbols[widget.colorIndex];

    final String name =
        GameConfig.ballNames[widget.colorIndex];

    return Semantics(
      label: widget.isCompleted
          ? '$name, columna completada'
          : name,
      child: ExcludeSemantics(
        child: SizedBox(
          width: widget.size,
          height: widget.size + 12,
          child: AnimatedBuilder(
            animation: Listenable.merge(
              <Listenable>[
                _bounceController,
                _celebrationController,
              ],
            ),
            builder: (BuildContext context, Widget? child) {
              // Calculamos una onda suave para simular
              // el movimiento vertical del rebote.
              final double wave =
                  (1 -
                      math.cos(
                        _bounceController.value *
                            2 *
                            math.pi,
                      )) /
                  2;

              final bool shouldBounce =
                  widget.bouncing &&
                  !widget.isDragging &&
                  !widget.isCompleted &&
                  !_reduceMotion;

              final double bounce =
                  shouldBounce ? wave : 0;

              // La bolita sube aproximadamente
              // seis píxeles durante el rebote.
              final double verticalOffset =
                  -bounce * widget.size * 0.11;

              // Efecto elástico: al tocar la superficie
              // se aplasta ligeramente.
              final double scaleX =
                  1.025 - bounce * 0.04;

              final double scaleY =
                  0.975 + bounce * 0.05;

              return Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: <Widget>[
                  // Sombra debajo de la bolita.
                  Positioned(
                    bottom: 1,
                    child: Container(
                      width: widget.size *
                          (0.68 - bounce * 0.12),
                      height: widget.size * 0.12,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(
                          alpha: 0.13 - bounce * 0.06,
                        ),
                        borderRadius:
                            BorderRadius.circular(100),
                      ),
                    ),
                  ),

                  // Cuerpo de la bolita.
                  Transform.translate(
                    offset: Offset(0, verticalOffset),
                    child: Transform.scale(
                      scaleX: shouldBounce ? scaleX : 1,
                      scaleY: shouldBounce ? scaleY : 1,
                      child: _buildBall(
                        mainColor,
                        darkColor,
                        symbol,
                      ),
                    ),
                  ),

                  // Estrellas de celebración.
                  if (widget.celebrate &&
                      !_reduceMotion &&
                      _celebrationController.isAnimating)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _BallStarsPainter(
                            progress:
                                _celebrationController.value,
                            color: mainColor,
                          ),
                        ),
                      ),
                    ),

                  // Indicador estático para personas
                  // que prefieren reducir animaciones.
                  if (widget.isCompleted)
                    Positioned(
                      right: -2,
                      top: 0,
                      child: Icon(
                        Icons.star_rounded,
                        size: widget.size * 0.32,
                        color: const Color(0xFFFFD54F),
                        shadows: const <Shadow>[
                          Shadow(
                            color: Color(0x66895A00),
                            blurRadius: 3,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // DISEÑO TRIDIMENSIONAL
  // ==========================================================

  Widget _buildBall(
    Color mainColor,
    Color darkColor,
    String symbol,
  ) {
    // Mezclamos blanco con el color principal
    // para crear un reflejo natural.
    final Color lightColor =
        Color.lerp(mainColor, Colors.white, 0.65)!;

    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,

        // Degradado radial para crear volumen.
        gradient: RadialGradient(
          center: const Alignment(-0.45, -0.55),
          radius: 1.05,
          colors: <Color>[
            lightColor,
            mainColor,
            darkColor,
          ],
          stops: const <double>[
            0,
            0.42,
            1,
          ],
        ),

        // Borde brillante de aspecto plástico.
        border: Border.all(
          color: Colors.white.withValues(
            alpha: 0.65,
          ),
          width: 1.6,
        ),

        // Sombra y brillo exterior.
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: darkColor.withValues(
              alpha: 0.24,
            ),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),

          if (widget.isCompleted)
            const BoxShadow(
              color: Color(0xAAFFD54F),
              blurRadius: 12,
              spreadRadius: 2,
            ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // Reflejo blanco superior.
          Positioned(
            top: widget.size * 0.12,
            left: widget.size * 0.16,
            child: Transform.rotate(
              angle: -0.45,
              child: Container(
                width: widget.size * 0.30,
                height: widget.size * 0.13,
                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(100),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      Color(0xF5FFFFFF),
                      Color(0x55FFFFFF),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Pequeño reflejo adicional.
          Positioned(
            top: widget.size * 0.23,
            left: widget.size * 0.12,
            child: Container(
              width: widget.size * 0.075,
              height: widget.size * 0.075,
              decoration: const BoxDecoration(
                color: Color(0xCCFFFFFF),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // Símbolo de accesibilidad.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              symbol,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: widget.size * 0.54,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                height: 1,
                shadows: const <Shadow>[
                  Shadow(
                    color: Color(0x99000000),
                    blurRadius: 3,
                    offset: Offset(0, 1.5),
                  ),
                ],
              ),
            ),
          ),

          // Reflejo suave en el borde inferior.
          Positioned(
            bottom: widget.size * 0.09,
            child: Container(
              width: widget.size * 0.36,
              height: widget.size * 0.045,
              decoration: BoxDecoration(
                color: Colors.white.withValues(
                  alpha: 0.20,
                ),
                borderRadius:
                    BorderRadius.circular(100),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // LIBERACIÓN DE RECURSOS
  // ==========================================================

  @override
  void dispose() {
    _bounceController.dispose();
    _celebrationController.dispose();

    super.dispose();
  }
}

// ============================================================
// ESTRELLAS DE CELEBRACIÓN
// ============================================================

/// Dibuja pequeñas estrellas alrededor de la bolita
/// cuando el jugador completa una columna.
class _BallStarsPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _BallStarsPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final double easedProgress =
        Curves.easeOutCubic.transform(progress);

    final double opacity =
        (1 - progress).clamp(0.0, 1.0).toDouble();

    const List<Color> starColors = <Color>[
      Color(0xFFFFD54F),
      Color(0xFFFFF59D),
      Color(0xFFFFFFFF),
      Color(0xFFFFB74D),
    ];

    // Cada bolita lanza seis estrellas pequeñas.
    for (int i = 0; i < 6; i++) {
      final double angle =
          i * 2 * math.pi / 6;

      final double distance =
          size.width *
              (0.32 + easedProgress * 0.48);

      final Offset position = center + Offset(
        math.cos(angle) * distance,
        math.sin(angle) * distance,
      );

      final double radius =
          size.width *
              0.12 *
              (1 - progress * 0.45);

      final Color starColor = i == 0
          ? color
          : starColors[i % starColors.length];

      final Paint paint = Paint()
        ..color = starColor.withValues(
          alpha: opacity,
        )
        ..isAntiAlias = true;

      final Path star = Path();

      // Cada estrella tiene cinco puntas.
      for (int point = 0; point < 10; point++) {
        final double starAngle =
            point * math.pi / 5 -
                math.pi / 2 +
                progress;

        final double pointRadius =
            point.isEven
                ? radius
                : radius * 0.43;

        final double x =
            position.dx +
                math.cos(starAngle) * pointRadius;

        final double y =
            position.dy +
                math.sin(starAngle) * pointRadius;

        if (point == 0) {
          star.moveTo(x, y);
        } else {
          star.lineTo(x, y);
        }
      }

      star.close();

      canvas.drawPath(star, paint);
    }
  }

  @override
  bool shouldRepaint(
    covariant _BallStarsPainter oldDelegate,
  ) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color;
  }
}
