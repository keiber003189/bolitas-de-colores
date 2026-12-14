import 'special_ball_type.dart';

/// Representa la posición de una bolita dentro del tablero.
///
/// Las filas y columnas comienzan desde cero.
///
/// Esta clase permite identificar las posiciones
/// durante los intercambios, explosiones y caídas.
class CellPosition {
  /// Número de fila.
  final int row;

  /// Número de columna.
  final int column;

  const CellPosition({
    required this.row,
    required this.column,
  });

  /// Comprueba si la posición está dentro del tablero.
  bool isInside({
    required int rows,
    required int columns,
  }) {
    return row >= 0 &&
        row < rows &&
        column >= 0 &&
        column < columns;
  }

  /// Calcula la distancia horizontal y vertical
  /// entre dos posiciones.
  int distanceTo(CellPosition other) {
    return (row - other.row).abs() +
        (column - other.column).abs();
  }

  /// Comprueba si dos bolitas son vecinas.
  ///
  /// Solo se permiten intercambios horizontales
  /// o verticales, nunca diagonales.
  bool isAdjacentTo(CellPosition other) {
    return distanceTo(other) == 1;
  }

  /// Devuelve la posición superior.
  CellPosition get above {
    return CellPosition(
      row: row - 1,
      column: column,
    );
  }

  /// Devuelve la posición inferior.
  CellPosition get below {
    return CellPosition(
      row: row + 1,
      column: column,
    );
  }

  /// Devuelve la posición izquierda.
  CellPosition get left {
    return CellPosition(
      row: row,
      column: column - 1,
    );
  }

  /// Devuelve la posición derecha.
  CellPosition get right {
    return CellPosition(
      row: row,
      column: column + 1,
    );
  }

  /// Devuelve las cuatro posiciones vecinas.
  List<CellPosition> get neighbors {
    return <CellPosition>[
      above,
      below,
      left,
      right,
    ];
  }

  /// Devuelve las posiciones vecinas que realmente
  /// existen dentro del tablero.
  List<CellPosition> validNeighbors({
    required int rows,
    required int columns,
  }) {
    return neighbors.where(
      (CellPosition position) {
        return position.isInside(
          rows: rows,
          columns: columns,
        );
      },
    ).toList();
  }

  /// Permite comparar posiciones.
  @override
  bool operator ==(Object other) {
    return other is CellPosition &&
        other.row == row &&
        other.column == column;
  }

  @override
  int get hashCode {
    return Object.hash(row, column);
  }

  @override
  String toString() {
    return 'CellPosition(fila: $row, columna: $column)';
  }
}

// ============================================================
// COLORES DE LAS BOLITAS
// ============================================================

/// Colores disponibles en el nuevo juego.
///
/// Se conservan los cinco colores originales
/// y sus símbolos de accesibilidad.
enum BallColor {
  red,
  blue,
  green,
  yellow,
  purple,
}

/// Propiedades de cada color.
extension BallColorDetails on BallColor {
  /// Nombre en español.
  String get label {
    switch (this) {
      case BallColor.red:
        return 'Roja';

      case BallColor.blue:
        return 'Azul';

      case BallColor.green:
        return 'Verde';

      case BallColor.yellow:
        return 'Amarilla';

      case BallColor.purple:
        return 'Morada';
    }
  }

  /// Símbolo que permite reconocer la bolita
  /// sin depender exclusivamente del color.
  String get symbol {
    switch (this) {
      case BallColor.red:
        return '★';

      case BallColor.blue:
        return '●';

      case BallColor.green:
        return '▲';

      case BallColor.yellow:
        return '■';

      case BallColor.purple:
        return '♥';
    }
  }

  /// Color principal en formato ARGB.
  int get mainColor {
    switch (this) {
      case BallColor.red:
        return 0xFFFF4D4D;

      case BallColor.blue:
        return 0xFF3D8BFF;

      case BallColor.green:
        return 0xFF2ECC71;

      case BallColor.yellow:
        return 0xFFFFD93D;

      case BallColor.purple:
        return 0xFFA55EEA;
    }
  }

  /// Color claro utilizado para el brillo superior.
  int get lightColor {
    switch (this) {
      case BallColor.red:
        return 0xFFFFB6B6;

      case BallColor.blue:
        return 0xFFB9DCFF;

      case BallColor.green:
        return 0xFFB1FFD2;

      case BallColor.yellow:
        return 0xFFFFF6BC;

      case BallColor.purple:
        return 0xFFE5C4FF;
    }
  }

  /// Color oscuro utilizado para crear profundidad.
  int get darkColor {
    switch (this) {
      case BallColor.red:
        return 0xFFBD2525;

      case BallColor.blue:
        return 0xFF1759BC;

      case BallColor.green:
        return 0xFF158B49;

      case BallColor.yellow:
        return 0xFFC89B0B;

      case BallColor.purple:
        return 0xFF7030B5;
    }
  }

  /// Identificador utilizado para guardar estadísticas.
  String get storageKey {
    return name;
  }

  /// Nombre utilizado por lectores de pantalla.
  String get accessibilityLabel {
    switch (this) {
      case BallColor.red:
        return 'Bolita roja con estrella';

      case BallColor.blue:
        return 'Bolita azul con círculo';

      case BallColor.green:
        return 'Bolita verde con triángulo';

      case BallColor.yellow:
        return 'Bolita amarilla con cuadrado';

      case BallColor.purple:
        return 'Bolita morada con corazón';
    }
  }
}

// ============================================================
// MODELO DE BOLITA
// ============================================================

/// Representa una bolita individual del Modo Explosión.
///
/// Cada bolita tiene una identidad permanente.
///
/// Cuando una bolita cambia de posición, conserva su ID.
/// Cuando desaparece y nace otra, la nueva recibe otro ID.
///
/// Esto permitirá realizar animaciones precisas
/// de intercambio, gravedad y explosión.
class BoardCell {
  /// Identificador único asignado por el motor.
  final int id;

  /// Color de la bolita.
  final BallColor color;

  /// Poder especial de la bolita.
  final SpecialBallType specialType;

  const BoardCell({
    required this.id,
    required this.color,
    this.specialType = SpecialBallType.normal,
  }) : assert(id >= 0);

  /// Comprueba si es una bolita especial.
  bool get isSpecial {
    return specialType.isSpecial;
  }

  /// Comprueba si es una bolita normal.
  bool get isNormal {
    return specialType == SpecialBallType.normal;
  }

  /// Comprueba si es una bolita arcoíris.
  bool get isRainbow {
    return specialType == SpecialBallType.rainbow;
  }

  /// Comprueba si contiene un rayo.
  bool get isRocket {
    return specialType.isRocket;
  }

  /// Comprueba si contiene un poder de área.
  bool get isAreaPower {
    return specialType.isAreaPower;
  }

  /// Comprueba si contiene una mariposa.
  bool get isButterfly {
    return specialType == SpecialBallType.butterfly;
  }

  /// Comprueba si contiene una estrella mágica.
  bool get isStar {
    return specialType == SpecialBallType.star;
  }

  /// Comprueba si contiene una bomba de colores.
  bool get isBomb {
    return specialType == SpecialBallType.bomb;
  }

  /// Símbolo que debe mostrarse en pantalla.
  String get symbol {
    if (isSpecial) {
      return specialType.symbol;
    }

    return color.symbol;
  }

  /// Nombre visible de la bolita.
  String get label {
    if (isSpecial) {
      return specialType.label;
    }

    return 'Bolita ${color.label.toLowerCase()}';
  }

  /// Descripción para lectores de pantalla.
  String get accessibilityLabel {
    if (isSpecial) {
      return '${specialType.label}, '
          'color ${color.label.toLowerCase()}';
    }

    return color.accessibilityLabel;
  }

  /// Color principal de la bolita.
  int get mainColor {
    return color.mainColor;
  }

  /// Color claro para el brillo.
  int get lightColor {
    return color.lightColor;
  }

  /// Color oscuro para la sombra.
  int get darkColor {
    return color.darkColor;
  }

  /// Color decorativo adicional del poder.
  int get accentColor {
    if (isSpecial) {
      return specialType.accentColor;
    }

    return color.mainColor;
  }

  /// Puntos básicos por eliminar una bolita.
  int get basePoints {
    return 10;
  }

  /// Puntos adicionales al activar un poder.
  int get bonusPoints {
    return specialType.bonusPoints;
  }

  /// Comprueba si dos bolitas tienen el mismo color.
  ///
  /// El arcoíris se activa mediante un intercambio
  /// especial. No debe actuar como comodín durante
  /// la detección normal de grupos.
  bool matchesColor(BoardCell other) {
    if (isRainbow || other.isRainbow) {
      return false;
    }

    return color == other.color;
  }

  /// Crea una copia de la bolita.
  ///
  /// Permite cambiar su color o su poder sin
  /// modificar directamente el objeto original.
  BoardCell copyWith({
    int? id,
    BallColor? color,
    SpecialBallType? specialType,
  }) {
    return BoardCell(
      id: id ?? this.id,
      color: color ?? this.color,
      specialType: specialType ?? this.specialType,
    );
  }

  /// Convierte una bolita normal en una bolita mágica.
  ///
  /// Conserva la identidad original para que la
  /// transformación pueda animarse correctamente.
  BoardCell upgradeTo(SpecialBallType type) {
    return copyWith(
      specialType: type,
    );
  }

  /// Devuelve la bolita a su estado normal.
  BoardCell removePower() {
    return copyWith(
      specialType: SpecialBallType.normal,
    );
  }

  /// Comprueba si dos objetos representan
  /// la misma identidad de bolita.
  bool hasSameIdentity(BoardCell other) {
    return id == other.id;
  }

  /// Compara todos los datos de dos bolitas.
  @override
  bool operator ==(Object other) {
    return other is BoardCell &&
        other.id == id &&
        other.color == color &&
        other.specialType == specialType;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      color,
      specialType,
    );
  }

  @override
  String toString() {
    return 'BoardCell('
        'id: $id, '
        'color: ${color.name}, '
        'poder: ${specialType.name}'
        ')';
  }
}
