import 'board_cell.dart';
import 'match_group.dart';

// ============================================================
// ESTADOS DE UN INTERCAMBIO
// ============================================================

/// Posibles resultados al intentar intercambiar dos bolitas.
enum SwapStatus {
  // El movimiento es valido.
  success,

  // Las posiciones no existen dentro del tablero.
  outOfBounds,

  // Las bolitas no son vecinas.
  notAdjacent,

  // Se intento mover una bolita hacia su propia posicion.
  samePosition,

  // El intercambio no genera ninguna combinacion.
  noMatch,

  // El tablero esta ejecutando una animacion.
  busy,

  // El nivel ya ha sido completado.
  levelCompleted,

  // Una de las posiciones esta vacia.
  emptyCell,
}

/// Mensajes amigables para cada resultado.
extension SwapStatusDetails on SwapStatus {
  /// Indica si el movimiento fue aceptado.
  bool get isSuccess {
    return this == SwapStatus.success;
  }

  /// Mensaje que puede mostrarse al jugador.
  ///
  /// Evitamos mensajes negativos o tecnicos,
  /// especialmente porque el juego es infantil.
  String get message {
    switch (this) {
      case SwapStatus.success:
        return '¡Muy bien!';

      case SwapStatus.outOfBounds:
        return '¡Prueba con otra bolita!';

      case SwapStatus.notAdjacent:
        return '¡Junta las bolitas vecinas!';

      case SwapStatus.samePosition:
        return '¡Desliza tu bolita!';

      case SwapStatus.noMatch:
        return '¡Busca tres colores iguales!';

      case SwapStatus.busy:
        return '¡Mira la magia!';

      case SwapStatus.levelCompleted:
        return '¡Lo lograste!';

      case SwapStatus.emptyCell:
        return '¡Llegan nuevas bolitas!';
    }
  }
}

// ============================================================
// MOVIMIENTO DE INTERCAMBIO
// ============================================================

/// Representa un intercambio entre dos posiciones.
///
/// Se utilizara para los movimientos del jugador
/// y para las pistas automaticas.
class BallSwap {
  /// Posicion inicial.
  final CellPosition from;

  /// Posicion de destino.
  final CellPosition to;

  const BallSwap({
    required this.from,
    required this.to,
  });

  /// Comprueba si ambas posiciones son iguales.
  bool get isSamePosition {
    return from == to;
  }

  /// Comprueba si ambas posiciones son vecinas.
  bool get isAdjacent {
    return from.isAdjacentTo(to);
  }

  /// Indica si el movimiento es horizontal.
  bool get isHorizontal {
    return from.row == to.row &&
        from.column != to.column;
  }

  /// Indica si el movimiento es vertical.
  bool get isVertical {
    return from.column == to.column &&
        from.row != to.row;
  }

  /// Intercambio inverso.
  ///
  /// Permite devolver las bolitas a sus posiciones
  /// originales cuando no se forma una combinacion.
  BallSwap get inverse {
    return BallSwap(
      from: to,
      to: from,
    );
  }

  /// Comprueba si ambas posiciones estan en el tablero.
  bool isInside({
    required int rows,
    required int columns,
  }) {
    return from.isInside(
          rows: rows,
          columns: columns,
        ) &&
        to.isInside(
          rows: rows,
          columns: columns,
        );
  }

  /// Direccion del desplazamiento.
  String get directionLabel {
    if (isSamePosition) {
      return 'sin movimiento';
    }

    if (!isAdjacent) {
      return 'no valido';
    }

    if (to.column > from.column) {
      return 'derecha';
    }

    if (to.column < from.column) {
      return 'izquierda';
    }

    if (to.row > from.row) {
      return 'abajo';
    }

    return 'arriba';
  }

  /// Permite comparar intercambios.
  @override
  bool operator ==(Object other) {
    return other is BallSwap &&
        other.from == from &&
        other.to == to;
  }

  @override
  int get hashCode {
    return Object.hash(from, to);
  }

  @override
  String toString() {
    return 'BallSwap($from -> $to)';
  }
}

// ============================================================
// MOVIMIENTO ANIMADO DE UNA BOLITA
// ============================================================

/// Registra el desplazamiento de una bolita.
///
/// Su identificador permite seguirla durante
/// el intercambio y la caida por gravedad.
class BallMovement {
  /// Bolita que se esta desplazando.
  final BoardCell ball;

  /// Posicion de origen.
  ///
  /// Puede tener una fila negativa cuando
  /// una nueva bolita llega desde arriba.
  final CellPosition from;

  /// Posicion final dentro del tablero.
  final CellPosition to;

  /// Indica si la bolita acaba de generarse.
  final bool isNewBall;

  const BallMovement({
    required this.ball,
    required this.from,
    required this.to,
    this.isNewBall = false,
  });

  /// Identidad permanente de la bolita.
  int get ballId => ball.id;

  /// Distancia horizontal recorrida.
  int get horizontalDistance {
    return (to.column - from.column).abs();
  }

  /// Distancia vertical recorrida.
  int get verticalDistance {
    return (to.row - from.row).abs();
  }

  /// Indica si se mueve hacia abajo.
  bool get isFalling {
    return to.row > from.row;
  }

  /// Indica si se desplaza horizontalmente.
  bool get isHorizontal {
    return horizontalDistance > 0 &&
        verticalDistance == 0;
  }

  /// Indica si se desplaza verticalmente.
  bool get isVertical {
    return verticalDistance > 0 &&
        horizontalDistance == 0;
  }

  /// Distancia total del movimiento.
  int get distance {
    return horizontalDistance + verticalDistance;
  }

  /// Duracion recomendada de la animacion.
  ///
  /// Las caidas largas duran un poco mas,
  /// pero limitamos el tiempo para mantener
  /// una experiencia fluida.
  Duration get recommendedDuration {
    if (isFalling) {
      final int milliseconds =
          (180 + verticalDistance * 55)
              .clamp(180, 500)
              .toInt();

      return Duration(
        milliseconds: milliseconds,
      );
    }

    return const Duration(milliseconds: 200);
  }

  @override
  String toString() {
    return 'BallMovement('
        'id: $ballId, '
        'desde: $from, '
        'hasta: $to, '
        'nueva: $isNewBall'
        ')';
  }
}

// ============================================================
// BOLITAS ELIMINADAS
// ============================================================

/// Guarda los datos de una bolita que desaparece.
///
/// Permite dibujar estrellas y particulas incluso
/// despues de retirar la bolita del tablero.
class RemovedBall {
  /// Bolita eliminada.
  final BoardCell ball;

  /// Posicion donde ocurre la explosion.
  final CellPosition position;

  /// Indica si su eliminacion activa un poder.
  final bool powerActivated;

  const RemovedBall({
    required this.ball,
    required this.position,
    this.powerActivated = false,
  });

  /// Identidad de la bolita eliminada.
  int get ballId => ball.id;

  /// Color de las particulas de explosion.
  int get particleColor => ball.mainColor;

  /// Puntos obtenidos por eliminar esta bolita.
  int get points {
    return ball.basePoints +
        (powerActivated ? ball.bonusPoints : 0);
  }

  /// Indica si la bolita tenia un poder.
  bool get wasSpecial => ball.isSpecial;

  @override
  String toString() {
    return 'RemovedBall('
        'id: $ballId, '
        'posicion: $position, '
        'puntos: $points'
        ')';
  }
}

// ============================================================
// TRANSFORMACIONES MAGICAS
// ============================================================

/// Representa una bolita normal que se transforma
/// en una bolita con poderes especiales.
class BallTransformation {
  /// Estado anterior de la bolita.
  final BoardCell before;

  /// Estado posterior a la transformacion.
  final BoardCell after;

  /// Posicion donde aparece el nuevo poder.
  final CellPosition position;

  BallTransformation({
    required this.before,
    required this.after,
    required this.position,
  }) {
    // La transformacion conserva la identidad.
    if (before.id != after.id) {
      throw ArgumentError(
        'La bolita debe conservar su identidad.',
      );
    }

    // El nuevo objeto debe tener un poder especial.
    if (!after.isSpecial) {
      throw ArgumentError(
        'La transformacion debe generar un poder.',
      );
    }
  }

  /// Identidad de la bolita transformada.
  int get ballId => after.id;

  /// Nombre del nuevo poder.
  String get powerName => after.label;

  /// Simbolo del nuevo poder.
  String get symbol => after.symbol;

  /// Color del efecto magico.
  int get accentColor => after.accentColor;

  @override
  String toString() {
    return 'BallTransformation('
        'id: $ballId, '
        'poder: $powerName'
        ')';
  }
}

// ============================================================
// RESULTADO DE LA GRAVEDAD
// ============================================================

/// Describe una caida completa de bolitas.
///
/// Guarda las bolitas que bajan y las nuevas
/// bolitas que entran desde la parte superior.
class GravityResult {
  /// Movimientos de las bolitas existentes.
  final List<BallMovement> fallingBalls;

  /// Movimientos de las nuevas bolitas.
  final List<BallMovement> newBalls;

  GravityResult({
    Iterable<BallMovement> fallingBalls =
        const <BallMovement>[],
    Iterable<BallMovement> newBalls =
        const <BallMovement>[],
  })  : fallingBalls =
            List<BallMovement>.unmodifiable(fallingBalls),
        newBalls =
            List<BallMovement>.unmodifiable(newBalls);

  /// Indica si hay movimientos para animar.
  bool get hasMovements {
    return fallingBalls.isNotEmpty ||
        newBalls.isNotEmpty;
  }

  /// Cantidad de bolitas nuevas generadas.
  int get newBallCount => newBalls.length;

  /// Cantidad de bolitas que bajaron.
  int get fallingBallCount => fallingBalls.length;

  /// Cantidad total de desplazamientos.
  int get movementCount {
    return fallingBallCount + newBallCount;
  }

  /// Todos los movimientos de esta ronda.
  List<BallMovement> get allMovements {
    return List<BallMovement>.unmodifiable(
      <BallMovement>[
        ...fallingBalls,
        ...newBalls,
      ],
    );
  }

  /// Duracion de la animacion mas larga.
  ///
  /// Permite saber cuando todas las bolitas
  /// han terminado de caer.
  Duration get recommendedDuration {
    int longest = 0;

    for (final BallMovement movement in allMovements) {
      final int duration =
          movement.recommendedDuration.inMilliseconds;

      if (duration > longest) {
        longest = duration;
      }
    }

    return Duration(milliseconds: longest);
  }

  @override
  String toString() {
    return 'GravityResult('
        'caidas: $fallingBallCount, '
        'nuevas: $newBallCount'
        ')';
  }
}

// ============================================================
// RONDA DE EXPLOSION
// ============================================================

/// Representa una ronda de eliminaciones.
///
/// Una jugada puede producir varias rondas
/// consecutivas mediante combinaciones en cadena.
class ExplosionResult {
  /// Numero de ronda dentro del combo.
  final int chainIndex;

  /// Combinaciones que originaron la explosion.
  final List<MatchGroup> groups;

  /// Bolitas que fueron eliminadas.
  final List<RemovedBall> removedBalls;

  /// Bolitas que se convirtieron en poderes.
  final List<BallTransformation> transformations;

  /// Puntos adicionales por crear combinaciones.
  final int combinationBonus;

  ExplosionResult({
    required this.chainIndex,
    Iterable<MatchGroup> groups =
        const <MatchGroup>[],
    Iterable<RemovedBall> removedBalls =
        const <RemovedBall>[],
    Iterable<BallTransformation> transformations =
        const <BallTransformation>[],
    this.combinationBonus = 0,
  })  : groups =
            List<MatchGroup>.unmodifiable(groups),
        removedBalls =
            List<RemovedBall>.unmodifiable(removedBalls),
        transformations =
            List<BallTransformation>.unmodifiable(
              transformations,
            ) {
    if (chainIndex < 1) {
      throw ArgumentError(
        'El numero de ronda debe ser positivo.',
      );
    }

    if (combinationBonus < 0) {
      throw ArgumentError(
        'La bonificacion no puede ser negativa.',
      );
    }

    // Evitamos contabilizar dos veces una misma bolita.
    final Set<int> ids = <int>{};

    for (final RemovedBall removed in this.removedBalls) {
      if (!ids.add(removed.ballId)) {
        throw ArgumentError(
          'Una bolita no puede eliminarse dos veces.',
        );
      }
    }

    // Una bolita eliminada no puede transformarse
    // durante la misma ronda.
    for (final BallTransformation transformation
        in this.transformations) {
      if (!ids.add(transformation.ballId)) {
        throw ArgumentError(
          'Una bolita no puede eliminarse '
          'y transformarse al mismo tiempo.',
        );
      }
    }
  }

  /// Cantidad de bolitas eliminadas.
  int get removedCount => removedBalls.length;

  /// Cantidad de poderes creados.
  int get createdPowerCount => transformations.length;

  /// Indica si hubo alguna eliminacion.
  bool get hasExplosion => removedBalls.isNotEmpty;

  /// Indica si aparecieron poderes nuevos.
  bool get hasTransformations {
    return transformations.isNotEmpty;
  }

  /// Multiplicador limitado a cinco.
  int get multiplier {
    return chainIndex > 5 ? 5 : chainIndex;
  }

  /// Puntos obtenidos por todas las bolitas eliminadas.
  int get removedBallPoints {
    int result = 0;

    for (final RemovedBall removed in removedBalls) {
      result += removed.points;
    }

    return result;
  }

  /// Puntos por las bolitas que se transformaron.
  ///
  /// Aunque no desaparecen, forman parte
  /// de una combinacion valida.
  int get transformationPoints {
    int result = 0;

    for (final BallTransformation transformation
        in transformations) {
      result += transformation.before.basePoints;
    }

    return result;
  }

  /// Puntuacion total de la ronda.
  int get totalPoints {
    return (
      removedBallPoints +
      transformationPoints +
      combinationBonus
    ) * multiplier;
  }

  /// Posiciones afectadas por las explosiones.
  Set<CellPosition> get affectedPositions {
    return Set<CellPosition>.unmodifiable(
      removedBalls.map(
        (RemovedBall removed) => removed.position,
      ),
    );
  }

  /// Cantidad de poderes activados.
  int get activatedPowerCount {
    return removedBalls.where(
      (RemovedBall removed) =>
          removed.powerActivated,
    ).length;
  }

  /// Mensaje alegre para celebrar la ronda.
  String get celebrationMessage {
    if (chainIndex >= 5) {
      return '¡Magia de colores!';
    }

    if (chainIndex == 4) {
      return '¡Increíble!';
    }

    if (chainIndex == 3) {
      return '¡Súper combo!';
    }

    if (chainIndex == 2) {
      return '¡Fantástico!';
    }

    if (createdPowerCount > 0) {
      return '¡Una bolita mágica!';
    }

    if (activatedPowerCount > 0) {
      return '¡Explosión mágica!';
    }

    return '¡Muy bien!';
  }

  /// Duracion recomendada de la explosion.
  Duration get recommendedDuration {
    if (activatedPowerCount > 0) {
      return const Duration(milliseconds: 650);
    }

    return const Duration(milliseconds: 400);
  }

  @override
  String toString() {
    return 'ExplosionResult('
        'cadena: $chainIndex, '
        'eliminadas: $removedCount, '
        'poderes: $createdPowerCount, '
        'puntos: $totalPoints'
        ')';
  }
}

// ============================================================
// RONDA COMPLETA DE COMBINACIONES
// ============================================================

/// Une una explosion con la caida posterior.
///
/// Primero desaparecen las bolitas combinadas.
/// Despues bajan las restantes y aparecen otras.
class CascadeStep {
  /// Resultado de la explosion.
  final ExplosionResult explosion;

  /// Resultado de la gravedad.
  final GravityResult gravity;

  const CascadeStep({
    required this.explosion,
    required this.gravity,
  });

  /// Numero de ronda.
  int get chainIndex => explosion.chainIndex;

  /// Puntos obtenidos.
  int get points => explosion.totalPoints;

  /// Cantidad de bolitas eliminadas.
  int get removedCount => explosion.removedCount;

  /// Cantidad de poderes creados.
  int get createdPowerCount {
    return explosion.createdPowerCount;
  }

  /// Duracion total recomendada de la ronda.
  Duration get recommendedDuration {
    return explosion.recommendedDuration +
        gravity.recommendedDuration;
  }
}

// ============================================================
// RESULTADO COMPLETO DE UNA JUGADA
// ============================================================

/// Resultado final de un intercambio de bolitas.
///
/// Contiene todos los datos necesarios para que
/// la interfaz reproduzca las animaciones en orden:
///
/// 1. Intercambio.
/// 2. Explosion.
/// 3. Transformaciones magicas.
/// 4. Caida por gravedad.
/// 5. Aparicion de nuevas bolitas.
/// 6. Combos consecutivos.
/// 7. Actualizacion de puntos.
class SwapResult {
  /// Estado del intercambio.
  final SwapStatus status;

  /// Movimiento solicitado por el jugador.
  final BallSwap swap;

  /// Desplazamientos iniciales de las bolitas.
  final List<BallMovement> swapMovements;

  /// Rondas de explosiones y caidas.
  final List<CascadeStep> cascades;

  /// Indica si el motor tuvo que reorganizar el tablero
  /// porque ya no existian movimientos posibles.
  final bool boardReshuffled;

  /// Indica si se alcanzo el objetivo del nivel.
  final bool levelCompleted;

  SwapResult({
    required this.status,
    required this.swap,
    Iterable<BallMovement> swapMovements =
        const <BallMovement>[],
    Iterable<CascadeStep> cascades =
        const <CascadeStep>[],
    this.boardReshuffled = false,
    this.levelCompleted = false,
  })  : swapMovements =
            List<BallMovement>.unmodifiable(
              swapMovements,
            ),
        cascades =
            List<CascadeStep>.unmodifiable(cascades) {
    if (!status.isSuccess &&
        this.cascades.isNotEmpty) {
      throw ArgumentError(
        'Una jugada rechazada no puede '
        'tener explosiones.',
      );
    }
  }

  /// Crea un resultado para un movimiento rechazado.
  factory SwapResult.rejected({
    required SwapStatus status,
    required BallSwap swap,
    Iterable<BallMovement> swapMovements =
        const <BallMovement>[],
  }) {
    if (status.isSuccess) {
      throw ArgumentError(
        'El estado debe representar '
        'un movimiento rechazado.',
      );
    }

    return SwapResult(
      status: status,
      swap: swap,
      swapMovements: swapMovements,
    );
  }

  /// Indica si el intercambio fue aceptado.
  bool get isSuccess => status.isSuccess;

  /// Indica si se debe devolver una bolita
  /// a su posicion original.
  bool get shouldReverseSwap {
    return status == SwapStatus.noMatch &&
        swapMovements.isNotEmpty;
  }

  /// Desplazamientos para devolver las bolitas
  /// a sus posiciones originales.
  List<BallMovement> get reverseMovements {
    if (!shouldReverseSwap) {
      return const <BallMovement>[];
    }

    return List<BallMovement>.unmodifiable(
      swapMovements.map(
        (BallMovement movement) {
          return BallMovement(
            ball: movement.ball,
            from: movement.to,
            to: movement.from,
          );
        },
      ),
    );
  }

  /// Cantidad de rondas consecutivas.
  int get comboCount => cascades.length;

  /// Indica si hubo combinaciones en cadena.
  bool get hasCombo => comboCount > 1;

  /// Puntuacion obtenida en toda la jugada.
  int get totalPoints {
    int result = 0;

    for (final CascadeStep step in cascades) {
      result += step.points;
    }

    return result;
  }

  /// Cantidad total de bolitas eliminadas.
  int get totalRemovedBalls {
    int result = 0;

    for (final CascadeStep step in cascades) {
      result += step.removedCount;
    }

    return result;
  }

  /// Cantidad total de poderes creados.
  int get totalCreatedPowers {
    int result = 0;

    for (final CascadeStep step in cascades) {
      result += step.createdPowerCount;
    }

    return result;
  }

  /// Cantidad total de poderes activados.
  int get totalActivatedPowers {
    int result = 0;

    for (final CascadeStep step in cascades) {
      result += step.explosion.activatedPowerCount;
    }

    return result;
  }

  /// Cantidad de bolitas eliminadas por cada color.
  ///
  /// Servira para los objetivos de los niveles.
  /// Ejemplo: eliminar veinte bolitas rojas.
  Map<BallColor, int> get removedByColor {
    final Map<BallColor, int> result =
        <BallColor, int>{};

    for (final CascadeStep step in cascades) {
      for (final RemovedBall removed
          in step.explosion.removedBalls) {
        final BallColor color = removed.ball.color;

        result[color] = (result[color] ?? 0) + 1;
      }
    }

    return Map<BallColor, int>.unmodifiable(result);
  }

  /// Mensaje final de la jugada.
  String get message {
    if (!isSuccess) {
      return status.message;
    }

    if (levelCompleted) {
      return '¡Lo lograste!';
    }

    if (cascades.isEmpty) {
      return '¡Muy bien!';
    }

    return cascades.last.explosion.celebrationMessage;
  }

  /// Duracion recomendada de las animaciones principales.
  Duration get recommendedDuration {
    Duration result = swapMovements.isEmpty
        ? Duration.zero
        : const Duration(milliseconds: 200);

    if (shouldReverseSwap) {
      result += const Duration(milliseconds: 200);
    }

    for (final CascadeStep step in cascades) {
      result += step.recommendedDuration;
    }

    return result;
  }

  @override
  String toString() {
    return 'SwapResult('
        'estado: ${status.name}, '
        'combos: $comboCount, '
        'eliminadas: $totalRemovedBalls, '
        'poderes: $totalCreatedPowers, '
        'puntos: $totalPoints'
        ')';
  }
}
