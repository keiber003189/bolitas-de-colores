import 'dart:math';

import 'package:bolitas_de_colores/logic/match3_logic.dart';
import 'package:bolitas_de_colores/models/board_cell.dart';
import 'package:bolitas_de_colores/models/match_group.dart';
import 'package:bolitas_de_colores/models/special_ball_type.dart';
import 'package:bolitas_de_colores/models/swap_result.dart';
import 'package:flutter_test/flutter_test.dart';

// ============================================================
// GENERADOR ALEATORIO CONTROLADO
// ============================================================

/// Permite controlar los colores de las primeras bolitas
/// que aparecen despues de una explosion.
///
/// Cuando termina la secuencia, utiliza un generador
/// aleatorio normal con una semilla reproducible.
class ControlledRandom implements Random {
  final List<int> values;

  final Random _fallback = Random(2026);

  int _index = 0;

  ControlledRandom(this.values);

  @override
  int nextInt(int max) {
    if (_index < values.length) {
      return values[_index++] % max;
    }

    return _fallback.nextInt(max);
  }

  @override
  double nextDouble() {
    return _fallback.nextDouble();
  }

  @override
  bool nextBool() {
    return _fallback.nextBool();
  }
}

// ============================================================
// GENERADOR PARA PROBAR EL TABLERO DE RESPALDO
// ============================================================

/// Fuerza la generacion de tableros sin combinaciones
/// iniciales, pero tambien sin movimientos posibles.
///
/// El motor debera agotar sus intentos normales
/// y utilizar el tablero de respaldo.
class DeadBoardRandom implements Random {
  int calls = 0;

  final Random _fallback = Random(2026);

  @override
  int nextInt(int max) {
    final int index = calls++;

    const int attempts =
        Match3Logic.maximumGenerationAttempts *
        Match3Logic.rows *
        Match3Logic.columns;

    if (index < attempts) {
      final int cell = index % 36;

      final int row = cell ~/ 6;
      final int column = cell % 6;

      return ((row + column * 2) % 5) % max;
    }

    return _fallback.nextInt(max);
  }

  @override
  double nextDouble() {
    return _fallback.nextDouble();
  }

  @override
  bool nextBool() {
    return _fallback.nextBool();
  }
}

// ============================================================
// HERRAMIENTAS PARA LAS PRUEBAS
// ============================================================

/// Convierte numeros en bolitas con identidades unicas.
List<List<BoardCell>> buildBoard(
  List<String> distribution,
) {
  int id = 0;

  return distribution.map((String row) {
    return row.split('').map((String value) {
      return BoardCell(
        id: id++,
        color: BallColor.values[int.parse(value)],
      );
    }).toList();
  }).toList();
}

/// Comprueba que el tablero este listo para jugar.
void expectReadyBoard(Match3Logic game) {
  expect(game.occupiedCells, 36);
  expect(game.findMatches(), isEmpty);
  expect(game.hasPossibleMoves, isTrue);
  expect(game.isBusy, isFalse);

  final Set<int> ids = <int>{};

  for (final List<BoardCell?> row in game.board) {
    for (final BoardCell? ball in row) {
      expect(ball, isNotNull);
      expect(ids.add(ball!.id), isTrue);
    }
  }

  expect(ids.length, 36);
}

// ============================================================
// PRUEBAS
// ============================================================

void main() {
  group('Combinaciones especiales en cascada', () {
    test('Una cruz real genera una bomba', () {
      final Match3Logic game = Match3Logic(
        random: ControlledRandom(<int>[4, 4, 4]),
        initialBoard: buildBoard(
          const <String>[
            '223033',
            '343404',
            '400300',
            '332031',
            '324241',
            '433003',
          ],
        ),
      );

      addTearDown(game.dispose);

      expectReadyBoard(game);

      final SwapResult result = game.swapBalls(
        const CellPosition(row: 0, column: 3),
        const CellPosition(row: 0, column: 4),
      );

      expect(result.isSuccess, isTrue);

      // La primera explosion produce nuevas bolitas.
      // La segunda debe formar una cruz.
      expect(
        result.cascades.length,
        greaterThanOrEqualTo(2),
      );

      final ExplosionResult second =
          result.cascades[1].explosion;

      final MatchGroup cross = second.groups.firstWhere(
        (MatchGroup group) =>
            group.type == MatchType.cross,
      );

      expect(cross.count, 5);

      expect(
        cross.generatedPower,
        SpecialBallType.bomb,
      );

      expect(
        second.transformations.any(
          (BallTransformation transformation) =>
              transformation.after.specialType ==
              SpecialBallType.bomb,
        ),
        isTrue,
      );

      expect(second.multiplier, 2);
      expect(game.score, result.totalPoints);

      expectReadyBoard(game);
    });

    test('Seis bolitas en linea generan un arcoiris', () {
      final Match3Logic game = Match3Logic(
        random: ControlledRandom(<int>[1, 1, 1]),
        initialBoard: buildBoard(
          const <String>[
            '234110',
            '433120',
            '214201',
            '012211',
            '201144',
            '133140',
          ],
        ),
      );

      addTearDown(game.dispose);

      expectReadyBoard(game);

      final SwapResult result = game.swapBalls(
        const CellPosition(row: 1, column: 3),
        const CellPosition(row: 1, column: 4),
      );

      expect(result.isSuccess, isTrue);

      expect(
        result.cascades.length,
        greaterThanOrEqualTo(2),
      );

      final ExplosionResult second =
          result.cascades[1].explosion;

      final MatchGroup rainbow = second.groups.firstWhere(
        (MatchGroup group) =>
            group.type == MatchType.fiveOrMore,
      );

      // Verificamos que una columna tenga realmente
      // seis bolitas dentro de la combinacion.
      bool containsSix = false;

      for (int column = 0; column < 6; column++) {
        final int count = rainbow.cells.where(
          (CellPosition cell) =>
              cell.column == column,
        ).length;

        if (count == 6) {
          containsSix = true;
        }
      }

      expect(containsSix, isTrue);

      expect(
        second.transformations.any(
          (BallTransformation transformation) =>
              transformation.after.specialType ==
              SpecialBallType.rainbow,
        ),
        isTrue,
      );

      expect(game.score, result.totalPoints);

      expectReadyBoard(game);
    });
  });

  // ==========================================================
  // TABLERO DE RESPALDO
  // ==========================================================

  group('Generacion del tablero de respaldo', () {
    test('El respaldo funciona tras agotar los intentos', () {
      final DeadBoardRandom random = DeadBoardRandom();

      final Match3Logic game = Match3Logic(
        random: random,
      );

      addTearDown(game.dispose);

      // Confirmamos que se agotaron los intentos
      // de generacion aleatoria normal.
      expect(
        random.calls,
        greaterThanOrEqualTo(
          Match3Logic.maximumGenerationAttempts * 36,
        ),
      );

      // El tablero de respaldo debe estar completo,
      // sin grupos iniciales y con una jugada valida.
      expectReadyBoard(game);

      final BallSwap? hint = game.calculateHint();

      expect(hint, isNotNull);

      final SwapResult result = game.swapBalls(
        hint!.from,
        hint.to,
      );

      expect(result.isSuccess, isTrue);
      expect(result.totalPoints, greaterThan(0));
      expect(game.moves, 1);

      expectReadyBoard(game);
    });
  });
}
