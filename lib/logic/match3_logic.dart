import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/board_cell.dart';
import '../models/match_group.dart';
import '../models/special_ball_type.dart';
import '../models/swap_result.dart';

/// Motor principal del Modo Explosion.
///
/// Controla las combinaciones, intercambios, poderes,
/// explosiones, gravedad, puntuacion y objetivos.
///
/// La interfaz grafica utilizara los resultados de
/// cada jugada para reproducir sus animaciones.
class Match3Logic extends ChangeNotifier {
  // ==========================================================
  // CONFIGURACION
  // ==========================================================

  static const int rows = 6;
  static const int columns = 6;

  // Limites de seguridad para evitar ciclos infinitos.
  static const int maximumGenerationAttempts = 100;
  static const int maximumCascades = 30;

  final Random _random;

  /// Objetivo de puntos. Null significa sin objetivo.
  final int? targetScore;

  /// Cantidad de bolitas que deben eliminarse por color.
  final Map<BallColor, int> colorTargets;

  // ==========================================================
  // ESTADO DEL JUEGO
  // ==========================================================

  List<List<BoardCell?>> _board =
      <List<BoardCell?>>[];

  final Map<BallColor, int> _removedByColor =
      <BallColor, int>{};

  int _nextId = 0;
  int _score = 0;
  int _moves = 0;
  int _bestCombo = 0;
  int _totalRemoved = 0;
  int _totalCreatedPowers = 0;
  int _totalActivatedPowers = 0;
  int _revision = 0;

  bool _busy = false;
  bool _inputLocked = false;
  bool _levelCompleted = false;
  bool _disposed = false;

  SwapResult? _lastResult;
  BallSwap? _activeHint;

  /// Permite crear partidas normales o partidas de prueba
  /// con un tablero previamente definido.
  Match3Logic({
    Random? random,
    this.targetScore,
    Map<BallColor, int> colorTargets =
        const <BallColor, int>{},
    List<List<BoardCell>>? initialBoard,
  })  : _random = random ?? Random(),
        colorTargets =
            Map<BallColor, int>.unmodifiable(colorTargets) {
    final int? scoreGoal = targetScore;

    if (scoreGoal != null && scoreGoal <= 0) {
      throw ArgumentError(
        'El objetivo de puntos debe ser positivo.',
      );
    }

    for (final int target in this.colorTargets.values) {
      if (target <= 0) {
        throw ArgumentError(
          'Los objetivos de colores deben ser positivos.',
        );
      }
    }

    if (initialBoard == null) {
      newGame();
    } else {
      _loadInitialBoard(initialBoard);
    }
  }

  // ==========================================================
  // PROPIEDADES PUBLICAS
  // ==========================================================

  /// Copia protegida del tablero.
  List<List<BoardCell?>> get board {
    return List<List<BoardCell?>>.unmodifiable(
      _board.map(
        (List<BoardCell?> row) =>
            List<BoardCell?>.unmodifiable(row),
      ),
    );
  }

  int get score => _score;

  int get moves => _moves;

  int get bestCombo => _bestCombo;

  int get totalRemoved => _totalRemoved;

  int get totalCreatedPowers => _totalCreatedPowers;

  int get totalActivatedPowers => _totalActivatedPowers;

  int get revision => _revision;

  bool get isBusy => _busy || _inputLocked;

  bool get levelCompleted => _levelCompleted;

  bool get canPlay {
    return !_disposed &&
        !isBusy &&
        !_levelCompleted;
  }

  SwapResult? get lastResult => _lastResult;

  BallSwap? get activeHint => _activeHint;

  bool get isFreeMode {
    return targetScore == null &&
        colorTargets.isEmpty;
  }

  Map<BallColor, int> get removedByColor {
    return Map<BallColor, int>.unmodifiable(
      _removedByColor,
    );
  }

  /// Cantidad de bolitas especiales presentes.
  int get specialBallCount {
    int count = 0;

    for (final List<BoardCell?> row in _board) {
      for (final BoardCell? ball in row) {
        if (ball != null && ball.isSpecial) {
          count++;
        }
      }
    }

    return count;
  }

  /// Cantidad de posiciones ocupadas.
  int get occupiedCells {
    int count = 0;

    for (final List<BoardCell?> row in _board) {
      for (final BoardCell? ball in row) {
        if (ball != null) {
          count++;
        }
      }
    }

    return count;
  }

  /// Cantidad de bolitas eliminadas de un color.
  int removedCountFor(BallColor color) {
    return _removedByColor[color] ?? 0;
  }

  /// Cantidad restante para completar un objetivo.
  int remainingFor(BallColor color) {
    final int target = colorTargets[color] ?? 0;

    return max(
      0,
      target - removedCountFor(color),
    );
  }

  /// Progreso del objetivo de puntos.
  double get scoreProgress {
    final int? target = targetScore;

    if (target == null) {
      return 0;
    }

    return (_score / target)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  /// Progreso de un objetivo de color.
  double colorProgress(BallColor color) {
    final int target = colorTargets[color] ?? 0;

    if (target == 0) {
      return 0;
    }

    return (removedCountFor(color) / target)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  // ==========================================================
  // ACCESO A LAS POSICIONES
  // ==========================================================

  bool isInside(CellPosition position) {
    return position.isInside(
      rows: rows,
      columns: columns,
    );
  }

  BoardCell? cellAt(CellPosition position) {
    if (!isInside(position)) {
      return null;
    }

    return _board[position.row][position.column];
  }

  void _setCell(
    CellPosition position,
    BoardCell? ball,
  ) {
    _board[position.row][position.column] = ball;
  }

  Iterable<CellPosition> get _allPositions sync* {
    for (int row = 0; row < rows; row++) {
      for (int column = 0; column < columns; column++) {
        yield CellPosition(
          row: row,
          column: column,
        );
      }
    }
  }

  /// Crea una matriz vacia de seis por seis.
  List<List<BoardCell?>> _emptyBoard() {
    return List<List<BoardCell?>>.generate(
      rows,
      (int row) =>
          List<BoardCell?>.filled(columns, null),
    );
  }

  /// Crea una bolita con una identidad irrepetible.
  BoardCell _createBall({
    BallColor? color,
  }) {
    return BoardCell(
      id: _nextId++,
      color: color ??
          BallColor.values[
            _random.nextInt(BallColor.values.length)
          ],
    );
  }

  // ==========================================================
  // NUEVAS PARTIDAS
  // ==========================================================

  /// Reinicia todas las estadisticas de la partida.
  void _resetStatistics() {
    _score = 0;
    _moves = 0;
    _bestCombo = 0;
    _totalRemoved = 0;
    _totalCreatedPowers = 0;
    _totalActivatedPowers = 0;

    _removedByColor.clear();

    _levelCompleted = false;
    _activeHint = null;
    _lastResult = null;
  }

  /// Genera una partida nueva.
  void newGame() {
    if (_disposed || isBusy) {
      return;
    }

    _resetStatistics();

    _generatePlayableBoard();

    _revision++;

    notifyListeners();
  }

  /// Carga un tablero especifico para pruebas.
  ///
  /// Se comprueba que todas las identidades sean unicas
  /// y que el tablero no tenga combinaciones iniciales.
  void _loadInitialBoard(
    List<List<BoardCell>> source,
  ) {
    if (source.length != rows) {
      throw ArgumentError(
        'El tablero debe tener seis filas.',
      );
    }

    final Set<int> ids = <int>{};

    for (final List<BoardCell> row in source) {
      if (row.length != columns) {
        throw ArgumentError(
          'Cada fila debe tener seis bolitas.',
        );
      }

      for (final BoardCell ball in row) {
        if (ball.id < 0 || !ids.add(ball.id)) {
          throw ArgumentError(
            'Las identidades deben ser unicas.',
          );
        }

        _nextId = max(_nextId, ball.id + 1);
      }
    }

    _board = source.map(
      (List<BoardCell> row) =>
          List<BoardCell?>.of(row),
    ).toList();

    if (_findMatches().isNotEmpty) {
      throw ArgumentError(
        'El tablero inicial contiene combinaciones.',
      );
    }

    if (_findPlayableSwap() == null) {
      throw ArgumentError(
        'El tablero inicial no tiene jugadas posibles.',
      );
    }

    _revision++;
  }

  // ==========================================================
  // GENERACION DE TABLEROS VALIDOS
  // ==========================================================

  /// Comprueba si colocar un color provocaria
  /// una combinacion inicial.
  ///
  /// Revisamos:
  /// - Tres colores horizontales.
  /// - Tres colores verticales.
  /// - Cuadrados de dos por dos.
  bool _wouldCreateInitialMatch(
    int row,
    int column,
    BallColor color,
  ) {
    if (column >= 2 &&
        _board[row][column - 1]?.color == color &&
        _board[row][column - 2]?.color == color) {
      return true;
    }

    if (row >= 2 &&
        _board[row - 1][column]?.color == color &&
        _board[row - 2][column]?.color == color) {
      return true;
    }

    if (row >= 1 &&
        column >= 1 &&
        _board[row - 1][column]?.color == color &&
        _board[row][column - 1]?.color == color &&
        _board[row - 1][column - 1]?.color == color) {
      return true;
    }

    return false;
  }

  /// Genera un tablero aleatorio sin combinaciones
  /// automaticas al comenzar.
  void _generateRandomBoard() {
    _board = _emptyBoard();

    for (int row = 0; row < rows; row++) {
      for (int column = 0; column < columns; column++) {
        final List<BallColor> allowedColors =
            BallColor.values.where(
          (BallColor color) {
            return !_wouldCreateInitialMatch(
              row,
              column,
              color,
            );
          },
        ).toList();

        final BallColor color = allowedColors[
          _random.nextInt(allowedColors.length)
        ];

        _board[row][column] = _createBall(
          color: color,
        );
      }
    }
  }

  /// Genera un tablero de respaldo con una jugada
  /// conocida y sin combinaciones iniciales.
  ///
  /// Este patron evita depender indefinidamente
  /// de resultados aleatorios.
  void _generateFallbackBoard() {
    final List<BallColor> palette =
        List<BallColor>.of(BallColor.values);

    palette.shuffle(_random);

    _board = _emptyBoard();

    for (int row = 0; row < rows; row++) {
      for (int column = 0; column < columns; column++) {
        int colorIndex =
            (row + column * 2) % palette.length;

        // Creamos dos bolitas iguales junto a una
        // tercera que puede llegar mediante intercambio.
        if (row == 0 && column == 1) {
          colorIndex = 0;
        }

        _board[row][column] = _createBall(
          color: palette[colorIndex],
        );
      }
    }
  }

  /// Garantiza que el tablero inicial no tenga grupos
  /// resueltos y que exista al menos una jugada.
  void _generatePlayableBoard() {
    for (
      int attempt = 0;
      attempt < maximumGenerationAttempts;
      attempt++
    ) {
      _generateRandomBoard();

      if (_findMatches().isEmpty &&
          _findPlayableSwap() != null) {
        return;
      }
    }

    // Respaldo determinista.
    _generateFallbackBoard();

    assert(_findMatches().isEmpty);
    assert(_findPlayableSwap() != null);
  }

  // ==========================================================
  // DETECCION DE COLORES
  // ==========================================================

  /// Comprueba si dos posiciones tienen colores iguales.
  ///
  /// El arcoiris no participa en las combinaciones
  /// normales de colores.
  bool _sameColor(
    CellPosition first,
    CellPosition second,
  ) {
    final BoardCell? firstBall = cellAt(first);
    final BoardCell? secondBall = cellAt(second);

    if (firstBall == null || secondBall == null) {
      return false;
    }

    return firstBall.matchesColor(secondBall);
  }

  // ==========================================================
  // COMBINACIONES HORIZONTALES
  // ==========================================================

  List<MatchGroup> _findHorizontalMatches() {
    final List<MatchGroup> groups =
        <MatchGroup>[];

    for (int row = 0; row < rows; row++) {
      int start = 0;

      while (start < columns) {
        final CellPosition origin = CellPosition(
          row: row,
          column: start,
        );

        final BoardCell? ball = cellAt(origin);

        if (ball == null || ball.isRainbow) {
          start++;
          continue;
        }

        int end = start + 1;

        while (end < columns &&
            _sameColor(
              origin,
              CellPosition(
                row: row,
                column: end,
              ),
            )) {
          end++;
        }

        final int length = end - start;

        if (length >= 3) {
          MatchType type = MatchType.three;

          if (length >= 5) {
            type = MatchType.fiveOrMore;
          } else if (length == 4) {
            type = MatchType.horizontalFour;
          }

          final Set<CellPosition> cells =
              <CellPosition>{};

          for (
            int column = start;
            column < end;
            column++
          ) {
            cells.add(
              CellPosition(
                row: row,
                column: column,
              ),
            );
          }

          groups.add(
            MatchGroup(
              color: ball.color,
              type: type,
              cells: cells,
            ),
          );
        }

        start = end;
      }
    }

    return groups;
  }

  // ==========================================================
  // COMBINACIONES VERTICALES
  // ==========================================================

  List<MatchGroup> _findVerticalMatches() {
    final List<MatchGroup> groups =
        <MatchGroup>[];

    for (int column = 0; column < columns; column++) {
      int start = 0;

      while (start < rows) {
        final CellPosition origin = CellPosition(
          row: start,
          column: column,
        );

        final BoardCell? ball = cellAt(origin);

        if (ball == null || ball.isRainbow) {
          start++;
          continue;
        }

        int end = start + 1;

        while (end < rows &&
            _sameColor(
              origin,
              CellPosition(
                row: end,
                column: column,
              ),
            )) {
          end++;
        }

        final int length = end - start;

        if (length >= 3) {
          MatchType type = MatchType.three;

          if (length >= 5) {
            type = MatchType.fiveOrMore;
          } else if (length == 4) {
            type = MatchType.verticalFour;
          }

          final Set<CellPosition> cells =
              <CellPosition>{};

          for (int row = start; row < end; row++) {
            cells.add(
              CellPosition(
                row: row,
                column: column,
              ),
            );
          }

          groups.add(
            MatchGroup(
              color: ball.color,
              type: type,
              cells: cells,
            ),
          );
        }

        start = end;
      }
    }

    return groups;
  }

  // ==========================================================
  // CUADRADOS MAGICOS
  // ==========================================================

  /// Detecta cuadrados de cuatro bolitas iguales.
  ///
  /// Estos cuadrados generaran mariposas magicas.
  List<MatchGroup> _findSquareMatches() {
    final List<MatchGroup> groups =
        <MatchGroup>[];

    for (int row = 0; row < rows - 1; row++) {
      for (
        int column = 0;
        column < columns - 1;
        column++
      ) {
        final CellPosition topLeft = CellPosition(
          row: row,
          column: column,
        );

        final BoardCell? ball = cellAt(topLeft);

        if (ball == null || ball.isRainbow) {
          continue;
        }

        final CellPosition topRight = CellPosition(
          row: row,
          column: column + 1,
        );

        final CellPosition bottomLeft = CellPosition(
          row: row + 1,
          column: column,
        );

        final CellPosition bottomRight = CellPosition(
          row: row + 1,
          column: column + 1,
        );

        if (_sameColor(topLeft, topRight) &&
            _sameColor(topLeft, bottomLeft) &&
            _sameColor(topLeft, bottomRight)) {
          groups.add(
            MatchGroup(
              color: ball.color,
              type: MatchType.square,
              cells: <CellPosition>{
                topLeft,
                topRight,
                bottomLeft,
                bottomRight,
              },
            ),
          );
        }
      }
    }

    return groups;
  }

  // ==========================================================
  // COMBINACIONES EN L, T Y CRUZ
  // ==========================================================

  List<MatchGroup> _findIntersectingMatches(
    List<MatchGroup> horizontal,
    List<MatchGroup> vertical,
  ) {
    final List<MatchGroup> groups =
        <MatchGroup>[];

    for (final MatchGroup h in horizontal) {
      for (final MatchGroup v in vertical) {
        if (h.color != v.color || !h.overlaps(v)) {
          continue;
        }

        final Set<CellPosition> intersection =
            h.sharedCells(v);

        final CellPosition center =
            intersection.first;

        final bool horizontalEnd =
            center.column == h.leftColumn ||
            center.column == h.rightColumn;

        final bool verticalEnd =
            center.row == v.topRow ||
            center.row == v.bottomRow;

        MatchType type;

        if (horizontalEnd && verticalEnd) {
          type = MatchType.lShape;
        } else if (horizontalEnd || verticalEnd) {
          type = MatchType.tShape;
        } else {
          type = MatchType.cross;
        }

        groups.add(
          MatchGroup(
            color: h.color,
            type: type,
            cells: h.unionCells(v),
            preferredOrigin: center,
          ),
        );
      }
    }

    return groups;
  }

  // ==========================================================
  // UNION DE COMBINACIONES SUPERPUESTAS
  // ==========================================================

  /// Evita que una misma bolita se elimine dos veces.
  ///
  /// Los grupos conectados se unen y conservan
  /// el poder de mayor prioridad.
  List<MatchGroup> _mergeOverlappingGroups(
    List<MatchGroup> source,
  ) {
    final List<MatchGroup> pending =
        List<MatchGroup>.of(source);

    pending.sort(
      (MatchGroup a, MatchGroup b) =>
          b.priority.compareTo(a.priority),
    );

    final List<MatchGroup> result =
        <MatchGroup>[];

    while (pending.isNotEmpty) {
      final MatchGroup first =
          pending.removeAt(0);

      final Set<CellPosition> mergedCells =
          Set<CellPosition>.of(first.cells);

      MatchType bestType = first.type;

      CellPosition? preferred =
          first.preferredOrigin;

      bool changed = true;

      while (changed) {
        changed = false;

        for (int i = pending.length - 1; i >= 0; i--) {
          final MatchGroup candidate = pending[i];

          if (candidate.color != first.color) {
            continue;
          }

          final bool overlaps = candidate.cells.any(
            mergedCells.contains,
          );

          if (!overlaps) {
            continue;
          }

          mergedCells.addAll(candidate.cells);

          if (candidate.priority > bestType.priority) {
            bestType = candidate.type;
            preferred = candidate.preferredOrigin;
          }

          pending.removeAt(i);

          changed = true;
        }
      }

      result.add(
        MatchGroup(
          color: first.color,
          type: bestType,
          cells: mergedCells,
          preferredOrigin: preferred,
        ),
      );
    }

    return result;
  }

  /// Detecta todas las combinaciones del tablero.
  List<MatchGroup> _findMatches() {
    final List<MatchGroup> horizontal =
        _findHorizontalMatches();

    final List<MatchGroup> vertical =
        _findVerticalMatches();

    final List<MatchGroup> squares =
        _findSquareMatches();

    final List<MatchGroup> intersections =
        _findIntersectingMatches(
      horizontal,
      vertical,
    );

    return _mergeOverlappingGroups(
      <MatchGroup>[
        ...horizontal,
        ...vertical,
        ...squares,
        ...intersections,
      ],
    );
  }

  /// Permite consultar las combinaciones existentes.
  List<MatchGroup> findMatches() {
    return List<MatchGroup>.unmodifiable(
      _findMatches(),
    );
  }

  // ==========================================================
  // INTERCAMBIO DE BOLITAS
  // ==========================================================

  /// Intercambia dos posiciones sin modificar puntos.
  void _swapCells(
    CellPosition first,
    CellPosition second,
  ) {
    final BoardCell? firstBall = cellAt(first);
    final BoardCell? secondBall = cellAt(second);

    _setCell(first, secondBall);
    _setCell(second, firstBall);
  }

  /// Comprueba si el intercambio puede generar
  /// una combinacion o activar un poder.
  bool _isPlayableSwap(BallSwap swap) {
    if (!swap.isInside(
          rows: rows,
          columns: columns,
        ) ||
        !swap.isAdjacent) {
      return false;
    }

    final BoardCell? first = cellAt(swap.from);
    final BoardCell? second = cellAt(swap.to);

    if (first == null || second == null) {
      return false;
    }

    // Los poderes pueden activarse mediante
    // un intercambio con cualquier bolita vecina.
    if (first.isSpecial || second.isSpecial) {
      return true;
    }

    // Intercambiar dos colores iguales no produce
    // cambios utiles en un tablero estable.
    if (first.color == second.color) {
      return false;
    }

    _swapCells(swap.from, swap.to);

    try {
      final List<MatchGroup> matches =
          _findMatches();

      return matches.any(
        (MatchGroup group) =>
            group.contains(swap.from) ||
            group.contains(swap.to),
      );
    } finally {
      // Siempre restauramos el tablero original.
      _swapCells(swap.from, swap.to);
    }
  }

  // ==========================================================
  // SISTEMA DE PISTAS
  // ==========================================================

  /// Busca una jugada posible.
  ///
  /// Solo revisamos derecha y abajo porque
  /// el intercambio inverso es equivalente.
  BallSwap? _findPlayableSwap() {
    for (final CellPosition position in _allPositions) {
      final List<CellPosition> neighbors =
          <CellPosition>[
        position.right,
        position.below,
      ];

      for (final CellPosition neighbor in neighbors) {
        if (!isInside(neighbor)) {
          continue;
        }

        final BallSwap swap = BallSwap(
          from: position,
          to: neighbor,
        );

        if (_isPlayableSwap(swap)) {
          return swap;
        }
      }
    }

    return null;
  }

  /// Comprueba si existe alguna jugada disponible.
  bool get hasPossibleMoves {
    return _findPlayableSwap() != null;
  }

  /// Calcula una pista sin modificar el tablero.
  BallSwap? calculateHint() {
    if (_disposed || isBusy || _levelCompleted) {
      return null;
    }

    return _findPlayableSwap();
  }

  /// Activa una pista visual.
  BallSwap? requestHint() {
    if (_disposed || isBusy || _levelCompleted) {
      return null;
    }

    _activeHint = calculateHint();

    notifyListeners();

    return _activeHint;
  }

  /// Oculta la pista.
  void clearHint() {
    if (_disposed || _activeHint == null) {
      return;
    }

    _activeHint = null;

    notifyListeners();
  }

  // ==========================================================
  // BLOQUEO DURANTE LAS ANIMACIONES
  // ==========================================================

  /// La interfaz bloqueara el tablero mientras reproduce
  /// explosiones, transformaciones y caidas.
  ///
  /// Esto evita que el jugador inicie otra jugada
  /// antes de finalizar la animacion anterior.
  void setInputLocked(bool locked) {
    if (_disposed || _inputLocked == locked) {
      return;
    }

    _inputLocked = locked;

    notifyListeners();
  }

  // ==========================================================
  // SELECCION DE PODERES ESPECIALES
  // ==========================================================

  /// Busca una bolita normal que pueda transformarse.
  ///
  /// Nunca sustituimos un poder existente por otro
  /// de manera accidental.
  CellPosition? _chooseSpecialOrigin(
    MatchGroup group,
    BallSwap? swap,
  ) {
    if (!group.createsSpecialBall) {
      return null;
    }

    final List<CellPosition> candidates =
        <CellPosition>[
      if (swap != null) swap.to,
      if (swap != null) swap.from,
      group.specialOrigin,
      ...group.cells,
    ];

    for (final CellPosition candidate in candidates) {
      if (!group.contains(candidate)) {
        continue;
      }

      final BoardCell? ball = cellAt(candidate);

      if (ball != null && ball.isNormal) {
        return candidate;
      }
    }

    return null;
  }

  // ==========================================================
  // PODERES DE AREA
  // ==========================================================

  Set<CellPosition> _areaPositions(
    CellPosition center,
    int radius,
  ) {
    final Set<CellPosition> positions =
        <CellPosition>{};

    for (
      int row = center.row - radius;
      row <= center.row + radius;
      row++
    ) {
      for (
        int column = center.column - radius;
        column <= center.column + radius;
        column++
      ) {
        final CellPosition position = CellPosition(
          row: row,
          column: column,
        );

        if (isInside(position)) {
          positions.add(position);
        }
      }
    }

    return positions;
  }

  // ==========================================================
  // MARIPOSA MAGICA
  // ==========================================================

  /// La mariposa intenta ayudar con el objetivo.
  ///
  /// Si no hay un objetivo de color pendiente,
  /// elige otra bolita disponible.
  CellPosition? _chooseButterflyTarget(
    CellPosition origin,
    Set<CellPosition> alreadyAffected,
  ) {
    final List<CellPosition> available =
        <CellPosition>[];

    final List<CellPosition> preferred =
        <CellPosition>[];

    for (final CellPosition position in _allPositions) {
      if (position == origin ||
          alreadyAffected.contains(position)) {
        continue;
      }

      final BoardCell? ball = cellAt(position);

      if (ball == null) {
        continue;
      }

      available.add(position);

      if (remainingFor(ball.color) > 0) {
        preferred.add(position);
      }
    }

    if (preferred.isNotEmpty) {
      return preferred[
        _random.nextInt(preferred.length)
      ];
    }

    if (available.isNotEmpty) {
      return available[
        _random.nextInt(available.length)
      ];
    }

    return null;
  }

  // ==========================================================
  // ACTIVACION DE PODERES MAGICOS
  // ==========================================================

  /// Calcula todas las posiciones afectadas
  /// por una bolita especial.
  Set<CellPosition> _powerAffectedPositions(
    CellPosition origin,
    BoardCell ball,
    Set<CellPosition> alreadyAffected, {
    BallColor? rainbowTarget,
  }) {
    final Set<CellPosition> result =
        <CellPosition>{origin};

    switch (ball.specialType) {
      case SpecialBallType.normal:
        break;

      case SpecialBallType.star:
      case SpecialBallType.bomb:
        result.addAll(
          _areaPositions(
            origin,
            ball.specialType.explosionRadius,
          ),
        );
        break;

      case SpecialBallType.horizontalRocket:
        for (
          int column = 0;
          column < columns;
          column++
        ) {
          result.add(
            CellPosition(
              row: origin.row,
              column: column,
            ),
          );
        }
        break;

      case SpecialBallType.verticalRocket:
        for (int row = 0; row < rows; row++) {
          result.add(
            CellPosition(
              row: row,
              column: origin.column,
            ),
          );
        }
        break;

      case SpecialBallType.rainbow:
        final BallColor target =
            rainbowTarget ?? ball.color;

        for (
          final CellPosition position
              in _allPositions
        ) {
          if (cellAt(position)?.color == target) {
            result.add(position);
          }
        }
        break;

      case SpecialBallType.butterfly:
        final CellPosition? target =
            _chooseButterflyTarget(
          origin,
          alreadyAffected,
        );

        if (target != null) {
          result.add(target);
        }
        break;
    }

    return result;
  }

  // ==========================================================
  // EXPLOSIONES Y REACCIONES EN CADENA
  // ==========================================================

  /// Resuelve una ronda completa de explosiones.
  ExplosionResult _resolveExplosion({
    required int chainIndex,
    required List<MatchGroup> groups,
    BallSwap? swap,
    Set<CellPosition> forcedPositions =
        const <CellPosition>{},
    Map<CellPosition, BallColor> rainbowTargets =
        const <CellPosition, BallColor>{},
  }) {
    final Set<CellPosition> affected =
        <CellPosition>{};

    final Set<CellPosition> activatedPowers =
        <CellPosition>{};

    final Map<CellPosition, SpecialBallType> upgrades =
        <CellPosition, SpecialBallType>{};

    final List<CellPosition> queue =
        <CellPosition>[];

    int combinationBonus = 0;

    // Agrega una posicion una sola vez.
    //
    // Si una explosion alcanza una bolita que iba
    // a transformarse, se cancela esa transformacion.
    void enqueue(CellPosition position) {
      if (!isInside(position) ||
          cellAt(position) == null) {
        return;
      }

      upgrades.remove(position);

      if (affected.add(position)) {
        queue.add(position);
      }
    }

    // Primero seleccionamos los nuevos poderes.
    for (final MatchGroup group in groups) {
      combinationBonus += group.bonusPoints;

      final CellPosition? origin =
          _chooseSpecialOrigin(group, swap);

      if (origin != null) {
        upgrades[origin] = group.generatedPower;
      }
    }

    // Despues agregamos las bolitas combinadas.
    for (final MatchGroup group in groups) {
      for (final CellPosition position in group.cells) {
        if (!upgrades.containsKey(position)) {
          enqueue(position);
        }
      }
    }

    // Poderes activados directamente por intercambio.
    for (final CellPosition position in forcedPositions) {
      enqueue(position);
    }

    // Procesamos las reacciones en cadena.
    //
    // Cada posicion se procesa una sola vez.
    // Esto impide ciclos infinitos entre poderes.
    int queueIndex = 0;

    while (queueIndex < queue.length) {
      final CellPosition position =
          queue[queueIndex++];

      final BoardCell? ball = cellAt(position);

      if (ball == null || !ball.isSpecial) {
        continue;
      }

      if (!activatedPowers.add(position)) {
        continue;
      }

      final Set<CellPosition> powerPositions =
          _powerAffectedPositions(
        position,
        ball,
        affected,
        rainbowTarget: rainbowTargets[position],
      );

      for (
        final CellPosition target
            in powerPositions
      ) {
        enqueue(target);
      }
    }

    // Registramos todas las bolitas eliminadas.
    final List<RemovedBall> removedBalls =
        <RemovedBall>[];

    for (final CellPosition position in affected) {
      final BoardCell? ball = cellAt(position);

      if (ball == null) {
        continue;
      }

      removedBalls.add(
        RemovedBall(
          ball: ball,
          position: position,
          powerActivated:
              activatedPowers.contains(position),
        ),
      );

      _setCell(position, null);
    }

    // Transformamos las bolitas que sobrevivieron
    // y deben convertirse en poderes.
    final List<BallTransformation> transformations =
        <BallTransformation>[];

    for (
      final MapEntry<CellPosition, SpecialBallType> entry
          in upgrades.entries
    ) {
      final BoardCell? original = cellAt(entry.key);

      if (original == null || original.isSpecial) {
        continue;
      }

      final BoardCell upgraded =
          original.upgradeTo(entry.value);

      _setCell(entry.key, upgraded);

      transformations.add(
        BallTransformation(
          before: original,
          after: upgraded,
          position: entry.key,
        ),
      );
    }

    return ExplosionResult(
      chainIndex: chainIndex,
      groups: groups,
      removedBalls: removedBalls,
      transformations: transformations,
      combinationBonus: combinationBonus,
    );
  }

  // ==========================================================
  // GRAVEDAD
  // ==========================================================

  /// Las bolitas existentes caen hacia abajo.
  ///
  /// Conservan sus identidades para que la interfaz
  /// pueda animar cada desplazamiento.
  ///
  /// Las posiciones vacias se rellenan con nuevas
  /// bolitas que llegan desde fuera del tablero.
  GravityResult _applyGravity() {
    final List<BallMovement> falling =
        <BallMovement>[];

    final List<BallMovement> newBalls =
        <BallMovement>[];

    for (int column = 0; column < columns; column++) {
      int writeRow = rows - 1;

      // Recorremos la columna desde abajo.
      for (int row = rows - 1; row >= 0; row--) {
        final BoardCell? ball =
            _board[row][column];

        if (ball == null) {
          continue;
        }

        if (row != writeRow) {
          _board[writeRow][column] = ball;
          _board[row][column] = null;

          falling.add(
            BallMovement(
              ball: ball,
              from: CellPosition(
                row: row,
                column: column,
              ),
              to: CellPosition(
                row: writeRow,
                column: column,
              ),
            ),
          );
        }

        writeRow--;
      }

      // Rellenamos todos los espacios vacios.
      int spawnRow = -1;

      while (writeRow >= 0) {
        final BoardCell ball = _createBall();

        _board[writeRow][column] = ball;

        newBalls.add(
          BallMovement(
            ball: ball,
            from: CellPosition(
              row: spawnRow,
              column: column,
            ),
            to: CellPosition(
              row: writeRow,
              column: column,
            ),
            isNewBall: true,
          ),
        );

        spawnRow--;
        writeRow--;
      }
    }

    return GravityResult(
      fallingBalls: falling,
      newBalls: newBalls,
    );
  }

  // ==========================================================
  // PUNTUACION Y ESTADISTICAS
  // ==========================================================

  /// Registra los puntos de una explosion.
  void _registerExplosion(
    ExplosionResult explosion,
  ) {
    _score += explosion.totalPoints;

    _totalRemoved += explosion.removedCount;

    _totalCreatedPowers +=
        explosion.createdPowerCount;

    _totalActivatedPowers +=
        explosion.activatedPowerCount;

    _bestCombo = max(
      _bestCombo,
      explosion.chainIndex,
    );

    for (
      final RemovedBall removed
          in explosion.removedBalls
    ) {
      final BallColor color = removed.ball.color;

      _removedByColor[color] =
          (_removedByColor[color] ?? 0) + 1;
    }
  }

  // ==========================================================
  // OBJETIVOS DEL NIVEL
  // ==========================================================

  void _checkLevelCompleted() {
    if (isFreeMode) {
      _levelCompleted = false;
      return;
    }

    final int? scoreGoal = targetScore;

    if (scoreGoal != null && _score < scoreGoal) {
      _levelCompleted = false;
      return;
    }

    for (
      final MapEntry<BallColor, int> entry
          in colorTargets.entries
    ) {
      if (removedCountFor(entry.key) < entry.value) {
        _levelCompleted = false;
        return;
      }
    }

    _levelCompleted = true;
    _activeHint = null;
  }

  // ==========================================================
  // VALIDACION DE INTERCAMBIOS
  // ==========================================================

  SwapStatus? _validateSwap(BallSwap swap) {
    if (_disposed || isBusy) {
      return SwapStatus.busy;
    }

    if (_levelCompleted) {
      return SwapStatus.levelCompleted;
    }

    if (!swap.isInside(
      rows: rows,
      columns: columns,
    )) {
      return SwapStatus.outOfBounds;
    }

    if (swap.isSamePosition) {
      return SwapStatus.samePosition;
    }

    if (!swap.isAdjacent) {
      return SwapStatus.notAdjacent;
    }

    if (cellAt(swap.from) == null ||
        cellAt(swap.to) == null) {
      return SwapStatus.emptyCell;
    }

    return null;
  }

  // ==========================================================
  // JUGADA PRINCIPAL
  // ==========================================================

  /// Ejecuta un intercambio y resuelve todas las
  /// explosiones y combinaciones posteriores.
  ///
  /// El resultado contiene los movimientos necesarios
  /// para reproducir las animaciones en orden.
  ///
  /// El motor calcula la jugada inmediatamente.
  /// La interfaz sera responsable de animarla.
  SwapResult swapBalls(
    CellPosition from,
    CellPosition to,
  ) {
    final BallSwap swap = BallSwap(
      from: from,
      to: to,
    );

    final SwapStatus? validation =
        _validateSwap(swap);

    if (validation != null) {
      return SwapResult.rejected(
        status: validation,
        swap: swap,
      );
    }

    _busy = true;

    late final SwapResult result;

    try {
      result = _executeSwap(swap);

      _lastResult = result;
    } finally {
      _busy = false;
    }

    notifyListeners();

    return result;
  }

  SwapResult _executeSwap(BallSwap swap) {
    final BoardCell first = cellAt(swap.from)!;
    final BoardCell second = cellAt(swap.to)!;

    final List<BallMovement> swapMovements =
        <BallMovement>[
      BallMovement(
        ball: first,
        from: swap.from,
        to: swap.to,
      ),
      BallMovement(
        ball: second,
        from: swap.to,
        to: swap.from,
      ),
    ];

    _swapCells(swap.from, swap.to);

    final List<MatchGroup> initialMatches =
        _findMatches();

    final Set<CellPosition> forcedPositions =
        <CellPosition>{};

    final Map<CellPosition, BallColor> rainbowTargets =
        <CellPosition, BallColor>{};

    // Activacion directa de poderes especiales.
    if (first.isSpecial || second.isSpecial) {
      forcedPositions.add(swap.from);
      forcedPositions.add(swap.to);

      if (first.isRainbow) {
        rainbowTargets[swap.to] = second.color;
      }

      if (second.isRainbow) {
        rainbowTargets[swap.from] = first.color;
      }

      // Dos arcoiris juntos limpian todo el tablero.
      if (first.isRainbow && second.isRainbow) {
        forcedPositions.addAll(_allPositions);
      }
    }

    final bool createsMatch =
        initialMatches.any(
      (MatchGroup group) =>
          group.contains(swap.from) ||
          group.contains(swap.to),
    );

    // Si no hay combinacion ni poder, devolvemos
    // las bolitas a sus posiciones originales.
    //
    // No quitamos puntos, vidas ni movimientos.
    if (!createsMatch && forcedPositions.isEmpty) {
      _swapCells(swap.from, swap.to);

      return SwapResult.rejected(
        status: SwapStatus.noMatch,
        swap: swap,
        swapMovements: swapMovements,
      );
    }

    // La jugada fue valida.
    _moves++;
    _activeHint = null;

    final List<CascadeStep> cascades =
        <CascadeStep>[];

    List<MatchGroup> currentMatches =
        initialMatches;

    int chainIndex = 1;

    // Resolvemos todas las combinaciones automáticas.
    while (
      currentMatches.isNotEmpty ||
      (chainIndex == 1 && forcedPositions.isNotEmpty)
    ) {
      if (chainIndex > maximumCascades) {
        break;
      }

      final ExplosionResult explosion =
          _resolveExplosion(
        chainIndex: chainIndex,
        groups: currentMatches,
        swap: chainIndex == 1 ? swap : null,
        forcedPositions: chainIndex == 1
            ? forcedPositions
            : const <CellPosition>{},
        rainbowTargets: chainIndex == 1
            ? rainbowTargets
            : const <CellPosition, BallColor>{},
      );

      // Proteccion adicional contra rondas vacias.
      if (!explosion.hasExplosion &&
          !explosion.hasTransformations) {
        break;
      }

      _registerExplosion(explosion);

      final GravityResult gravity =
          _applyGravity();

      cascades.add(
        CascadeStep(
          explosion: explosion,
          gravity: gravity,
        ),
      );

      // Las bolitas nuevas pueden formar otros grupos.
      currentMatches = _findMatches();

      chainIndex++;
    }

    bool reshuffled = false;

    // Si se alcanzo el limite de seguridad o no existen
    // jugadas posibles, generamos otro tablero valido.
    //
    // Conservamos los puntos y objetivos acumulados.
    if (currentMatches.isNotEmpty ||
        _findPlayableSwap() == null) {
      _generatePlayableBoard();

      reshuffled = true;
      _revision++;
    }

    _checkLevelCompleted();

    return SwapResult(
      status: SwapStatus.success,
      swap: swap,
      swapMovements: swapMovements,
      cascades: cascades,
      boardReshuffled: reshuffled,
      levelCompleted: _levelCompleted,
    );
  }

  // ==========================================================
  // REORGANIZACION DEL TABLERO
  // ==========================================================

  /// Genera otra distribucion de bolitas sin perder
  /// los puntos ni el progreso de los objetivos.
  bool reshuffleBoard() {
    if (!canPlay) {
      return false;
    }

    _generatePlayableBoard();

    _activeHint = null;
    _lastResult = null;
    _revision++;

    notifyListeners();

    return true;
  }

  // ==========================================================
  // LIBERACION DE RECURSOS
  // ==========================================================

  @override
  void dispose() {
    _disposed = true;

    super.dispose();
  }
}
