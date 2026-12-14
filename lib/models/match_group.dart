import 'board_cell.dart';
import 'special_ball_type.dart';

// ============================================================
// TIPOS DE COMBINACIONES
// ============================================================

/// Formas que pueden construir las bolitas del mismo color.
enum MatchType {
  // Tres bolitas en linea.
  three,

  // Cuatro bolitas en una fila.
  horizontalFour,

  // Cuatro bolitas en una columna.
  verticalFour,

  // Cinco o mas bolitas en linea.
  fiveOrMore,

  // Cuatro bolitas formando un cuadrado.
  square,

  // Combinacion en forma de L.
  lShape,

  // Combinacion en forma de T.
  tShape,

  // Combinacion en forma de cruz.
  cross,
}

/// Propiedades de cada combinacion.
extension MatchTypeDetails on MatchType {
  /// Nombre que aparecera en los mensajes del juego.
  String get label {
    switch (this) {
      case MatchType.three:
        return '¡Genial!';

      case MatchType.horizontalFour:
      case MatchType.verticalFour:
        return '¡Super rayo!';

      case MatchType.fiveOrMore:
        return '¡Arcoiris magico!';

      case MatchType.square:
        return '¡Mariposa magica!';

      case MatchType.lShape:
        return '¡Explosion de colores!';

      case MatchType.tShape:
        return '¡Estrella magica!';

      case MatchType.cross:
        return '¡Super explosion!';
    }
  }

  /// Simbolo decorativo de la combinacion.
  String get emoji {
    switch (this) {
      case MatchType.three:
        return '✨';

      case MatchType.horizontalFour:
      case MatchType.verticalFour:
        return '⚡';

      case MatchType.fiveOrMore:
        return '🌈';

      case MatchType.square:
        return '🦋';

      case MatchType.lShape:
        return '💥';

      case MatchType.tShape:
        return '🌟';

      case MatchType.cross:
        return '🎉';
    }
  }

  /// Poder especial generado por la combinacion.
  SpecialBallType get generatedPower {
    switch (this) {
      case MatchType.three:
        return SpecialBallType.normal;

      case MatchType.horizontalFour:
        return SpecialBallType.horizontalRocket;

      case MatchType.verticalFour:
        return SpecialBallType.verticalRocket;

      case MatchType.fiveOrMore:
        return SpecialBallType.rainbow;

      case MatchType.square:
        return SpecialBallType.butterfly;

      case MatchType.lShape:
        return SpecialBallType.bomb;

      case MatchType.tShape:
        return SpecialBallType.star;

      case MatchType.cross:
        return SpecialBallType.bomb;
    }
  }

  /// Indica si la combinacion genera un poder.
  bool get createsSpecialBall {
    return generatedPower != SpecialBallType.normal;
  }

  /// Cantidad minima de bolitas necesarias.
  int get minimumCells {
    switch (this) {
      case MatchType.three:
        return 3;

      case MatchType.horizontalFour:
      case MatchType.verticalFour:
      case MatchType.square:
        return 4;

      case MatchType.fiveOrMore:
      case MatchType.lShape:
      case MatchType.tShape:
      case MatchType.cross:
        return 5;
    }
  }

  /// Prioridad para resolver combinaciones superpuestas.
  ///
  /// Si una bolita pertenece a varias combinaciones,
  /// el motor dara prioridad a los poderes superiores.
  int get priority {
    switch (this) {
      case MatchType.three:
        return 1;

      case MatchType.square:
        return 2;

      case MatchType.horizontalFour:
      case MatchType.verticalFour:
        return 3;

      case MatchType.tShape:
        return 4;

      case MatchType.lShape:
        return 5;

      case MatchType.cross:
        return 6;

      case MatchType.fiveOrMore:
        return 7;
    }
  }

  /// Bonificacion por crear una combinacion especial.
  ///
  /// Se suma a los puntos basicos de las bolitas.
  int get bonusPoints {
    switch (this) {
      case MatchType.three:
        return 0;

      case MatchType.square:
        return 15;

      case MatchType.horizontalFour:
      case MatchType.verticalFour:
        return 20;

      case MatchType.tShape:
        return 30;

      case MatchType.lShape:
        return 40;

      case MatchType.cross:
        return 50;

      case MatchType.fiveOrMore:
        return 50;
    }
  }
}

// ============================================================
// GRUPO DE BOLITAS COMBINADAS
// ============================================================

/// Representa un conjunto de bolitas del mismo color.
///
/// Conserva las posiciones de todas las bolitas
/// que participan en una combinacion.
///
/// El motor utilizara este objeto para decidir
/// cuales deben desaparecer y si debe crearse
/// una bolita especial.
class MatchGroup {
  /// Color de las bolitas combinadas.
  final BallColor color;

  /// Forma de la combinacion.
  final MatchType type;

  /// Posiciones protegidas contra cambios externos.
  final Set<CellPosition> cells;

  /// Lugar preferido para generar el poder especial.
  ///
  /// Normalmente sera la posicion a la que el
  /// jugador ha desplazado su bolita.
  final CellPosition? preferredOrigin;

  MatchGroup({
    required this.color,
    required this.type,
    required Iterable<CellPosition> cells,
    this.preferredOrigin,
  }) : cells = Set<CellPosition>.unmodifiable(cells) {
    // Una combinacion debe tener suficientes bolitas.
    if (this.cells.length < type.minimumCells) {
      throw ArgumentError(
        'La combinacion no contiene suficientes bolitas.',
      );
    }

    // El origen especial debe pertenecer al grupo.
    if (preferredOrigin != null &&
        !this.cells.contains(preferredOrigin)) {
      throw ArgumentError(
        'El origen debe pertenecer a la combinacion.',
      );
    }
  }

  // ==========================================================
  // PROPIEDADES GENERALES
  // ==========================================================

  /// Cantidad de bolitas que forman la combinacion.
  int get count => cells.length;

  /// Nombre del mensaje de felicitacion.
  String get label => type.label;

  /// Simbolo decorativo.
  String get emoji => type.emoji;

  /// Prioridad de la combinacion.
  int get priority => type.priority;

  /// Indica si se debe generar una bolita magica.
  bool get createsSpecialBall {
    return type.createsSpecialBall;
  }

  /// Tipo de poder que se generara.
  SpecialBallType get generatedPower {
    return type.generatedPower;
  }

  /// Puntos basicos por formar la combinacion.
  ///
  /// Cada posicion combinada aporta diez puntos.
  int get basePoints {
    return count * 10;
  }

  /// Bonificacion adicional.
  int get bonusPoints {
    return type.bonusPoints;
  }

  /// Puntuacion de esta combinacion.
  ///
  /// El motor evitara contar dos veces las bolitas
  /// que pertenezcan a combinaciones superpuestas.
  int get totalPoints {
    return basePoints + bonusPoints;
  }

  // ==========================================================
  // POSICIONES DEL GRUPO
  // ==========================================================

  /// Primera fila ocupada por la combinacion.
  int get topRow {
    int result = cells.first.row;

    for (final CellPosition cell in cells) {
      if (cell.row < result) {
        result = cell.row;
      }
    }

    return result;
  }

  /// Ultima fila ocupada por la combinacion.
  int get bottomRow {
    int result = cells.first.row;

    for (final CellPosition cell in cells) {
      if (cell.row > result) {
        result = cell.row;
      }
    }

    return result;
  }

  /// Primera columna ocupada.
  int get leftColumn {
    int result = cells.first.column;

    for (final CellPosition cell in cells) {
      if (cell.column < result) {
        result = cell.column;
      }
    }

    return result;
  }

  /// Ultima columna ocupada.
  int get rightColumn {
    int result = cells.first.column;

    for (final CellPosition cell in cells) {
      if (cell.column > result) {
        result = cell.column;
      }
    }

    return result;
  }

  /// Altura de la combinacion.
  int get height {
    return bottomRow - topRow + 1;
  }

  /// Anchura de la combinacion.
  int get width {
    return rightColumn - leftColumn + 1;
  }

  /// Comprueba si todas las bolitas estan
  /// en una misma fila.
  bool get isHorizontal {
    return height == 1;
  }

  /// Comprueba si todas las bolitas estan
  /// en una misma columna.
  bool get isVertical {
    return width == 1;
  }

  /// Comprueba si la combinacion ocupa
  /// un cuadrado completo de dos por dos.
  bool get isSquare {
    return width == 2 &&
        height == 2 &&
        count == 4;
  }

  // ==========================================================
  // SELECCION DEL ORIGEN ESPECIAL
  // ==========================================================

  /// Selecciona donde aparecera la bolita magica.
  ///
  /// Si existe una posicion preferida, la utilizamos.
  /// De lo contrario, buscamos la posicion mas
  /// cercana al centro de la combinacion.
  CellPosition get specialOrigin {
    if (preferredOrigin != null) {
      return preferredOrigin!;
    }

    final double centerRow =
        (topRow + bottomRow) / 2;

    final double centerColumn =
        (leftColumn + rightColumn) / 2;

    CellPosition bestPosition = cells.first;
    double bestDistance = double.infinity;

    for (final CellPosition cell in cells) {
      final double distance =
          (cell.row - centerRow).abs() +
          (cell.column - centerColumn).abs();

      final bool comesFirst =
          cell.row < bestPosition.row ||
          (cell.row == bestPosition.row &&
              cell.column < bestPosition.column);

      if (distance < bestDistance ||
          (distance == bestDistance && comesFirst)) {
        bestDistance = distance;
        bestPosition = cell;
      }
    }

    return bestPosition;
  }

  /// Posiciones que desapareceran de forma normal.
  ///
  /// Si la combinacion genera un poder, conservamos
  /// una bolita para convertirla en especial.
  ///
  /// El motor podra ampliar estas posiciones
  /// cuando se activen otros poderes.
  Set<CellPosition> get cellsToClear {
    final Set<CellPosition> result =
        Set<CellPosition>.of(cells);

    if (createsSpecialBall) {
      result.remove(specialOrigin);
    }

    return Set<CellPosition>.unmodifiable(result);
  }

  // ==========================================================
  // COMPARACION DE COMBINACIONES
  // ==========================================================

  /// Comprueba si una posicion pertenece al grupo.
  bool contains(CellPosition position) {
    return cells.contains(position);
  }

  /// Comprueba si dos grupos comparten alguna bolita.
  bool overlaps(MatchGroup other) {
    return cells.any(other.cells.contains);
  }

  /// Devuelve las posiciones compartidas.
  Set<CellPosition> sharedCells(MatchGroup other) {
    return Set<CellPosition>.unmodifiable(
      cells.intersection(other.cells),
    );
  }

  /// Devuelve todas las posiciones de ambos grupos.
  ///
  /// No repite las posiciones compartidas.
  Set<CellPosition> unionCells(MatchGroup other) {
    return Set<CellPosition>.unmodifiable(
      cells.union(other.cells),
    );
  }

  /// Comprueba si ambos grupos tienen el mismo color.
  bool hasSameColor(MatchGroup other) {
    return color == other.color;
  }

  /// Crea una copia con un origen preferido.
  MatchGroup withPreferredOrigin(
    CellPosition position,
  ) {
    return MatchGroup(
      color: color,
      type: type,
      cells: cells,
      preferredOrigin: position,
    );
  }

  /// Representacion utilizada durante las pruebas.
  @override
  String toString() {
    return 'MatchGroup('
        'tipo: ${type.name}, '
        'color: ${color.name}, '
        'bolitas: $count, '
        'puntos: $totalPoints'
        ')';
  }
}

// ============================================================
// COMBINACIONES EN CADENA
// ============================================================

/// Representa una ronda de combinaciones.
///
/// Cuando las bolitas caigan por gravedad,
/// podran aparecer nuevos grupos automaticamente.
///
/// Cada nueva ronda aumentara el multiplicador
/// de puntos y mostrara una celebracion diferente.
class MatchCombo {
  /// Numero de ronda dentro de la cadena.
  final int chainIndex;

  /// Combinaciones encontradas en esta ronda.
  final List<MatchGroup> groups;

  MatchCombo({
    required this.chainIndex,
    required Iterable<MatchGroup> groups,
  }) : groups = List<MatchGroup>.unmodifiable(groups) {
    if (chainIndex < 1) {
      throw ArgumentError(
        'El numero de combo debe ser positivo.',
      );
    }
  }

  /// Comprueba si existen combinaciones.
  bool get hasMatches {
    return groups.isNotEmpty;
  }

  /// Cantidad de combinaciones encontradas.
  int get matchCount {
    return groups.length;
  }

  /// Multiplicador de puntos.
  ///
  /// Primera ronda: x1.
  /// Segunda ronda: x2.
  /// Tercera ronda: x3.
  ///
  /// Limitamos el multiplicador a x5 para
  /// mantener una puntuacion equilibrada.
  int get multiplier {
    if (chainIndex > 5) {
      return 5;
    }

    return chainIndex;
  }

  /// Todas las posiciones combinadas.
  ///
  /// Utilizamos un conjunto para impedir
  /// que una posicion se contabilice dos veces.
  Set<CellPosition> get matchedCells {
    final Set<CellPosition> result =
        <CellPosition>{};

    for (final MatchGroup group in groups) {
      result.addAll(group.cells);
    }

    return Set<CellPosition>.unmodifiable(result);
  }

  /// Cantidad de posiciones combinadas sin duplicados.
  int get totalMatchedBalls {
    return matchedCells.length;
  }

  /// Puntuacion basica de las posiciones combinadas.
  int get basePoints {
    return totalMatchedBalls * 10;
  }

  /// Bonificacion de las combinaciones.
  ///
  /// Los grupos superpuestos deberan resolverse
  /// previamente en el motor para no crear
  /// poderes incompatibles en la misma posicion.
  int get bonusPoints {
    int result = 0;

    for (final MatchGroup group in groups) {
      result += group.bonusPoints;
    }

    return result;
  }

  /// Puntuacion final de la ronda.
  int get totalPoints {
    return (basePoints + bonusPoints) *
        multiplier;
  }

  /// Mensaje infantil para celebrar los combos.
  String get celebrationMessage {
    switch (chainIndex) {
      case 1:
        return '¡Muy bien!';

      case 2:
        return '¡Genial!';

      case 3:
        return '¡Super combo!';

      case 4:
        return '¡Increible!';

      default:
        return '¡Magia de colores!';
    }
  }

  /// Emoji correspondiente a la celebracion.
  String get celebrationEmoji {
    switch (chainIndex) {
      case 1:
        return '✨';

      case 2:
        return '⭐';

      case 3:
        return '🌟';

      case 4:
        return '🎉';

      default:
        return '🌈';
    }
  }

  /// Indica si alguna combinacion genera un poder.
  bool get createsSpecialBalls {
    return groups.any(
      (MatchGroup group) =>
          group.createsSpecialBall,
    );
  }

  /// Cantidad de poderes especiales generados.
  int get specialBallCount {
    return groups.where(
      (MatchGroup group) =>
          group.createsSpecialBall,
    ).length;
  }

  @override
  String toString() {
    return 'MatchCombo('
        'cadena: $chainIndex, '
        'grupos: $matchCount, '
        'bolitas: $totalMatchedBalls, '
        'multiplicador: $multiplier, '
        'puntos: $totalPoints'
        ')';
  }
}
