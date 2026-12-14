/// Tipos de bolitas disponibles en el Modo Explosión.
///
/// Cada tipo especial tendrá su propio poder,
/// animación, sonido y apariencia visual.
///
/// Este archivo solo define sus características.
/// El motor Match-3 será responsable de activar
/// los poderes y calcular las explosiones.
enum SpecialBallType {
  // Bolita normal, sin poderes especiales.
  normal,

  // Estrella mágica.
  star,

  // Rayo que elimina una fila completa.
  horizontalRocket,

  // Rayo que elimina una columna completa.
  verticalRocket,

  // Bolita arcoíris que elimina un color.
  rainbow,

  // Bomba mágica que elimina una zona amplia.
  bomb,

  // Mariposa que busca una bolita objetivo.
  butterfly,
}

/// Características de cada tipo de bolita.
///
/// Las propiedades de esta extensión se utilizarán
/// en el tablero, los tutoriales, los sonidos
/// y el sistema de puntuación.
extension SpecialBallDetails on SpecialBallType {
  /// Nombre visible para el jugador.
  String get label {
    switch (this) {
      case SpecialBallType.normal:
        return 'Bolita';

      case SpecialBallType.star:
        return 'Estrella mágica';

      case SpecialBallType.horizontalRocket:
        return 'Rayo horizontal';

      case SpecialBallType.verticalRocket:
        return 'Rayo vertical';

      case SpecialBallType.rainbow:
        return 'Arcoíris mágico';

      case SpecialBallType.bomb:
        return 'Bomba de colores';

      case SpecialBallType.butterfly:
        return 'Mariposa mágica';
    }
  }

  /// Identificador permanente de cada tipo.
  ///
  /// Se utilizará posteriormente para guardar
  /// el progreso y las estadísticas del jugador.
  String get storageKey {
    switch (this) {
      case SpecialBallType.normal:
        return 'normal';

      case SpecialBallType.star:
        return 'star';

      case SpecialBallType.horizontalRocket:
        return 'horizontal_rocket';

      case SpecialBallType.verticalRocket:
        return 'vertical_rocket';

      case SpecialBallType.rainbow:
        return 'rainbow';

      case SpecialBallType.bomb:
        return 'bomb';

      case SpecialBallType.butterfly:
        return 'butterfly';
    }
  }

  /// Símbolo visual de cada poder.
  ///
  /// No necesitamos descargar imágenes externas.
  /// Más adelante podremos dibujar estos poderes
  /// mediante CustomPainter.
  String get symbol {
    switch (this) {
      case SpecialBallType.normal:
        return '';

      case SpecialBallType.star:
        return '★';

      case SpecialBallType.horizontalRocket:
        return '↔';

      case SpecialBallType.verticalRocket:
        return '↕';

      case SpecialBallType.rainbow:
        return '🌈';

      case SpecialBallType.bomb:
        return '✹';

      case SpecialBallType.butterfly:
        return '🦋';
    }
  }

  /// Mensaje infantil que explica cada poder.
  String get description {
    switch (this) {
      case SpecialBallType.normal:
        return '¡Junta tres bolitas del mismo color!';

      case SpecialBallType.star:
        return '¡Una estrella llena de magia! '
            'Hace estallar las bolitas cercanas.';

      case SpecialBallType.horizontalRocket:
        return '¡Un rayo mágico que limpia toda una fila!';

      case SpecialBallType.verticalRocket:
        return '¡Un rayo mágico que limpia toda una columna!';

      case SpecialBallType.rainbow:
        return '¡Un arcoíris que hace desaparecer '
            'las bolitas de un mismo color!';

      case SpecialBallType.bomb:
        return '¡Una gran explosión de colores y estrellas!';

      case SpecialBallType.butterfly:
        return '¡Una mariposa que vuela '
            'para ayudarte a completar tu objetivo!';
    }
  }

  /// Comprueba si la bolita tiene un poder especial.
  bool get isSpecial {
    return this != SpecialBallType.normal;
  }

  /// Comprueba si la bolita es un rayo.
  bool get isRocket {
    return this == SpecialBallType.horizontalRocket ||
        this == SpecialBallType.verticalRocket;
  }

  /// Indica si el poder afecta a una zona cercana.
  bool get isAreaPower {
    return this == SpecialBallType.star ||
        this == SpecialBallType.bomb;
  }

  /// Indica si la bolita puede activarse
  /// mediante un intercambio con cualquier color.
  bool get acceptsAnyColor {
    return this == SpecialBallType.rainbow;
  }

  /// Puntos adicionales por activar el poder.
  ///
  /// Estos puntos se sumarán a los puntos obtenidos
  /// por las bolitas eliminadas.
  int get bonusPoints {
    switch (this) {
      case SpecialBallType.normal:
        return 0;

      case SpecialBallType.star:
        return 40;

      case SpecialBallType.horizontalRocket:
        return 60;

      case SpecialBallType.verticalRocket:
        return 60;

      case SpecialBallType.rainbow:
        return 150;

      case SpecialBallType.bomb:
        return 100;

      case SpecialBallType.butterfly:
        return 80;
    }
  }

  /// Radio del área de explosión.
  ///
  /// Un radio de 1 corresponde a una zona de 3x3.
  /// Un radio de 2 corresponde a una zona de 5x5.
  ///
  /// Los demás poderes utilizan reglas diferentes.
  int get explosionRadius {
    switch (this) {
      case SpecialBallType.star:
        return 1;

      case SpecialBallType.bomb:
        return 2;

      case SpecialBallType.normal:
      case SpecialBallType.horizontalRocket:
      case SpecialBallType.verticalRocket:
      case SpecialBallType.rainbow:
      case SpecialBallType.butterfly:
        return 0;
    }
  }

  /// Color decorativo principal del poder.
  ///
  /// Guardamos los colores como enteros ARGB
  /// para que este modelo no dependa de Flutter.
  int get accentColor {
    switch (this) {
      case SpecialBallType.normal:
        return 0xFFFFFFFF;

      case SpecialBallType.star:
        return 0xFFFFD93D;

      case SpecialBallType.horizontalRocket:
        return 0xFF3D8BFF;

      case SpecialBallType.verticalRocket:
        return 0xFF2ECC71;

      case SpecialBallType.rainbow:
        return 0xFFFF80C8;

      case SpecialBallType.bomb:
        return 0xFFA55EEA;

      case SpecialBallType.butterfly:
        return 0xFFFF91B9;
    }
  }

  /// Cantidad de partículas visuales recomendadas
  /// cuando se activa el poder.
  int get particleCount {
    switch (this) {
      case SpecialBallType.normal:
        return 8;

      case SpecialBallType.star:
        return 18;

      case SpecialBallType.horizontalRocket:
        return 24;

      case SpecialBallType.verticalRocket:
        return 24;

      case SpecialBallType.rainbow:
        return 40;

      case SpecialBallType.bomb:
        return 32;

      case SpecialBallType.butterfly:
        return 20;
    }
  }
}
