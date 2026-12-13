/// Dificultades disponibles.
///
/// Cada nivel conserva el tablero de 5 por 5.
/// Lo único que cambia es la cantidad de movimientos
/// circulares utilizados para mezclarlo.
enum Difficulty {
  easy,
  normal,
  hard,
}

/// Añade información y propiedades a cada dificultad.
extension DifficultyDetails on Difficulty {
  /// Nombre que verá el jugador.
  String get label {
    switch (this) {
      case Difficulty.easy:
        return 'Fácil';

      case Difficulty.normal:
        return 'Normal';

      case Difficulty.hard:
        return 'Difícil';
    }
  }

  /// Emoji decorativo del nivel.
  String get emoji {
    switch (this) {
      case Difficulty.easy:
        return '🌱';

      case Difficulty.normal:
        return '⭐';

      case Difficulty.hard:
        return '🚀';
    }
  }

  /// Identificador permanente para guardar los récords.
  String get storageKey {
    switch (this) {
      case Difficulty.easy:
        return 'easy';

      case Difficulty.normal:
        return 'normal';

      case Difficulty.hard:
        return 'hard';
    }
  }

  /// Cantidad mínima de movimientos de mezcla.
  int get minimumScrambles {
    switch (this) {
      case Difficulty.easy:
        return 3;

      case Difficulty.normal:
        return 8;

      case Difficulty.hard:
        return 15;
    }
  }

  /// Cantidad máxima de movimientos de mezcla.
  int get maximumScrambles {
    switch (this) {
      case Difficulty.easy:
        return 4;

      case Difficulty.normal:
        return 12;

      case Difficulty.hard:
        return 25;
    }
  }

  /// Descripción amigable de la dificultad.
  String get description {
    switch (this) {
      case Difficulty.easy:
        return '¡Ideal para comenzar!';

      case Difficulty.normal:
        return '¡Un reto divertido!';

      case Difficulty.hard:
        return '¡Para grandes campeones!';
    }
  }
}
