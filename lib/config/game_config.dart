import 'package:flutter/material.dart';

/// Configuración central de Bolitas de Colores.
///
/// Aquí se guardan los valores que utilizaremos
/// en diferentes partes de la aplicación.
class GameConfig {
  // Impide crear instancias de esta clase.
  const GameConfig._();

  // Información general del juego.
  static const String appName = 'Bolitas de Colores';

  // Tamaño fijo del tablero.
  static const int rows = 5;
  static const int columns = 5;
  static const int colorCount = 5;

  // Colores principales de las bolitas.
  static const List<Color> ballColors = <Color>[
    Color(0xFFFF4D4D),
    Color(0xFF3D8BFF),
    Color(0xFF2ECC71),
    Color(0xFFFFD93D),
    Color(0xFFA55EEA),
  ];

  // Colores oscuros para dar profundidad a las bolitas.
  static const List<Color> ballDarkColors = <Color>[
    Color(0xFFBD2525),
    Color(0xFF1759BC),
    Color(0xFF158B49),
    Color(0xFFC89B0B),
    Color(0xFF7030B5),
  ];

  // Símbolos que permiten distinguir cada bolita
  // sin depender exclusivamente de su color.
  static const List<String> ballSymbols = <String>[
    '★',
    '●',
    '▲',
    '■',
    '♥',
  ];

  // Nombres utilizados por lectores de pantalla.
  static const List<String> ballNames = <String>[
    'Roja, estrella',
    'Azul, círculo',
    'Verde, triángulo',
    'Amarilla, cuadrado',
    'Morada, corazón',
  ];

  // Colores de la interfaz.
  static const Color backgroundTop = Color(0xFFBDE7FF);
  static const Color backgroundBottom = Color(0xFFE6D9FF);
  static const Color railColor = Color(0xFFEEF1F6);
  static const Color primaryColor = Color(0xFF6750C0);
  static const Color titleColor = Color(0xFF55439D);
  static const Color textColor = Color(0xFF343453);
  static const Color cardColor = Colors.white;

  // Medidas de diseño.
  static const double boardRadius = 28;
  static const double buttonRadius = 16;
  static const double minimumTouchSize = 48;
  static const double preferredBallSize = 48;
  static const double maximumBoardWidth = 580;
  static const double boardWidthFactor = 0.92;

  // Duración del desplazamiento de las bolitas.
  static const Duration moveDuration = Duration(
    milliseconds: 200,
  );

  // Duración del efecto de acierto.
  static const Duration columnPulseDuration = Duration(
    milliseconds: 650,
  );

  // Duración de la animación de una pista.
  static const Duration hintPulseDuration = Duration(
    milliseconds: 450,
  );

  // Tiempo total de la celebración.
  static const Duration confettiDuration = Duration(
    seconds: 5,
  );

  // Volumen predeterminado de los efectos sonoros.
  static const double soundVolume = 0.45;

  // Claves para almacenar las preferencias localmente.
  static const String soundPreferenceKey = 'sound_enabled';
  static const String timerPreferenceKey = 'timer_visible';
  static const String scorePreferencePrefix = 'best_score_';
}
