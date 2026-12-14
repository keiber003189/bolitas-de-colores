import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../config/game_config.dart';
import '../models/game_move.dart';
import 'color_ball.dart';

/// Fila interactiva de cinco bolitas.
///
/// Permite desplazar todas las bolitas con el dedo
/// hacia la izquierda o hacia la derecha.
///
/// El movimiento es circular: las bolitas que salen
/// por un extremo reaparecen por el extremo contrario.
///
/// No utiliza botones ni flechas laterales.
class GameRow extends StatefulWidget {
  /// Número de la fila dentro del tablero.
  final int rowIndex;

  /// Colores actuales de las cinco bolitas.
  final List<int> colors;

  /// Indica si el jugador puede mover esta fila.
  final bool enabled;

  /// Activa o desactiva el rebote de las bolitas.
  final bool bouncing;

  /// Columnas que ya están completas.
  final Set<int> completedColumns;

  /// Columnas que deben mostrar una celebración.
  final Set<int> celebratingColumns;

  /// Pista que corresponde a esta fila.
  final GameMove? hint;

  /// Función que comunica el movimiento al motor.
  final ValueChanged<int> onMove;

  const GameRow({
    super.key,
    required this.rowIndex,
    required this.colors,
    required this.onMove,
    this.enabled = true,
    this.bouncing = true,
    this.completedColumns = const <int>{},
    this.celebratingColumns = const <int>{},
    this.hint,
  }) : assert(colors.length == GameConfig.columns);

  @override
  State<GameRow> createState() => _GameRowState();
}

class _GameRowState extends State<GameRow>
    with TickerProviderStateMixin {
  // Controlador para acomodar las bolitas al soltarlas.
  late final AnimationController _snapController;

  // Controlador para resaltar una pista.
  late final AnimationController _hintController;

  // Animación actual del desplazamiento.
  Animation<double>? _snapAnimation;

  // Desplazamiento horizontal de la fila.
  double _dragOffset = 0;

  // Ancho de una posición dentro de la fila.
  double _cellWidth = 1;

  // Indica si el jugador está arrastrando.
  bool _isDragging = false;

  // Indica si las bolitas se están acomodando.
  bool _isSnapping = false;

  // Preferencia de accesibilidad.
  bool _reduceMotion = false;

  // Movimiento que se aplicará al finalizar la animación.
  int _pendingSteps = 0;

  // Generación que permite invalidar animaciones antiguas.
  int _animationGeneration = 0;

  @override
  void initState() {
    super.initState();

    _snapController = AnimationController(
      vsync: this,
      duration: GameConfig.moveDuration,
    );

    _hintController = AnimationController(
      vsync: this,
      duration: GameConfig.hintPulseDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ??
            false;

    _updateHintAnimation();
  }

  @override
  void didUpdateWidget(covariant GameRow oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Comprobamos si los colores cambiaron desde
    // el motor, por ejemplo al reiniciar o deshacer.
    bool colorsChanged = false;

    for (int i = 0; i < widget.colors.length; i++) {
      if (widget.colors[i] != oldWidget.colors[i]) {
        colorsChanged = true;
        break;
      }
    }

    // Cancelamos cualquier interacción anterior
    // cuando el tablero cambia externamente.
    if (colorsChanged || !widget.enabled) {
      _cancelInteraction();
    }

    _updateHintAnimation();
  }

  // ==========================================================
  // ANIMACIÓN DE LAS PISTAS
  // ==========================================================

  bool get _hasHint {
    return widget.hint != null &&
        widget.hint!.row == widget.rowIndex &&
        widget.enabled;
  }

  void _updateHintAnimation() {
    if (_hasHint && !_reduceMotion) {
      if (!_hintController.isAnimating) {
        _hintController.repeat(reverse: true);
      }
    } else {
      _hintController.stop();
      _hintController.value = 0;
    }
  }

  // ==========================================================
  // INICIO DEL ARRASTRE
  // ==========================================================

  void _onDragStart(DragStartDetails details) {
    if (!widget.enabled || _isSnapping) {
      return;
    }

    setState(() {
      _isDragging = true;
      _dragOffset = 0;
    });
  }

  // ==========================================================
  // MOVIMIENTO DEL DEDO
  // ==========================================================

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_isDragging || !widget.enabled) {
      return;
    }

    final double delta = details.delta.dx;

    final double maximumOffset =
        _cellWidth * GameConfig.columns;

    setState(() {
      _dragOffset += delta;

      // Conservamos el movimiento circular aunque
      // el niño arrastre una distancia muy grande.
      if (_dragOffset >= maximumOffset ||
          _dragOffset <= -maximumOffset) {
        _dragOffset = _dragOffset.remainder(
          maximumOffset,
        );
      }
    });
  }

  // ==========================================================
  // FINAL DEL ARRASTRE
  // ==========================================================

  void _onDragEnd(DragEndDetails details) {
    if (!_isDragging) {
      return;
    }

    // Calculamos la posición más cercana.
    final int steps =
        (_dragOffset / _cellWidth).round();

    _finishDrag(steps);
  }

  /// Cancela un arrastre sin contabilizar un movimiento.
  void _onDragCancel() {
    if (!_isDragging) {
      return;
    }

    _finishDrag(0);
  }

  // ==========================================================
  // AJUSTE AUTOMÁTICO DE LAS BOLITAS
  // ==========================================================

  Future<void> _finishDrag(int steps) async {
    if (!mounted) {
      return;
    }

    final int generation = ++_animationGeneration;

    _pendingSteps = steps;

    final double targetOffset =
        steps * _cellWidth;

    setState(() {
      _isDragging = false;
      _isSnapping = true;

      _snapAnimation = Tween<double>(
        begin: _dragOffset,
        end: targetOffset,
      ).animate(
        CurvedAnimation(
          parent: _snapController,
          curve: Curves.easeOutCubic,
        ),
      );
    });

    // Si el dispositivo solicita reducir animaciones,
    // acomodamos directamente las bolitas.
    if (!_reduceMotion) {
      try {
        await _snapController.forward(
          from: 0,
        ).orCancel;
      } on TickerCanceled {
        return;
      }
    }

    // Evitamos aplicar movimientos antiguos
    // si la partida cambió durante la animación.
    if (!mounted ||
        generation != _animationGeneration) {
      return;
    }

    final int completedSteps = _pendingSteps;

    setState(() {
      _dragOffset = 0;
      _pendingSteps = 0;
      _isSnapping = false;
      _snapAnimation = null;
    });

    // Una vuelta completa no cuenta como movimiento,
    // porque las bolitas regresan a su posición original.
    if (completedSteps % GameConfig.columns != 0 &&
        widget.enabled) {
      widget.onMove(completedSteps);
    }
  }

  /// Cancela cualquier arrastre o animación pendiente.
  void _cancelInteraction() {
    _animationGeneration++;

    _snapController.stop(canceled: true);

    _dragOffset = 0;
    _pendingSteps = 0;
    _isDragging = false;
    _isSnapping = false;
    _snapAnimation = null;
  }

  // ==========================================================
  // CONSTRUCCIÓN DE LA FILA
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (
        BuildContext context,
        BoxConstraints constraints,
      ) {
        final double rowWidth =
            constraints.maxWidth;

        final double cellWidth =
            rowWidth / GameConfig.columns;

        _cellWidth = cellWidth;

        // Las bolitas ocupan casi todo el espacio.
        // Conservamos una pequeña separación entre ellas.
        final double ballSize =
            math.max(1.0, cellWidth - 8);

        // Reservamos espacio adicional para los rebotes.
        final double rowHeight = ballSize + 18;

        return Semantics(
          container: true,
          label: 'Fila ${widget.rowIndex + 1}',

          // Estos controles permiten mover la fila
          // mediante un lector de pantalla, sin mostrar
          // flechas adicionales en el tablero.
          onIncrease: widget.enabled
              ? () {
                  if (!_isDragging && !_isSnapping) {
                    widget.onMove(1);
                  }
                }
              : null,

          onDecrease: widget.enabled
              ? () {
                  if (!_isDragging && !_isSnapping) {
                    widget.onMove(-1);
                  }
                }
              : null,

          hint: 'Desliza hacia la izquierda o derecha',

          child: GestureDetector(
            behavior: HitTestBehavior.opaque,

            onHorizontalDragStart: widget.enabled
                ? _onDragStart
                : null,

            onHorizontalDragUpdate: widget.enabled
                ? _onDragUpdate
                : null,

            onHorizontalDragEnd: widget.enabled
                ? _onDragEnd
                : null,

            onHorizontalDragCancel: widget.enabled
                ? _onDragCancel
                : null,

            child: AnimatedBuilder(
              animation: Listenable.merge(
                <Listenable>[
                  _snapController,
                  _hintController,
                ],
              ),

              builder: (
                BuildContext context,
                Widget? child,
              ) {
                final double offset = _isSnapping
                    ? (_snapAnimation?.value ??
                        _dragOffset)
                    : _dragOffset;

                // La pista ilumina suavemente la fila.
                final double hintStrength = _hasHint
                    ? (_reduceMotion
                        ? 1.0
                        : _hintController.value)
                    : 0.0;

                final Color railColor = Color.lerp(
                  GameConfig.railColor,
                  const Color(0xFFFFE9A0),
                  hintStrength * 0.85,
                )!;

                return Container(
                  width: rowWidth,
                  height: rowHeight,

                  decoration: BoxDecoration(
                    color: railColor,

                    borderRadius:
                        BorderRadius.circular(
                      rowHeight / 2,
                    ),

                    border: Border.all(
                      color: _hasHint
                          ? const Color(0xFFFFC107)
                          : Colors.white,
                      width: 2,
                    ),

                    boxShadow: <BoxShadow>[
                      if (_hasHint)
                        BoxShadow(
                          color: const Color(
                            0xFFFFD54F,
                          ).withValues(
                            alpha: 0.20 +
                                hintStrength * 0.35,
                          ),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                    ],
                  ),

                  // Recortamos las bolitas al pasar
                  // por los extremos de la pista.
                  child: ClipRRect(
                    borderRadius:
                        BorderRadius.circular(
                      rowHeight / 2,
                    ),

                    child: Stack(
                      clipBehavior: Clip.hardEdge,

                      children: _buildCircularBalls(
                        rowWidth: rowWidth - 4,
                        rowHeight: rowHeight - 4,
                        ballSize: ballSize,
                        offset: offset,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  // ==========================================================
  // BOLITAS CON DESPLAZAMIENTO CIRCULAR
  // ==========================================================

  List<Widget> _buildCircularBalls({
    required double rowWidth,
    required double rowHeight,
    required double ballSize,
    required double offset,
  }) {
    final List<Widget> children = <Widget>[];

    final double cellWidth =
        rowWidth / GameConfig.columns;

    final bool interacting =
        _isDragging || _isSnapping;

    // Creamos posiciones adicionales a ambos lados.
    // Solo se muestran las bolitas que entran en la pista.
    //
    // Esto permite que una bolita aparezca por el
    // lado contrario sin saltos visibles.
    for (
      int virtualIndex = -GameConfig.columns;
      virtualIndex < GameConfig.columns * 2;
      virtualIndex++
    ) {
      final int colorPosition =
          virtualIndex % GameConfig.columns;

      final int colorIndex =
          widget.colors[colorPosition];

      final double left =
          virtualIndex * cellWidth +
              offset +
              (cellWidth - ballSize) / 2;

      // No construimos bolitas completamente invisibles.
      if (left + ballSize < 0 ||
          left > rowWidth) {
        continue;
      }

      final bool isOriginal =
          virtualIndex >= 0 &&
          virtualIndex < GameConfig.columns;

      // Mientras se mueve la fila, desactivamos
      // temporalmente las estrellas y el rebote.
      final bool isCompleted =
          !interacting &&
          widget.completedColumns.contains(
            colorPosition,
          );

      final bool celebrate =
          !interacting &&
          widget.celebratingColumns.contains(
            colorPosition,
          );

      children.add(
        Positioned(
          key: ValueKey<int>(virtualIndex),

          left: left,

          top: (rowHeight - ballSize - 12) / 2,

          child: ExcludeSemantics(
            excluding: !isOriginal,

            child: ColorBall(
              colorIndex: colorIndex,
              size: ballSize,

              bounceIndex:
                  widget.rowIndex *
                      GameConfig.columns +
                  colorIndex,

              bouncing: widget.bouncing,
              isDragging: interacting,

              isCompleted: isCompleted,
              celebrate: celebrate,
            ),
          ),
        ),
      );
    }

    return children;
  }

  // ==========================================================
  // LIBERACIÓN DE RECURSOS
  // ==========================================================

  @override
  void dispose() {
    _animationGeneration++;

    _snapController.dispose();
    _hintController.dispose();

    super.dispose();
  }
}
