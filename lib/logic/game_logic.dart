import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../config/game_config.dart';
import '../models/difficulty.dart';
import '../models/game_move.dart';

/// Motor principal de Bolitas de Colores.
///
/// Esta clase controla las reglas del juego.
/// La interfaz gráfica se actualizará automáticamente
/// mediante ChangeNotifier.
class GameLogic extends ChangeNotifier {
  // Generador de números aleatorios.
  final Random _random;

  // Matriz actual del tablero.
  List<List<int>> _board = <List<int>>[];

  // Copia de la partida original para poder reiniciarla.
  List<List<int>> _initialBoard = <List<int>>[];

  // Historial de los movimientos usados para mezclar.
  final List<GameMove> _scrambleHistory = <GameMove>[];

  // Historial de los movimientos realizados por el jugador.
  final List<GameMove> _playerHistory = <GameMove>[];

  // Dificultad seleccionada.
  Difficulty _difficulty = Difficulty.normal;

  // Estado de victoria.
  bool _won = false;

  // Estado de disponibilidad del motor.
  bool _disposed = false;

  // Cronómetro.
  final Stopwatch _stopwatch = Stopwatch();

  // Temporizador para actualizar la interfaz.
  Timer? _timer;

  // Pista actualmente seleccionada.
  GameMove? _activeHint;

  // Columnas completadas en el último movimiento.
  Set<int> _newlyCompletedColumns = <int>{};

  /// Constructor.
  ///
  /// Permite utilizar un generador aleatorio controlado
  /// durante las pruebas automatizadas.
  GameLogic({
    Random? random,
    Difficulty difficulty = Difficulty.normal,
  }) : _random = random ?? Random() {
    newGame(difficulty: difficulty);
  }

  // ==========================================================
  // PROPIEDADES PÚBLICAS
  // ==========================================================

  /// Devuelve una copia protegida del tablero.
  ///
  /// La interfaz puede leer las bolitas, pero no modificarlas
  /// directamente.
  List<List<int>> get board {
    return List<List<int>>.unmodifiable(
      _board.map(
        (List<int> row) => List<int>.unmodifiable(row),
      ),
    );
  }

  /// Devuelve la combinación inicial de la partida.
  List<List<int>> get initialBoard {
    return List<List<int>>.unmodifiable(
      _initialBoard.map(
        (List<int> row) => List<int>.unmodifiable(row),
      ),
    );
  }

  /// Dificultad actual.
  Difficulty get difficulty => _difficulty;

  /// Cantidad de movimientos realizados.
  int get moves => _playerHistory.length;

  /// Indica si el jugador ha ganado.
  bool get won => _won;

  /// Indica si es posible deshacer un movimiento.
  bool get canUndo => _playerHistory.isNotEmpty;

  /// Tiempo transcurrido en segundos.
  int get elapsedSeconds => _stopwatch.elapsed.inSeconds;

  /// Pista actualmente visible.
  GameMove? get activeHint => _activeHint;

  /// Historial protegido de la mezcla original.
  List<GameMove> get scrambleHistory {
    return List<GameMove>.unmodifiable(_scrambleHistory);
  }

  /// Historial protegido del jugador.
  List<GameMove> get playerHistory {
    return List<GameMove>.unmodifiable(_playerHistory);
  }

  /// Columnas completadas recientemente.
  Set<int> get newlyCompletedColumns {
    return Set<int>.unmodifiable(_newlyCompletedColumns);
  }

  /// Devuelve todas las columnas actualmente completas.
  Set<int> get completedColumns {
    final Set<int> result = <int>{};

    for (
      int column = 0;
      column < GameConfig.columns;
      column++
    ) {
      if (isColumnComplete(column)) {
        result.add(column);
      }
    }

    return Set<int>.unmodifiable(result);
  }

  /// Tiempo formateado como minutos y segundos.
  ///
  /// Ejemplo: 02:35.
  String get formattedTime {
    final int minutes = elapsedSeconds ~/ 60;
    final int seconds = elapsedSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  // ==========================================================
  // GENERACIÓN DEL TABLERO
  // ==========================================================

  /// Crea un tablero completamente resuelto.
  ///
  /// Todas las filas comienzan con los mismos cinco colores
  /// en el mismo orden.
  List<List<int>> _createSolvedBoard() {
    return List<List<int>>.generate(
      GameConfig.rows,
      (int row) {
        return List<int>.generate(
          GameConfig.columns,
          (int column) => column,
        );
      },
    );
  }

  /// Crea una copia independiente de una matriz.
  ///
  /// Esto evita que los cambios en una partida también
  /// modifiquen accidentalmente su respaldo.
  List<List<int>> _copyBoard(List<List<int>> source) {
    return source
        .map((List<int> row) => List<int>.of(row))
        .toList();
  }

  /// Genera una nueva partida con solución garantizada.
  ///
  /// Nunca se mezclan los colores libremente.
  ///
  /// Partimos del tablero resuelto y aplicamos únicamente
  /// movimientos circulares reversibles.
  ///
  /// Al invertir esos movimientos podemos recuperar
  /// siempre el tablero resuelto.
  void newGame({Difficulty? difficulty}) {
    if (_disposed) {
      return;
    }

    _difficulty = difficulty ?? _difficulty;

    _stopTimer();

    _stopwatch
      ..stop()
      ..reset();

    _won = false;
    _activeHint = null;
    _newlyCompletedColumns = <int>{};
    _playerHistory.clear();

    // Repetimos la mezcla si el resultado queda resuelto.
    do {
      _board = _createSolvedBoard();
      _scrambleHistory.clear();

      final int minimum = _difficulty.minimumScrambles;
      final int maximum = _difficulty.maximumScrambles;

      final int scrambleCount =
          minimum + _random.nextInt(maximum - minimum + 1);

      for (int i = 0; i < scrambleCount; i++) {
        // Seleccionamos una fila aleatoria.
        final int row = _random.nextInt(GameConfig.rows);

        // Seleccionamos entre una y cuatro posiciones.
        final int distance =
            1 + _random.nextInt(GameConfig.columns - 1);

        // Elegimos la dirección aleatoriamente.
        final int direction = _random.nextBool() ? 1 : -1;

        final GameMove move = GameMove(
          row: row,
          steps: distance * direction,
        );

        // Aplicamos el movimiento circular.
        _rotateRow(
          _board,
          move.row,
          move.steps,
        );

        // Guardamos el movimiento para las pistas.
        _scrambleHistory.add(move);
      }
    } while (isSolved());

    // Guardamos una copia exacta de la combinación inicial.
    _initialBoard = _copyBoard(_board);

    notifyListeners();
  }

  // ==========================================================
  // MOVIMIENTOS CIRCULARES
  // ==========================================================

  /// Desplaza circularmente una fila.
  ///
  /// Positivo: derecha.
  /// Negativo: izquierda.
  ///
  /// Las bolitas que salen por un extremo reaparecen
  /// automáticamente por el extremo contrario.
  void _rotateRow(
    List<List<int>> matrix,
    int row,
    int steps,
  ) {
    // El número de columnas es una constante.
    // Se utiliza const para cumplir las reglas del analizador.
    const int size = GameConfig.columns;

    // Convertimos el desplazamiento a un valor válido
    // entre cero y cuatro.
    final int normalizedSteps = steps % size;

    if (normalizedSteps == 0) {
      return;
    }

    final List<int> originalRow =
        List<int>.of(matrix[row]);

    final List<int> rotatedRow =
        List<int>.filled(size, 0);

    for (int column = 0; column < size; column++) {
      final int destination =
          (column + normalizedSteps) % size;

      rotatedRow[destination] = originalRow[column];
    }

    matrix[row] = rotatedRow;
  }

  /// Aplica un movimiento realizado por el jugador.
  ///
  /// Aunque la fila se desplace varias posiciones,
  /// se contabiliza como un solo movimiento.
  ///
  /// Devuelve true si se realizó un movimiento válido.
  bool moveRow(int row, int steps) {
    if (_disposed || _won) {
      return false;
    }

    // Evitamos acceder a filas inexistentes.
    if (row < 0 || row >= GameConfig.rows) {
      return false;
    }

    // Una vuelta completa no modifica el tablero.
    final int distance = steps.abs() % GameConfig.columns;

    if (distance == 0) {
      return false;
    }

    final int effectiveSteps =
        steps < 0 ? -distance : distance;

    // Guardamos las columnas completas antes del movimiento.
    final Set<int> before = completedColumns;

    _startTimer();

    _rotateRow(
      _board,
      row,
      effectiveSteps,
    );

    // Registramos un único movimiento.
    _playerHistory.add(
      GameMove(
        row: row,
        steps: effectiveSteps,
      ),
    );

    // La pista anterior deja de estar visible.
    _activeHint = null;

    // Detectamos las columnas que se completaron ahora.
    _newlyCompletedColumns =
        completedColumns.difference(before);

    // Comprobamos si el jugador ha ganado.
    _checkVictory();

    notifyListeners();

    return true;
  }

  /// Desplaza una fila hacia la izquierda.
  bool moveLeft(int row) {
    return moveRow(row, -1);
  }

  /// Desplaza una fila hacia la derecha.
  bool moveRight(int row) {
    return moveRow(row, 1);
  }

  // ==========================================================
  // DETECCIÓN DE COLUMNAS Y VICTORIA
  // ==========================================================

  /// Comprueba si una columna tiene cinco colores iguales.
  bool isColumnComplete(int column) {
    if (column < 0 || column >= GameConfig.columns) {
      return false;
    }

    if (_board.length != GameConfig.rows) {
      return false;
    }

    final int expectedColor = _board[0][column];

    for (int row = 1; row < GameConfig.rows; row++) {
      if (_board[row][column] != expectedColor) {
        return false;
      }
    }

    return true;
  }

  /// Comprueba si todas las columnas están completas.
  ///
  /// El orden de los colores no importa.
  /// Lo importante es que cada columna sea uniforme.
  bool isSolved() {
    if (_board.length != GameConfig.rows) {
      return false;
    }

    for (
      int column = 0;
      column < GameConfig.columns;
      column++
    ) {
      if (!isColumnComplete(column)) {
        return false;
      }
    }

    return true;
  }

  /// Actualiza el estado de victoria.
  void _checkVictory() {
    if (isSolved()) {
      _won = true;
      _stopwatch.stop();
      _stopTimer();
      _activeHint = null;
    }
  }

  // ==========================================================
  // DESHACER
  // ==========================================================

  /// Deshace el último movimiento realizado por el jugador.
  bool undo() {
    if (_disposed || _playerHistory.isEmpty) {
      return false;
    }

    final Set<int> before = completedColumns;

    // Retiramos el último movimiento del historial.
    final GameMove previousMove =
        _playerHistory.removeLast();

    // Aplicamos exactamente el movimiento contrario.
    final GameMove inverseMove = previousMove.inverse;

    _rotateRow(
      _board,
      inverseMove.row,
      inverseMove.steps,
    );

    _won = false;
    _activeHint = null;

    _newlyCompletedColumns =
        completedColumns.difference(before);

    // Si se deshace después de ganar,
    // el cronómetro puede continuar.
    _startTimer();

    notifyListeners();

    return true;
  }

  // ==========================================================
  // REINICIAR PARTIDA
  // ==========================================================

  /// Recupera exactamente la combinación inicial.
  ///
  /// No genera una mezcla nueva.
  void restart() {
    if (_disposed) {
      return;
    }

    _stopTimer();

    _stopwatch
      ..stop()
      ..reset();

    _board = _copyBoard(_initialBoard);

    _playerHistory.clear();

    _activeHint = null;
    _newlyCompletedColumns = <int>{};
    _won = false;

    notifyListeners();
  }

  // ==========================================================
  // SISTEMA DE PISTAS
  // ==========================================================

  /// Construye una ruta de solución usando los historiales.
  ///
  /// Primero considera los movimientos originales
  /// de mezcla y luego los movimientos del jugador.
  ///
  /// Como los desplazamientos circulares de las filas
  /// son reversibles, podemos sumar los desplazamientos
  /// de cada fila y calcular su movimiento contrario.
  ///
  /// Esto evita recomendar pistas innecesarias que
  /// simplemente deshagan una decisión útil del jugador.
  GameMove? calculateHint() {
    if (_disposed || _won || isSolved()) {
      return null;
    }

    final List<int> offsets =
        List<int>.filled(GameConfig.rows, 0);

    final List<GameMove> history = <GameMove>[
      ..._scrambleHistory,
      ..._playerHistory,
    ];

    // Calculamos el desplazamiento acumulado de cada fila.
    for (final GameMove move in history) {
      offsets[move.row] =
          (offsets[move.row] + move.steps) %
              GameConfig.columns;
    }

    // Buscamos el desplazamiento que comparten
    // la mayor cantidad de filas.
    //
    // No es obligatorio volver al orden original:
    // cualquier orden uniforme de columnas es válido.
    final Map<int, int> frequencies = <int, int>{};

    for (final int offset in offsets) {
      frequencies[offset] =
          (frequencies[offset] ?? 0) + 1;
    }

    int targetOffset = offsets.first;
    int bestFrequency = 0;

    for (final MapEntry<int, int> entry
        in frequencies.entries) {
      if (entry.value > bestFrequency) {
        targetOffset = entry.key;
        bestFrequency = entry.value;
      }
    }

    // Buscamos una fila que todavía no coincida
    // con el desplazamiento elegido.
    for (
      int row = GameConfig.rows - 1;
      row >= 0;
      row--
    ) {
      int steps =
          (targetOffset - offsets[row]) %
              GameConfig.columns;

      // Elegimos la dirección más corta.
      if (steps > GameConfig.columns ~/ 2) {
        steps -= GameConfig.columns;
      }

      if (steps != 0) {
        return GameMove(
          row: row,
          steps: steps,
        );
      }
    }

    return null;
  }

  /// Muestra una pista sin mover las bolitas.
  GameMove? requestHint() {
    if (_disposed) {
      return null;
    }

    _activeHint = calculateHint();

    notifyListeners();

    return _activeHint;
  }

  /// Oculta la pista actual.
  void clearHint() {
    if (_disposed || _activeHint == null) {
      return;
    }

    _activeHint = null;

    notifyListeners();
  }

  // ==========================================================
  // CRONÓMETRO
  // ==========================================================

  /// Inicia el cronómetro con el primer movimiento válido.
  void _startTimer() {
    if (_disposed || _won) {
      return;
    }

    if (!_stopwatch.isRunning) {
      _stopwatch.start();
    }

    // Evitamos crear varios temporizadores a la vez.
    if (_timer?.isActive ?? false) {
      return;
    }

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (Timer timer) {
        if (!_disposed && !_won) {
          notifyListeners();
        }
      },
    );
  }

  /// Detiene el temporizador de actualización.
  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// Pausa el tiempo de la partida.
  ///
  /// Se utilizará cuando la aplicación pase a segundo plano.
  void pauseTimer() {
    if (_disposed) {
      return;
    }

    _stopwatch.stop();
    _stopTimer();

    notifyListeners();
  }

  /// Continúa una partida que ya había comenzado.
  void resumeTimer() {
    if (_disposed || _won || moves == 0) {
      return;
    }

    _startTimer();

    notifyListeners();
  }

  // ==========================================================
  // LIBERACIÓN DE RECURSOS
  // ==========================================================

  /// Libera todos los recursos cuando el juego se cierra.
  @override
  void dispose() {
    _disposed = true;

    _stopwatch.stop();
    _stopTimer();

    super.dispose();
  }
}
