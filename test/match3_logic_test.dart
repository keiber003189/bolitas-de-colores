import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import '../lib/logic/match3_logic.dart';
import '../lib/models/board_cell.dart';
import '../lib/models/match_group.dart';
import '../lib/models/special_ball_type.dart';
import '../lib/models/swap_result.dart';

// ============================================================
// HERRAMIENTAS PARA LAS PRUEBAS
// ============================================================

/// Crea una posicion dentro del tablero.
CellPosition position(int row, int column) {
  return CellPosition(
    row: row,
    column: column,
  );
}

/// Crea un tablero controlado sin combinaciones iniciales.
///
/// La primera fila contiene una jugada conocida.
/// Intercambiar las posiciones (0, 2) y (1, 2)
/// genera tres bolitas rojas consecutivas.
List<List<BoardCell>> createTestBoard() {
  const List<List<int>> colors = <List<int>>[
    <int>[0, 0, 1, 3, 4, 2],
    <int>[1, 2, 0, 4, 2, 3],
    <int>[2, 3, 4, 0, 1, 4],
    <int>[3, 4, 1, 2, 3, 0],
    <int>[4, 1, 2, 3, 0, 1],
    <int>[1, 2, 3, 4, 1, 2],
  ];

  int id = 0;

  return List<List<BoardCell>>.generate(
    Match3Logic.rows,
    (int row) {
      return List<BoardCell>.generate(
        Match3Logic.columns,
        (int column) {
          return BoardCell(
            id: id++,
            color: BallColor.values[
              colors[row][column]
            ],
          );
        },
      );
    },
  );
}

/// Crea un motor y garantiza que sus recursos
/// se liberen al terminar cada prueba.
Match3Logic createGame({
  int seed = 42,
  int? targetScore,
  Map<BallColor, int> colorTargets =
      const <BallColor, int>{},
  List<List<BoardCell>>? initialBoard,
}) {
  final Match3Logic game = Match3Logic(
    random: Random(seed),
    targetScore: targetScore,
    colorTargets: colorTargets,
    initialBoard: initialBoard,
  );

  addTearDown(game.dispose);

  return game;
}

/// Comprueba que el tablero este completamente lleno.
void expectFullBoard(Match3Logic game) {
  expect(game.board.length, Match3Logic.rows);

  expect(
    game.occupiedCells,
    Match3Logic.rows * Match3Logic.columns,
  );

  final Set<int> ids = <int>{};

  for (final List<BoardCell?> row in game.board) {
    expect(row.length, Match3Logic.columns);

    for (final BoardCell? ball in row) {
      expect(ball, isNotNull);

      // Ninguna bolita puede compartir identidad.
      expect(ids.add(ball!.id), isTrue);
    }
  }

  expect(ids.length, 36);
}

/// Comprueba que el tablero este preparado
/// para recibir una nueva jugada.
void expectStableBoard(Match3Logic game) {
  expectFullBoard(game);

  expect(game.findMatches(), isEmpty);
  expect(game.hasPossibleMoves, isTrue);
  expect(game.isBusy, isFalse);
}

/// Ejecuta la jugada recomendada por el motor.
SwapResult playHint(Match3Logic game) {
  final BallSwap? hint = game.calculateHint();

  expect(hint, isNotNull);

  return game.swapBalls(
    hint!.from,
    hint.to,
  );
}

/// Crea un tablero con un poder especial concreto.
///
/// Asi podemos comprobar cada poder por separado.
List<List<BoardCell>> createPowerBoard(
  SpecialBallType type,
) {
  final List<List<BoardCell>> board =
      createTestBoard();

  board[2][2] = board[2][2].upgradeTo(type);

  return board;
}

/// Comprueba que los datos de una jugada
/// sean coherentes con sus explosiones.
void expectValidResult(SwapResult result) {
  expect(result.isSuccess, isTrue);
  expect(result.cascades, isNotEmpty);
  expect(result.totalPoints, greaterThan(0));
  expect(result.totalRemovedBalls, greaterThan(0));

  int expectedChain = 1;

  final Set<int> removedIds = <int>{};

  for (final CascadeStep step in result.cascades) {
    expect(step.chainIndex, expectedChain);

    expect(
      step.explosion.multiplier,
      min(expectedChain, 5),
    );

    // Cada bolita eliminada debe desaparecer
    // una sola vez durante toda la jugada.
    for (
      final RemovedBall removed
          in step.explosion.removedBalls
    ) {
      expect(
        removedIds.add(removed.ballId),
        isTrue,
      );
    }

    // Las nuevas bolitas deben llenar
    // todos los espacios eliminados.
    expect(
      step.gravity.newBallCount,
      step.removedCount,
    );

    // Las bolitas existentes solo pueden
    // caer verticalmente hacia abajo.
    for (
      final BallMovement movement
          in step.gravity.fallingBalls
    ) {
      expect(movement.isFalling, isTrue);

      expect(
        movement.from.column,
        movement.to.column,
      );

      expect(movement.isNewBall, isFalse);
    }

    // Las nuevas bolitas aparecen desde
    // posiciones superiores al tablero.
    for (
      final BallMovement movement
          in step.gravity.newBalls
    ) {
      expect(movement.isNewBall, isTrue);
      expect(movement.from.row, lessThan(0));
      expect(movement.to.row, greaterThanOrEqualTo(0));
      expect(movement.isFalling, isTrue);
    }

    // Una transformacion conserva la identidad.
    for (
      final BallTransformation transformation
          in step.explosion.transformations
    ) {
      expect(
        transformation.before.id,
        transformation.after.id,
      );

      expect(transformation.after.isSpecial, isTrue);
    }

    expectedChain++;
  }

  expect(
    removedIds.length,
    result.totalRemovedBalls,
  );
}

// ============================================================
// PRUEBAS PRINCIPALES
// ============================================================

void main() {
  // ==========================================================
  // MODELOS DE POSICIONES
  // ==========================================================

  group('Posiciones del tablero', () {
    test('Dos posiciones iguales son equivalentes', () {
      const CellPosition a = CellPosition(
        row: 2,
        column: 3,
      );

      const CellPosition b = CellPosition(
        row: 2,
        column: 3,
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('Las posiciones horizontales son vecinas', () {
      expect(
        position(2, 2).isAdjacentTo(position(2, 3)),
        isTrue,
      );
    });

    test('Las posiciones verticales son vecinas', () {
      expect(
        position(2, 2).isAdjacentTo(position(3, 2)),
        isTrue,
      );
    });

    test('Las diagonales no son vecinas', () {
      expect(
        position(2, 2).isAdjacentTo(position(3, 3)),
        isFalse,
      );
    });

    test('Una posicion no es vecina de si misma', () {
      expect(
        position(2, 2).isAdjacentTo(position(2, 2)),
        isFalse,
      );
    });

    test('Una esquina tiene dos vecinos validos', () {
      final List<CellPosition> neighbors =
          position(0, 0).validNeighbors(
        rows: 6,
        columns: 6,
      );

      expect(neighbors.length, 2);
    });

    test('Una posicion central tiene cuatro vecinos', () {
      final List<CellPosition> neighbors =
          position(2, 2).validNeighbors(
        rows: 6,
        columns: 6,
      );

      expect(neighbors.length, 4);
    });
  });

  // ==========================================================
  // MODELOS DE BOLITAS
  // ==========================================================

  group('Modelos de bolitas', () {
    test('Existen exactamente cinco colores', () {
      expect(BallColor.values.length, 5);
    });

    test('Cada color tiene un simbolo diferente', () {
      final Set<String> symbols = BallColor.values
          .map(
            (BallColor color) => color.symbol,
          )
          .toSet();

      expect(symbols.length, 5);
    });

    test('Una bolita nueva es normal', () {
      const BoardCell ball = BoardCell(
        id: 1,
        color: BallColor.red,
      );

      expect(ball.isNormal, isTrue);
      expect(ball.isSpecial, isFalse);
      expect(ball.basePoints, 10);
    });

    test('Una transformacion conserva la identidad', () {
      const BoardCell ball = BoardCell(
        id: 10,
        color: BallColor.green,
      );

      final BoardCell upgraded =
          ball.upgradeTo(SpecialBallType.star);

      expect(upgraded.id, ball.id);
      expect(upgraded.color, ball.color);
      expect(upgraded.isSpecial, isTrue);
      expect(upgraded.isStar, isTrue);

      // El objeto original permanece intacto.
      expect(ball.isNormal, isTrue);
    });

    test('Las bolitas iguales combinan por color', () {
      const BoardCell first = BoardCell(
        id: 1,
        color: BallColor.blue,
      );

      const BoardCell second = BoardCell(
        id: 2,
        color: BallColor.blue,
      );

      expect(first.matchesColor(second), isTrue);
    });

    test('Los colores diferentes no combinan', () {
      const BoardCell first = BoardCell(
        id: 1,
        color: BallColor.blue,
      );

      const BoardCell second = BoardCell(
        id: 2,
        color: BallColor.red,
      );

      expect(first.matchesColor(second), isFalse);
    });

    test('El arcoiris no combina como color normal', () {
      const BoardCell rainbow = BoardCell(
        id: 1,
        color: BallColor.red,
        specialType: SpecialBallType.rainbow,
      );

      const BoardCell normal = BoardCell(
        id: 2,
        color: BallColor.red,
      );

      expect(rainbow.matchesColor(normal), isFalse);
      expect(normal.matchesColor(rainbow), isFalse);
    });
  });

  // ==========================================================
  // GENERACION DEL TABLERO
  // ==========================================================

  group('Generacion del tablero', () {
    test('Una partida contiene 36 bolitas', () {
      final Match3Logic game = createGame();

      expectFullBoard(game);
    });

    test('Una partida comienza sin combinaciones', () {
      final Match3Logic game = createGame();

      expect(game.findMatches(), isEmpty);
    });

    test('Siempre existe una jugada inicial', () {
      final Match3Logic game = createGame();

      expect(game.hasPossibleMoves, isTrue);
      expect(game.calculateHint(), isNotNull);
    });

    test('500 tableros iniciales son validos', () {
      for (int seed = 0; seed < 500; seed++) {
        final Match3Logic game = Match3Logic(
          random: Random(seed),
        );

        try {
          expectStableBoard(game);
        } finally {
          game.dispose();
        }
      }
    });

    test('Una partida nueva comienza sin puntos', () {
      final Match3Logic game = createGame();

      expect(game.score, 0);
      expect(game.moves, 0);
      expect(game.totalRemoved, 0);
      expect(game.bestCombo, 0);
      expect(game.totalCreatedPowers, 0);
      expect(game.totalActivatedPowers, 0);
    });

    test('El tablero de prueba puede cargarse', () {
      final Match3Logic game = createGame(
        initialBoard: createTestBoard(),
      );

      expectStableBoard(game);
    });

    test('Se rechazan tableros de dimensiones incorrectas', () {
      expect(
        () => Match3Logic(
          initialBoard: <List<BoardCell>>[],
        ),
        throwsArgumentError,
      );
    });

    test('Se rechazan identidades duplicadas', () {
      final List<List<BoardCell>> board =
          createTestBoard();

      board[0][1] = board[0][0];

      expect(
        () => Match3Logic(initialBoard: board),
        throwsArgumentError,
      );
    });

    test('Se rechazan combinaciones iniciales', () {
      final List<List<BoardCell>> board =
          createTestBoard();

      board[0][2] = board[0][2].copyWith(
        color: BallColor.red,
      );

      expect(
        () => Match3Logic(initialBoard: board),
        throwsArgumentError,
      );
    });
  });

  // ==========================================================
  // VALIDACION DE MOVIMIENTOS
  // ==========================================================

  group('Intercambios de bolitas', () {
    test('Una posicion inexistente es rechazada', () {
      final Match3Logic game = createGame();

      final SwapResult result = game.swapBalls(
        position(-1, 0),
        position(0, 0),
      );

      expect(result.status, SwapStatus.outOfBounds);
      expect(game.moves, 0);
      expect(game.score, 0);
    });

    test('No se permite intercambiar la misma posicion', () {
      final Match3Logic game = createGame();

      final SwapResult result = game.swapBalls(
        position(0, 0),
        position(0, 0),
      );

      expect(result.status, SwapStatus.samePosition);
    });

    test('No se permiten intercambios diagonales', () {
      final Match3Logic game = createGame();

      final SwapResult result = game.swapBalls(
        position(0, 0),
        position(1, 1),
      );

      expect(result.status, SwapStatus.notAdjacent);
    });

    test('No se pueden intercambiar bolitas alejadas', () {
      final Match3Logic game = createGame();

      final SwapResult result = game.swapBalls(
        position(0, 0),
        position(5, 5),
      );

      expect(result.status, SwapStatus.notAdjacent);
    });

    test('Un intercambio sin combinacion se revierte', () {
      final Match3Logic game = createGame(
        initialBoard: createTestBoard(),
      );

      final List<List<BoardCell?>> before = game.board;

      // Las dos primeras bolitas tienen el mismo color.
      final SwapResult result = game.swapBalls(
        position(0, 0),
        position(0, 1),
      );

      expect(result.status, SwapStatus.noMatch);
      expect(result.shouldReverseSwap, isTrue);
      expect(result.reverseMovements.length, 2);

      expect(game.board, equals(before));
      expect(game.moves, 0);
      expect(game.score, 0);
    });

    test('Un intercambio valido cuenta como un movimiento', () {
      final Match3Logic game = createGame();

      final SwapResult result = playHint(game);

      expect(result.isSuccess, isTrue);
      expect(game.moves, 1);
      expect(game.score, greaterThan(0));
    });

    test('El tablero bloqueado rechaza movimientos', () {
      final Match3Logic game = createGame();

      game.setInputLocked(true);

      final SwapResult result = game.swapBalls(
        position(0, 0),
        position(0, 1),
      );

      expect(result.status, SwapStatus.busy);
      expect(game.moves, 0);
      expect(game.isBusy, isTrue);

      game.setInputLocked(false);

      expect(game.isBusy, isFalse);
      expect(game.canPlay, isTrue);
    });
  });

  // ==========================================================
  // COMBINACIONES
  // ==========================================================

  group('Combinaciones de colores', () {
    test('Tres bolitas iguales generan una explosion', () {
      final Match3Logic game = createGame(
        initialBoard: createTestBoard(),
      );

      final SwapResult result = game.swapBalls(
        position(1, 2),
        position(0, 2),
      );

      expectValidResult(result);

      final ExplosionResult first =
          result.cascades.first.explosion;

      expect(first.removedCount, 3);
      expect(first.groups.first.type, MatchType.three);
      expect(first.totalPoints, 30);

      expectStableBoard(game);
    });

    test('Cuatro horizontales generan un rayo', () {
      final MatchGroup group = MatchGroup(
        color: BallColor.blue,
        type: MatchType.horizontalFour,
        cells: <CellPosition>[
          position(0, 0),
          position(0, 1),
          position(0, 2),
          position(0, 3),
        ],
      );

      expect(
        group.generatedPower,
        SpecialBallType.horizontalRocket,
      );

      expect(group.count, 4);
      expect(group.cellsToClear.length, 3);
    });

    test('Cuatro verticales generan un rayo vertical', () {
      final MatchGroup group = MatchGroup(
        color: BallColor.green,
        type: MatchType.verticalFour,
        cells: <CellPosition>[
          position(0, 0),
          position(1, 0),
          position(2, 0),
          position(3, 0),
        ],
      );

      expect(
        group.generatedPower,
        SpecialBallType.verticalRocket,
      );

      expect(group.isVertical, isTrue);
    });

    test('Cinco bolitas generan un arcoiris', () {
      final MatchGroup group = MatchGroup(
        color: BallColor.red,
        type: MatchType.fiveOrMore,
        cells: List<CellPosition>.generate(
          5,
          (int column) => position(0, column),
        ),
      );

      expect(
        group.generatedPower,
        SpecialBallType.rainbow,
      );

      expect(group.totalPoints, 100);
      expect(group.cellsToClear.length, 4);
    });

    test('Seis bolitas tambien generan un arcoiris', () {
      final MatchGroup group = MatchGroup(
        color: BallColor.yellow,
        type: MatchType.fiveOrMore,
        cells: List<CellPosition>.generate(
          6,
          (int column) => position(0, column),
        ),
      );

      expect(
        group.generatedPower,
        SpecialBallType.rainbow,
      );

      expect(group.count, 6);
    });

    test('Un cuadrado genera una mariposa', () {
      final MatchGroup group = MatchGroup(
        color: BallColor.purple,
        type: MatchType.square,
        cells: <CellPosition>[
          position(0, 0),
          position(0, 1),
          position(1, 0),
          position(1, 1),
        ],
      );

      expect(group.isSquare, isTrue);

      expect(
        group.generatedPower,
        SpecialBallType.butterfly,
      );
    });

    test('Una figura en L genera una bomba', () {
      final MatchGroup group = MatchGroup(
        color: BallColor.red,
        type: MatchType.lShape,
        cells: <CellPosition>[
          position(0, 0),
          position(1, 0),
          position(2, 0),
          position(2, 1),
          position(2, 2),
        ],
      );

      expect(
        group.generatedPower,
        SpecialBallType.bomb,
      );
    });

    test('Una figura en T genera una estrella', () {
      final MatchGroup group = MatchGroup(
        color: BallColor.green,
        type: MatchType.tShape,
        cells: <CellPosition>[
          position(0, 0),
          position(0, 1),
          position(0, 2),
          position(1, 1),
          position(2, 1),
        ],
      );

      expect(
        group.generatedPower,
        SpecialBallType.star,
      );
    });

    test('Una cruz genera una bomba', () {
      final MatchGroup group = MatchGroup(
        color: BallColor.blue,
        type: MatchType.cross,
        cells: <CellPosition>[
          position(1, 2),
          position(2, 1),
          position(2, 2),
          position(2, 3),
          position(3, 2),
        ],
      );

      expect(
        group.generatedPower,
        SpecialBallType.bomb,
      );
    });

    test('La posicion especial pertenece al grupo', () {
      final MatchGroup group = MatchGroup(
        color: BallColor.green,
        type: MatchType.horizontalFour,
        cells: <CellPosition>[
          position(0, 0),
          position(0, 1),
          position(0, 2),
          position(0, 3),
        ],
        preferredOrigin: position(0, 2),
      );

      expect(group.specialOrigin, position(0, 2));

      expect(
        group.cellsToClear.contains(position(0, 2)),
        isFalse,
      );
    });
  });

  // ==========================================================
  // PODERES ESPECIALES
  // ==========================================================

  group('Activacion de poderes magicos', () {
    for (
      final SpecialBallType type
          in SpecialBallType.values
    ) {
      if (type == SpecialBallType.normal) {
        continue;
      }

      test('Se activa el poder ${type.name}', () {
        final Match3Logic game = createGame(
          initialBoard: createPowerBoard(type),
        );

        final SwapResult result = game.swapBalls(
          position(2, 2),
          position(2, 3),
        );

        expectValidResult(result);

        expect(
          result.totalActivatedPowers,
          greaterThanOrEqualTo(1),
        );

        expectStableBoard(game);
      });
    }

    test('Una estrella afecta una zona de tres por tres', () {
      final Match3Logic game = createGame(
        initialBoard: createPowerBoard(
          SpecialBallType.star,
        ),
      );

      final SwapResult result = game.swapBalls(
        position(2, 2),
        position(2, 3),
      );

      expect(
        result.cascades.first.removedCount,
        greaterThanOrEqualTo(9),
      );
    });

    test('Un rayo horizontal elimina toda una fila', () {
      final Match3Logic game = createGame(
        initialBoard: createPowerBoard(
          SpecialBallType.horizontalRocket,
        ),
      );

      final SwapResult result = game.swapBalls(
        position(2, 2),
        position(2, 3),
      );

      final Set<CellPosition> affected =
          result.cascades.first.explosion.affectedPositions;

      for (int column = 0; column < 6; column++) {
        expect(
          affected.contains(position(2, column)),
          isTrue,
        );
      }
    });

    test('Un rayo vertical elimina toda una columna', () {
      final Match3Logic game = createGame(
        initialBoard: createPowerBoard(
          SpecialBallType.verticalRocket,
        ),
      );

      final SwapResult result = game.swapBalls(
        position(2, 2),
        position(2, 3),
      );

      final Set<CellPosition> affected =
          result.cascades.first.explosion.affectedPositions;

      for (int row = 0; row < 6; row++) {
        expect(
          affected.contains(position(row, 3)),
          isTrue,
        );
      }
    });

    test('Una bomba afecta una zona de cinco por cinco', () {
      final Match3Logic game = createGame(
        initialBoard: createPowerBoard(
          SpecialBallType.bomb,
        ),
      );

      final SwapResult result = game.swapBalls(
        position(2, 2),
        position(2, 3),
      );

      expect(
        result.cascades.first.removedCount,
        greaterThanOrEqualTo(25),
      );
    });

    test('El arcoiris elimina el color seleccionado', () {
      final Match3Logic game = createGame(
        initialBoard: createPowerBoard(
          SpecialBallType.rainbow,
        ),
      );

      final BallColor target =
          game.cellAt(position(2, 3))!.color;

      final Set<int> targetIds = <int>{};

      for (final List<BoardCell?> row in game.board) {
        for (final BoardCell? ball in row) {
          if (ball != null && ball.color == target) {
            targetIds.add(ball.id);
          }
        }
      }

      final SwapResult result = game.swapBalls(
        position(2, 2),
        position(2, 3),
      );

      final Set<int> removedIds = result
          .cascades
          .first
          .explosion
          .removedBalls
          .map(
            (RemovedBall removed) => removed.ballId,
          )
          .toSet();

      expect(
        removedIds.containsAll(targetIds),
        isTrue,
      );
    });

    test('Dos arcoiris eliminan las 36 bolitas', () {
      final List<List<BoardCell>> board =
          createTestBoard();

      board[2][2] = board[2][2].upgradeTo(
        SpecialBallType.rainbow,
      );

      board[2][3] = board[2][3].upgradeTo(
        SpecialBallType.rainbow,
      );

      final Match3Logic game = createGame(
        initialBoard: board,
      );

      final SwapResult result = game.swapBalls(
        position(2, 2),
        position(2, 3),
      );

      expect(result.isSuccess, isTrue);

      expect(
        result.cascades.first.removedCount,
        36,
      );

      expect(
        result.cascades.first.explosion.activatedPowerCount,
        2,
      );

      expectStableBoard(game);
    });

    test('Dos poderes pueden activarse juntos', () {
      final List<List<BoardCell>> board =
          createTestBoard();

      board[2][2] = board[2][2].upgradeTo(
        SpecialBallType.horizontalRocket,
      );

      board[2][3] = board[2][3].upgradeTo(
        SpecialBallType.verticalRocket,
      );

      final Match3Logic game = createGame(
        initialBoard: board,
      );

      final SwapResult result = game.swapBalls(
        position(2, 2),
        position(2, 3),
      );

      expect(result.isSuccess, isTrue);

      expect(
        result.cascades.first.explosion.activatedPowerCount,
        2,
      );
    });
  });

  // ==========================================================
  // GRAVEDAD
  // ==========================================================

  group('Caida por gravedad', () {
    test('Los espacios vacios se rellenan completamente', () {
      final Match3Logic game = createGame();

      final SwapResult result = playHint(game);

      expectValidResult(result);
      expectFullBoard(game);
    });

    test('Las nuevas bolitas reciben identidades nuevas', () {
      final Match3Logic game = createGame();

      final Set<int> originalIds = <int>{};

      for (final List<BoardCell?> row in game.board) {
        for (final BoardCell? ball in row) {
          originalIds.add(ball!.id);
        }
      }

      final SwapResult result = playHint(game);

      for (final CascadeStep step in result.cascades) {
        for (
          final BallMovement movement
              in step.gravity.newBalls
        ) {
          expect(
            originalIds.contains(movement.ballId),
            isFalse,
          );

          expect(
            originalIds.add(movement.ballId),
            isTrue,
          );
        }
      }
    });

    test('Las bolitas caen en su misma columna', () {
      final Match3Logic game = createGame();

      final SwapResult result = playHint(game);

      for (final CascadeStep step in result.cascades) {
        for (
          final BallMovement movement
              in step.gravity.fallingBalls
        ) {
          expect(
            movement.from.column,
            movement.to.column,
          );

          expect(movement.isFalling, isTrue);
        }
      }
    });

    test('El tablero queda estable despues de una jugada', () {
      final Match3Logic game = createGame();

      playHint(game);

      expectStableBoard(game);
    });
  });

  // ==========================================================
  // PUNTUACION
  // ==========================================================

  group('Puntuaciones y combos', () {
    test('Los puntos coinciden con el resultado', () {
      final Match3Logic game = createGame();

      final SwapResult result = playHint(game);

      expect(game.score, result.totalPoints);
      expect(game.totalRemoved, result.totalRemovedBalls);

      expect(
        game.totalCreatedPowers,
        result.totalCreatedPowers,
      );

      expect(
        game.totalActivatedPowers,
        result.totalActivatedPowers,
      );
    });

    test('Los puntos se acumulan entre movimientos', () {
      final Match3Logic game = createGame();

      final SwapResult first = playHint(game);
      final SwapResult second = playHint(game);

      expect(
        game.score,
        first.totalPoints + second.totalPoints,
      );

      expect(game.moves, 2);
    });

    test('El multiplicador aumenta con cada combo', () {
      final MatchCombo combo = MatchCombo(
        chainIndex: 3,
        groups: <MatchGroup>[
          MatchGroup(
            color: BallColor.red,
            type: MatchType.three,
            cells: <CellPosition>[
              position(0, 0),
              position(0, 1),
              position(0, 2),
            ],
          ),
        ],
      );

      expect(combo.multiplier, 3);
      expect(combo.totalPoints, 90);
    });

    test('El multiplicador no supera cinco', () {
      final MatchCombo combo = MatchCombo(
        chainIndex: 20,
        groups: const <MatchGroup>[],
      );

      expect(combo.multiplier, 5);
    });

    test('Las eliminaciones por color coinciden', () {
      final Match3Logic game = createGame();

      final SwapResult result = playHint(game);

      for (final BallColor color in BallColor.values) {
        expect(
          game.removedCountFor(color),
          result.removedByColor[color] ?? 0,
        );
      }
    });
  });

  // ==========================================================
  // SISTEMA DE PISTAS
  // ==========================================================

  group('Pistas inteligentes', () {
    test('Solicitar una pista no modifica el tablero', () {
      final Match3Logic game = createGame();

      final List<List<BoardCell?>> before = game.board;

      final BallSwap? hint = game.requestHint();

      expect(hint, isNotNull);
      expect(game.board, equals(before));
      expect(game.score, 0);
      expect(game.moves, 0);
    });

    test('La pista siempre propone bolitas vecinas', () {
      final Match3Logic game = createGame();

      final BallSwap hint = game.calculateHint()!;

      expect(hint.isAdjacent, isTrue);

      expect(
        hint.isInside(rows: 6, columns: 6),
        isTrue,
      );
    });

    test('Seguir una pista produce una jugada valida', () {
      final Match3Logic game = createGame();

      expect(playHint(game).isSuccess, isTrue);
    });

    test('Una jugada valida limpia la pista anterior', () {
      final Match3Logic game = createGame();

      game.requestHint();

      expect(game.activeHint, isNotNull);

      playHint(game);

      expect(game.activeHint, isNull);
    });

    test('La pista puede ocultarse manualmente', () {
      final Match3Logic game = createGame();

      game.requestHint();
      game.clearHint();

      expect(game.activeHint, isNull);
    });
  });

  // ==========================================================
  // OBJETIVOS Y NIVELES
  // ==========================================================

  group('Objetivos de niveles', () {
    test('El modo libre no tiene objetivo obligatorio', () {
      final Match3Logic game = createGame();

      expect(game.isFreeMode, isTrue);

      playHint(game);

      expect(game.levelCompleted, isFalse);
    });

    test('Un objetivo de puntos puede completarse', () {
      final Match3Logic game = createGame(
        targetScore: 10,
      );

      final SwapResult result = playHint(game);

      expect(result.levelCompleted, isTrue);
      expect(game.levelCompleted, isTrue);
      expect(game.scoreProgress, 1.0);
    });

    test('Un objetivo de color puede completarse', () {
      final Match3Logic game = createGame(
        initialBoard: createTestBoard(),
        colorTargets: const <BallColor, int>{
          BallColor.red: 3,
        },
      );

      final SwapResult result = game.swapBalls(
        position(1, 2),
        position(0, 2),
      );

      expect(result.levelCompleted, isTrue);
      expect(game.remainingFor(BallColor.red), 0);
      expect(game.colorProgress(BallColor.red), 1.0);
    });

    test('Todos los objetivos deben cumplirse', () {
      final Match3Logic game = createGame(
        targetScore: 1000000000,
        colorTargets: const <BallColor, int>{
          BallColor.red: 1,
        },
      );

      playHint(game);

      expect(game.levelCompleted, isFalse);
    });

    test('Un nivel completado bloquea nuevas jugadas', () {
      final Match3Logic game = createGame(
        targetScore: 10,
      );

      playHint(game);

      final SwapResult result = game.swapBalls(
        position(0, 0),
        position(0, 1),
      );

      expect(
        result.status,
        SwapStatus.levelCompleted,
      );

      expect(game.canPlay, isFalse);
    });

    test('No se permiten objetivos negativos', () {
      expect(
        () => Match3Logic(targetScore: -10),
        throwsArgumentError,
      );
    });
  });

  // ==========================================================
  // REINICIO Y REORGANIZACION
  // ==========================================================

  group('Nuevas partidas y reorganizacion', () {
    test('Una partida nueva limpia las estadisticas', () {
      final Match3Logic game = createGame();

      playHint(game);
      game.newGame();

      expect(game.score, 0);
      expect(game.moves, 0);
      expect(game.totalRemoved, 0);
      expect(game.bestCombo, 0);
      expect(game.lastResult, isNull);
      expect(game.activeHint, isNull);

      expectStableBoard(game);
    });

    test('Reorganizar conserva los puntos', () {
      final Match3Logic game = createGame();

      playHint(game);

      final int score = game.score;
      final int moves = game.moves;
      final int removed = game.totalRemoved;

      expect(game.reshuffleBoard(), isTrue);

      expect(game.score, score);
      expect(game.moves, moves);
      expect(game.totalRemoved, removed);

      expectStableBoard(game);
    });

    test('Una nueva partida cambia la revision visual', () {
      final Match3Logic game = createGame();

      final int before = game.revision;

      game.newGame();

      expect(game.revision, greaterThan(before));
    });
  });

  // ==========================================================
  // PROTECCION DEL ESTADO
  // ==========================================================

  group('Proteccion de los datos', () {
    test('No se puede modificar la matriz publica', () {
      final Match3Logic game = createGame();

      expect(
        () => game.board.clear(),
        throwsUnsupportedError,
      );
    });

    test('No se pueden modificar las filas publicas', () {
      final Match3Logic game = createGame();

      expect(
        () => game.board[0].clear(),
        throwsUnsupportedError,
      );
    });

    test('Las estadisticas publicas estan protegidas', () {
      final Match3Logic game = createGame();

      expect(
        () {
          game.removedByColor[BallColor.red] = 999;
        },
        throwsUnsupportedError,
      );
    });

    test('Las combinaciones estan protegidas', () {
      final MatchGroup group = MatchGroup(
        color: BallColor.red,
        type: MatchType.three,
        cells: <CellPosition>[
          position(0, 0),
          position(0, 1),
          position(0, 2),
        ],
      );

      expect(
        () => group.cells.clear(),
        throwsUnsupportedError,
      );
    });
  });

  // ==========================================================
  // PRUEBAS DE ESTABILIDAD PROLONGADA
  // ==========================================================

  group('Estabilidad durante partidas prolongadas', () {
    test('100 partidas con 20 jugadas validas cada una', () {
      int totalMoves = 0;

      // Ejecutamos dos mil jugadas utilizando
      // diferentes generadores aleatorios.
      for (int seed = 0; seed < 100; seed++) {
        final Match3Logic game = Match3Logic(
          random: Random(seed),
        );

        try {
          expectStableBoard(game);

          for (int move = 0; move < 20; move++) {
            final int previousScore = game.score;

            final SwapResult result = playHint(game);

            expectValidResult(result);

            expect(
              game.score,
              previousScore + result.totalPoints,
            );

            expectStableBoard(game);

            expect(
              result.comboCount,
              lessThanOrEqualTo(
                Match3Logic.maximumCascades,
              ),
            );

            totalMoves++;
          }

          expect(game.moves, 20);
        } finally {
          game.dispose();
        }
      }

      expect(totalMoves, 2000);
    });

    test('Una partida soporta 500 jugadas consecutivas', () {
      final Match3Logic game = createGame(
        seed: 2026,
      );

      int accumulatedPoints = 0;

      for (int move = 0; move < 500; move++) {
        final SwapResult result = playHint(game);

        expectValidResult(result);
        expectStableBoard(game);

        accumulatedPoints += result.totalPoints;

        expect(game.score, accumulatedPoints);
      }

      expect(game.moves, 500);
      expect(game.score, greaterThan(0));
      expect(game.isFreeMode, isTrue);
      expect(game.levelCompleted, isFalse);
    });
  });
}
