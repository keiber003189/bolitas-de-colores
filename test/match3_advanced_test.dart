import 'dart:math';

import 'package:bolitas_de_colores/logic/match3_logic.dart';
import 'package:bolitas_de_colores/models/board_cell.dart';
import 'package:bolitas_de_colores/models/match_group.dart';
import 'package:bolitas_de_colores/models/special_ball_type.dart';
import 'package:bolitas_de_colores/models/swap_result.dart';
import 'package:flutter_test/flutter_test.dart';

// ============================================================
// HERRAMIENTAS PARA LAS PRUEBAS AVANZADAS
// ============================================================

/// Convierte una distribucion de numeros en un tablero.
///
/// Cada numero representa uno de los cinco colores.
/// Cada bolita recibe una identidad diferente.
List<List<BoardCell>> createBoard(
  List<String> distribution,
) {
  int nextId = 0;

  return distribution.map((String row) {
    return row.split('').map((String value) {
      return BoardCell(
        id: nextId++,
        color: BallColor.values[int.parse(value)],
      );
    }).toList();
  }).toList();
}

/// Comprueba una combinacion especial real.
///
/// Primero cargamos un tablero sin combinaciones.
/// Despues intercambiamos dos bolitas vecinas.
///
/// Finalmente verificamos que el motor detecte
/// la figura y genere el poder correspondiente.
void verifyCombination({
  required List<String> distribution,
  required CellPosition from,
  required CellPosition to,
  required MatchType expectedType,
  required SpecialBallType expectedPower,
  required int expectedCells,
}) {
  final Match3Logic game = Match3Logic(
    random: Random(2026),
    initialBoard: createBoard(distribution),
  );

  addTearDown(game.dispose);

  // El tablero debe comenzar completo y estable.
  expect(game.occupiedCells, 36);
  expect(game.findMatches(), isEmpty);
  expect(game.moves, 0);
  expect(game.score, 0);

  // Ejecutamos el intercambio real.
  final SwapResult result = game.swapBalls(
    from,
    to,
  );

  expect(result.isSuccess, isTrue);
  expect(result.cascades, isNotEmpty);
  expect(game.moves, 1);

  // Revisamos la primera explosion.
  final ExplosionResult explosion =
      result.cascades.first.explosion;

  final List<MatchGroup> groups = explosion.groups
      .where(
        (MatchGroup group) =>
            group.type == expectedType,
      )
      .toList();

  // La figura esperada debe existir realmente.
  expect(groups.length, 1);

  final MatchGroup group = groups.single;

  expect(group.count, expectedCells);
  expect(group.generatedPower, expectedPower);

  // El motor debe crear exactamente un poder.
  expect(explosion.transformations.length, 1);

  final BallTransformation transformation =
      explosion.transformations.single;

  expect(
    transformation.after.specialType,
    expectedPower,
  );

  // La bolita transformada conserva su identidad.
  expect(
    transformation.before.id,
    transformation.after.id,
  );

  expect(
    transformation.before.color,
    transformation.after.color,
  );

  expect(transformation.before.isNormal, isTrue);
  expect(transformation.after.isSpecial, isTrue);

  // El poder debe aparecer dentro de la figura.
  expect(
    group.cells.contains(transformation.position),
    isTrue,
  );

  // Una bolita se transforma y las demas explotan.
  expect(
    explosion.removedCount,
    expectedCells - 1,
  );

  // Comprobamos que el poder no desaparezca
  // durante la misma explosion que lo genera.
  expect(
    explosion.removedBalls.any(
      (RemovedBall ball) =>
          ball.ballId == transformation.ballId,
    ),
    isFalse,
  );

  // La gravedad debe rellenar todas las posiciones.
  expect(
    result.cascades.first.gravity.newBallCount,
    explosion.removedCount,
  );

  // Los puntos del resultado deben coincidir.
  expect(game.score, result.totalPoints);

  // Al terminar la jugada el tablero debe estar
  // completo y preparado para continuar jugando.
  expect(game.occupiedCells, 36);
  expect(game.findMatches(), isEmpty);
  expect(game.hasPossibleMoves, isTrue);
  expect(game.isBusy, isFalse);

  // Ninguna bolita puede tener una identidad repetida.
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
// PRUEBAS AVANZADAS
// ============================================================

void main() {
  group('Creacion real de poderes especiales', () {
    // ========================================================
    // CUATRO BOLITAS HORIZONTALES
    // ========================================================

    test('Cuatro horizontales crean un rayo real', () {
      verifyCombination(
        distribution: const <String>[
          '302230',
          '340304',
          '242410',
          '012010',
          '324223',
          '212041',
        ],
        from: const CellPosition(
          row: 3,
          column: 2,
        ),
        to: const CellPosition(
          row: 4,
          column: 2,
        ),
        expectedType: MatchType.horizontalFour,
        expectedPower: SpecialBallType.horizontalRocket,
        expectedCells: 4,
      );
    });

    // ========================================================
    // CUATRO BOLITAS VERTICALES
    // ========================================================

    test('Cuatro verticales crean un rayo real', () {
      verifyCombination(
        distribution: const <String>[
          '302230',
          '340304',
          '242410',
          '012010',
          '324223',
          '212041',
        ],
        from: const CellPosition(
          row: 1,
          column: 4,
        ),
        to: const CellPosition(
          row: 1,
          column: 5,
        ),
        expectedType: MatchType.verticalFour,
        expectedPower: SpecialBallType.verticalRocket,
        expectedCells: 4,
      );
    });

    // ========================================================
    // CINCO BOLITAS EN LINEA
    // ========================================================

    test('Cinco bolitas crean un arcoiris real', () {
      verifyCombination(
        distribution: const <String>[
          '320321',
          '312232',
          '240410',
          '133133',
          '300313',
          '124232',
        ],
        from: const CellPosition(
          row: 3,
          column: 3,
        ),
        to: const CellPosition(
          row: 4,
          column: 3,
        ),
        expectedType: MatchType.fiveOrMore,
        expectedPower: SpecialBallType.rainbow,
        expectedCells: 5,
      );
    });

    // ========================================================
    // CUADRADO MAGICO
    // ========================================================

    test('Un cuadrado crea una mariposa real', () {
      verifyCombination(
        distribution: const <String>[
          '001123',
          '403344',
          '210422',
          '023130',
          '241402',
          '441131',
        ],
        from: const CellPosition(
          row: 3,
          column: 3,
        ),
        to: const CellPosition(
          row: 4,
          column: 3,
        ),
        expectedType: MatchType.square,
        expectedPower: SpecialBallType.butterfly,
        expectedCells: 4,
      );
    });

    // ========================================================
    // FIGURA EN L
    // ========================================================

    test('Una figura en L crea una bomba real', () {
      verifyCombination(
        distribution: const <String>[
          '100411',
          '430410',
          '314244',
          '434313',
          '321243',
          '123021',
        ],
        from: const CellPosition(
          row: 2,
          column: 2,
        ),
        to: const CellPosition(
          row: 2,
          column: 3,
        ),
        expectedType: MatchType.lShape,
        expectedPower: SpecialBallType.bomb,
        expectedCells: 5,
      );
    });

    // ========================================================
    // FIGURA EN T
    // ========================================================

    test('Una figura en T crea una estrella real', () {
      verifyCombination(
        distribution: const <String>[
          '132443',
          '400344',
          '422030',
          '223223',
          '112043',
          '210322',
        ],
        from: const CellPosition(
          row: 3,
          column: 1,
        ),
        to: const CellPosition(
          row: 3,
          column: 2,
        ),
        expectedType: MatchType.tShape,
        expectedPower: SpecialBallType.star,
        expectedCells: 5,
      );
    });
  });
}
