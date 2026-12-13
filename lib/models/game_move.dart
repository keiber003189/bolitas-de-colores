/// Representa un movimiento circular de una fila.
///
/// Los pasos positivos desplazan las bolitas
/// hacia la derecha.
///
/// Los pasos negativos desplazan las bolitas
/// hacia la izquierda.
class GameMove {
  /// Número de fila, comenzando desde cero.
  final int row;

  /// Cantidad de posiciones desplazadas.
  final int steps;

  /// Crea un movimiento.
  const GameMove({
    required this.row,
    required this.steps,
  });

  /// Devuelve el movimiento contrario.
  ///
  /// Ejemplo:
  /// Mover dos posiciones a la derecha puede
  /// deshacerse moviendo dos posiciones a la izquierda.
  GameMove get inverse {
    return GameMove(
      row: row,
      steps: -steps,
    );
  }

  /// Indica si el movimiento va hacia la derecha.
  bool get isRight {
    return steps > 0;
  }

  /// Cantidad de posiciones sin signo negativo.
  int get distance {
    return steps.abs();
  }

  /// Nombre de la dirección.
  String get directionLabel {
    return isRight ? 'derecha' : 'izquierda';
  }

  /// Flecha correspondiente a la dirección.
  String get arrow {
    return isRight ? '▶' : '◀';
  }

  /// Mensaje utilizado por el sistema de pistas.
  String get hintMessage {
    final String positions =
        distance == 1 ? 'posición' : 'posiciones';

    return 'Mueve la fila ${row + 1} '
        '$distance $positions hacia la $directionLabel.';
  }

  /// Permite comparar dos movimientos.
  @override
  bool operator ==(Object other) {
    return other is GameMove &&
        other.row == row &&
        other.steps == steps;
  }

  /// Identificador utilizado en comparaciones.
  @override
  int get hashCode {
    return Object.hash(row, steps);
  }

  /// Representación del movimiento para las pruebas.
  @override
  String toString() {
    return 'GameMove(fila: $row, pasos: $steps)';
  }
}
