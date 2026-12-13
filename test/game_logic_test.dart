import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:bolitas_de_colores/config/game_config.dart';
import 'package:bolitas_de_colores/logic/game_logic.dart';
import 'package:bolitas_de_colores/models/difficulty.dart';
import 'package:bolitas_de_colores/models/game_move.dart';

/// Pruebas automatizadas del motor de Bolitas de Colores.
///
/// Estas pruebas comprueban que las reglas del juego
/// funcionen correctamente antes de generar el APK.
void main() {
  // ==========================================================
  // PRUEBAS DE LOS MODELOS
  // ==========================================================

  group('Modelo de movimientos', () {
    test('Un movimiento puede invertirse correctamente', () {
      const GameMove move = GameMove(
        row: 2,
        steps: 3,
      );

      expect(move.inverse.row, 2);
      expect(move.inverse.steps, -3);
      expect(move.inverse.inverse, move);
    });

    test('La direccion derecha se identifica correctamente', () {
      const GameMove move = GameMove(
        row: 0,
        steps: 2,
      );

      expect(move.isRight, isTrue);
      expect(move.distance, 2);
      expect(move.directionLabel, 'derecha');
      expect(move.arrow, '▶');
    });

    test('La direccion izquierda se identifica correctamente', () {
      const GameMove move = GameMove(
        row: 0,
        steps: -2,
      );

      expect(move.isRight, isFalse);
      expect(move.distance, 2);
      expect(move.directionLabel, 'izquierda');
      expect(move.arrow, '◀');
    });

    test('Dos movimientos iguales tienen el mismo hash', () {
      const GameMove first = GameMove(
        row: 1,
        steps: 2,
      );

      const GameMove second = GameMove(
        row: 1,
        steps: 2,
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
    });
  });

  // ==========================================================
  // PRUEBAS DE DIFICULTAD
  // ==========================================================

  group('Niveles de dificultad', () {
    test('Facil utiliza entre 3 y 4 mezclas', () {
      expect(Difficulty.easy.minimumScrambles, 3);
      expect(Difficulty.easy.maximumScrambles, 4);
    });

    test('Normal utiliza entre 8 y 12 mezclas', () {
      expect(Difficulty.normal.minimumScrambles, 8);
      expect(Difficulty.normal.maximumScrambles, 12);
    });

    test('Dificil utiliza entre 15 y 25 mezclas', () {
      expect(Difficulty.hard.minimumScrambles, 15);
      expect(Difficulty.hard.maximumScrambles, 25);
    });
  });

  // ==========================================================
  // PRUEBAS DE GENERACION DE PARTIDAS
  // ==========================================================

  group('Generacion del tablero', () {
    test('El tablero contiene exactamente 25 bolitas', () {
      final GameLogic game = GameLogic(
        random: Random(1),
      );

      addTearDown(game.dispose);

      expect(game.board.length, GameConfig.rows);

      for (final List<int> row in game.board) {
        expect(row.length, GameConfig.columns);
      }

      final int total = game.board.fold<int>(
        0,
        (int sum, List<int> row) => sum + row.length,
      );

      expect(total, 25);
    });

    test('Cada fila contiene los cinco colores diferentes', () {
      final GameLogic game = GameLogic(
        random: Random(2),
      );

      addTearDown(game.dispose);

      for (final List<int> row in game.board) {
        expect(
          row.toSet(),
          equals(<int>{0, 1, 2, 3, 4}),
        );
      }
    });

    test('Cada color aparece exactamente cinco veces', () {
      final GameLogic game = GameLogic(
        random: Random(3),
      );

      addTearDown(game.dispose);

      final List<int> allBalls = game.board
          .expand((List<int> row) => row)
          .toList();

      for (int color = 0; color < 5; color++) {
        final int count = allBalls
            .where((int ball) => ball == color)
            .length;

        expect(count, 5);
      }
    });

    test('Una partida nueva no comienza resuelta', () {
      final GameLogic game = GameLogic(
        random: Random(4),
      );

      addTearDown(game.dispose);

      expect(game.isSolved(), isFalse);
      expect(game.won, isFalse);
      expect(game.moves, 0);
    });

    // Probamos 100 partidas diferentes por dificultad.
    for (final Difficulty difficulty in Difficulty.values) {
      test(
        '${difficulty.label}: 100 mezclas validas',
        () {
          final GameLogic game = GameLogic(
            random: Random(100),
            difficulty: difficulty,
          );

          addTearDown(game.dispose);

          for (int attempt = 0; attempt < 100; attempt++) {
            game.newGame(difficulty: difficulty);

            expect(game.isSolved(), isFalse);
            expect(game.won, isFalse);
            expect(game.moves, 0);

            expect(
              game.scrambleHistory.length,
              inInclusiveRange(
                difficulty.minimumScrambles,
                difficulty.maximumScrambles,
              ),
            );

            for (final GameMove move
                in game.scrambleHistory) {
              expect(
                move.row,
                inInclusiveRange(0, 4),
              );

              expect(
                move.distance,
                inInclusiveRange(1, 4),
              );
            }

            for (final List<int> row in game.board) {
              expect(
                row.toSet(),
                equals(<int>{0, 1, 2, 3, 4}),
              );
            }
          }
        },
      );
    }
  });

  // ==========================================================
  // PRUEBAS DE MOVIMIENTOS CIRCULARES
  // ==========================================================

  group('Movimientos circulares', () {
    test('Mover a la derecha conserva todas las bolitas', () {
      final GameLogic game = GameLogic(
        random: Random(5),
      );

      addTearDown(game.dispose);

      final List<int> before =
          List<int>.of(game.board[0]);

      expect(game.moveRight(0), isTrue);

      expect(
        game.board[0],
        equals(<int>[
          before[4],
          before[0],
          before[1],
          before[2],
          before[3],
        ]),
      );

      expect(game.moves, 1);
    });

    test('Mover a la izquierda es circular', () {
      final GameLogic game = GameLogic(
        random: Random(6),
      );

      addTearDown(game.dispose);

      final List<int> before =
          List<int>.of(game.board[0]);

      expect(game.moveLeft(0), isTrue);

      expect(
        game.board[0],
        equals(<int>[
          before[1],
          before[2],
          before[3],
          before[4],
          before[0],
        ]),
      );

      expect(game.moves, 1);
    });

    test('Un desplazamiento multiple cuenta como uno', () {
      final GameLogic game = GameLogic(
        random: Random(7),
      );

      addTearDown(game.dispose);

      final List<int> before =
          List<int>.of(game.board[0]);

      expect(game.moveRow(0, 3), isTrue);

      expect(
        game.board[0],
        equals(<int>[
          before[2],
          before[3],
          before[4],
          before[0],
          before[1],
        ]),
      );

      expect(game.moves, 1);
    });

    test('Mover una fila no altera las otras filas', () {
      final GameLogic game = GameLogic(
        random: Random(8),
      );

      addTearDown(game.dispose);

      final List<List<int>> before = game.board;

      game.moveRight(2);

      for (int row = 0; row < 5; row++) {
        if (row != 2) {
          expect(
            game.board[row],
            equals(before[row]),
          );
        }
      }
    });

    test('Los movimientos invalidos son rechazados', () {
      final GameLogic game = GameLogic(
        random: Random(9),
      );

      addTearDown(game.dispose);

      final List<List<int>> before = game.board;

      expect(game.moveRow(-1, 1), isFalse);
      expect(game.moveRow(5, 1), isFalse);
      expect(game.moveRow(0, 0), isFalse);
      expect(game.moveRow(0, 5), isFalse);
      expect(game.moveRow(0, -5), isFalse);
      expect(game.moveRow(0, 10), isFalse);

      expect(game.moves, 0);
      expect(game.board, equals(before));
    });
  });

  // ==========================================================
  // PRUEBAS DE DESHACER
  // ==========================================================

  group('Deshacer movimientos', () {
    test('Deshacer recupera la posicion anterior', () {
      final GameLogic game = GameLogic(
        random: Random(10),
      );

      addTearDown(game.dispose);

      final List<List<int>> before = game.board;

      game.moveRow(2, 3);

      expect(game.moves, 1);
      expect(game.canUndo, isTrue);

      expect(game.undo(), isTrue);

      expect(game.board, equals(before));
      expect(game.moves, 0);
      expect(game.canUndo, isFalse);
    });

    test('Deshacer sin historial no modifica nada', () {
      final GameLogic game = GameLogic(
        random: Random(11),
      );

      addTearDown(game.dispose);

      final List<List<int>> before = game.board;

      expect(game.undo(), isFalse);
      expect(game.board, equals(before));
      expect(game.moves, 0);
    });
  });

  // ==========================================================
  // PRUEBAS DE REINICIO
  // ==========================================================

  group('Reinicio y nueva partida', () {
    test('Reiniciar recupera exactamente la mezcla original', () {
      final GameLogic game = GameLogic(
        random: Random(12),
      );

      addTearDown(game.dispose);

      final List<List<int>> before = game.board;
      final List<GameMove> history = game.scrambleHistory;

      game.moveRight(0);
      game.moveLeft(1);
      game.requestHint();

      game.restart();

      expect(game.board, equals(before));
      expect(game.scrambleHistory, equals(history));
      expect(game.moves, 0);
      expect(game.elapsedSeconds, 0);
      expect(game.formattedTime, '00:00');
      expect(game.won, isFalse);
      expect(game.activeHint, isNull);
      expect(game.canUndo, isFalse);
    });

    test('Una partida nueva limpia el historial anterior', () {
      final GameLogic game = GameLogic(
        random: Random(13),
      );

      addTearDown(game.dispose);

      game.moveRight(0);
      game.requestHint();

      game.newGame(
        difficulty: Difficulty.hard,
      );

      expect(game.difficulty, Difficulty.hard);
      expect(game.moves, 0);
      expect(game.elapsedSeconds, 0);
      expect(game.playerHistory, isEmpty);
      expect(game.activeHint, isNull);
      expect(game.won, isFalse);
      expect(game.isSolved(), isFalse);

      expect(
        game.scrambleHistory.length,
        inInclusiveRange(15, 25),
      );
    });
  });

  // ==========================================================
  // PRUEBAS DEL SISTEMA DE PISTAS
  // ==========================================================

  group('Sistema de pistas', () {
    test('Solicitar una pista no mueve las bolitas', () {
      final GameLogic game = GameLogic(
        random: Random(14),
      );

      addTearDown(game.dispose);

      final List<List<int>> before = game.board;

      final GameMove? hint = game.requestHint();

      expect(hint, isNotNull);
      expect(game.activeHint, hint);
      expect(game.board, equals(before));
      expect(game.moves, 0);
    });

    test('Mover una fila limpia la pista anterior', () {
      final GameLogic game = GameLogic(
        random: Random(15),
      );

      addTearDown(game.dispose);

      final GameMove hint = game.requestHint()!;

      expect(game.activeHint, isNotNull);

      game.moveRow(hint.row, hint.steps);

      expect(game.activeHint, isNull);
    });

    test('Una pista puede ocultarse sin mover el tablero', () {
      final GameLogic game = GameLogic(
        random: Random(16),
      );

      addTearDown(game.dispose);

      final List<List<int>> before = game.board;

      game.requestHint();
      game.clearHint();

      expect(game.activeHint, isNull);
      expect(game.board, equals(before));
      expect(game.moves, 0);
    });
  });

  // ==========================================================
  // GARANTIA DE SOLUCION
  // ==========================================================

  group('Garantia de solucion', () {
    // Probamos 300 partidas adicionales.
    // Invertimos todos los movimientos de mezcla.
    for (final Difficulty difficulty in Difficulty.values) {
      test(
        '${difficulty.label}: 100 mezclas reversibles',
        () {
          final GameLogic game = GameLogic(
            random: Random(200),
            difficulty: difficulty,
          );

          addTearDown(game.dispose);

          for (int attempt = 0; attempt < 100; attempt++) {
            game.newGame(difficulty: difficulty);

            final List<GameMove> reverseHistory =
                game.scrambleHistory.reversed.toList();

            for (final GameMove move in reverseHistory) {
              // El jugador puede ganar antes de terminar
              // de invertir toda la mezcla.
              if (game.won) {
                break;
              }

              final GameMove inverse = move.inverse;

              expect(
                game.moveRow(
                  inverse.row,
                  inverse.steps,
                ),
                isTrue,
              );
            }

            expect(
              game.isSolved(),
              isTrue,
              reason: 'La mezcla debe ser reversible.',
            );

            expect(game.won, isTrue);
            expect(game.completedColumns.length, 5);
          }
        },
      );
    }

    // Probamos otras 300 partidas siguiendo las pistas.
    for (final Difficulty difficulty in Difficulty.values) {
      test(
        '${difficulty.label}: 100 partidas con pistas',
        () {
          final GameLogic game = GameLogic(
            random: Random(300),
            difficulty: difficulty,
          );

          addTearDown(game.dispose);

          for (int attempt = 0; attempt < 100; attempt++) {
            game.newGame(difficulty: difficulty);

            int attempts = 0;

            // Alineando las filas con el desplazamiento
            // mas frecuente, bastan como maximo 4
            // movimientos de una o varias posiciones.
            while (!game.won && attempts < 4) {
              final GameMove? hint = game.calculateHint();

              expect(hint, isNotNull);

              expect(
                game.moveRow(
                  hint!.row,
                  hint.steps,
                ),
                isTrue,
              );

              attempts++;
            }

            expect(game.won, isTrue);
            expect(game.isSolved(), isTrue);
            expect(game.moves, lessThanOrEqualTo(4));
          }
        },
      );
    }

    // Comprobamos que las pistas sigan funcionando
    // despues de movimientos arbitrarios del jugador.
    for (final Difficulty difficulty in Difficulty.values) {
      test(
        '${difficulty.label}: pistas despues de jugar',
        () {
          final Random random = Random(400);

          final GameLogic game = GameLogic(
            random: Random(401),
            difficulty: difficulty,
          );

          addTearDown(game.dispose);

          for (int attempt = 0; attempt < 100; attempt++) {
            game.newGame(difficulty: difficulty);

            for (int move = 0; move < 10; move++) {
              if (game.won) {
                break;
              }

              final int row = random.nextInt(5);
              final int distance = 1 + random.nextInt(4);
              final int direction =
                  random.nextBool() ? 1 : -1;

              game.moveRow(
                row,
                distance * direction,
              );
            }

            int hintAttempts = 0;

            while (!game.won && hintAttempts < 4) {
              final GameMove? hint = game.calculateHint();

              expect(hint, isNotNull);

              game.moveRow(
                hint!.row,
                hint.steps,
              );

              hintAttempts++;
            }

            expect(game.won, isTrue);
            expect(game.isSolved(), isTrue);
          }
        },
      );
    }
  });

  // ==========================================================
  // PRUEBAS DE VICTORIA
  // ==========================================================

  group('Deteccion de victoria', () {
    test('La victoria completa las cinco columnas', () {
      final GameLogic game = GameLogic(
        random: Random(17),
      );

      addTearDown(game.dispose);

      int attempts = 0;

      while (!game.won && attempts < 4) {
        final GameMove hint = game.calculateHint()!;

        game.moveRow(
          hint.row,
          hint.steps,
        );

        attempts++;
      }

      expect(game.won, isTrue);
      expect(game.isSolved(), isTrue);

      expect(
        game.completedColumns,
        equals(<int>{0, 1, 2, 3, 4}),
      );

      for (int column = 0; column < 5; column++) {
        expect(game.isColumnComplete(column), isTrue);
      }
    });

    test('Despues de ganar se bloquean los movimientos', () {
      final GameLogic game = GameLogic(
        random: Random(18),
      );

      addTearDown(game.dispose);

      for (int attempt = 0;
          attempt < 4 && !game.won;
          attempt++) {
        final GameMove hint = game.calculateHint()!;

        game.moveRow(
          hint.row,
          hint.steps,
        );
      }

      expect(game.won, isTrue);

      final int moves = game.moves;
      final List<List<int>> before = game.board;

      expect(game.moveRight(0), isFalse);
      expect(game.moveLeft(1), isFalse);
      expect(game.calculateHint(), isNull);

      expect(game.moves, moves);
      expect(game.board, equals(before));
    });

    test('Deshacer despues de ganar permite continuar', () {
      final GameLogic game = GameLogic(
        random: Random(19),
      );

      addTearDown(game.dispose);

      for (int attempt = 0;
          attempt < 4 && !game.won;
          attempt++) {
        final GameMove hint = game.calculateHint()!;

        game.moveRow(
          hint.row,
          hint.steps,
        );
      }

      expect(game.won, isTrue);
      expect(game.undo(), isTrue);
      expect(game.won, isFalse);
      expect(game.isSolved(), isFalse);
    });

    test('Las columnas inexistentes son rechazadas', () {
      final GameLogic game = GameLogic(
        random: Random(20),
      );

      addTearDown(game.dispose);

      expect(game.isColumnComplete(-1), isFalse);
      expect(game.isColumnComplete(5), isFalse);
    });
  });

  // ==========================================================
  // PROTECCION DEL ESTADO INTERNO
  // ==========================================================

  group('Proteccion de datos del juego', () {
    test('La matriz publica no se puede modificar', () {
      final GameLogic game = GameLogic(
        random: Random(21),
      );

      addTearDown(game.dispose);

      expect(
        () => game.board[0][0] = 99,
        throwsUnsupportedError,
      );

      expect(
        () => game.board.add(<int>[0, 1, 2, 3, 4]),
        throwsUnsupportedError,
      );
    });

    test('El historial de mezcla esta protegido', () {
      final GameLogic game = GameLogic(
        random: Random(22),
      );

      addTearDown(game.dispose);

      expect(
        () => game.scrambleHistory.clear(),
        throwsUnsupportedError,
      );
    });

    test('El historial del jugador esta protegido', () {
      final GameLogic game = GameLogic(
        random: Random(23),
      );

      addTearDown(game.dispose);

      game.moveRight(0);

      expect(
        () => game.playerHistory.clear(),
        throwsUnsupportedError,
      );
    });

    test('La combinacion inicial esta protegida', () {
      final GameLogic game = GameLogic(
        random: Random(24),
      );

      addTearDown(game.dispose);

      expect(
        () => game.initialBoard[0][0] = 99,
        throwsUnsupportedError,
      );
    });
  });

  // ==========================================================
  // PRUEBAS DEL CRONOMETRO
  // ==========================================================

  group('Cronometro', () {
    test('Una partida nueva comienza en cero segundos', () {
      final GameLogic game = GameLogic(
        random: Random(25),
      );

      addTearDown(game.dispose);

      expect(game.elapsedSeconds, 0);
      expect(game.formattedTime, '00:00');
    });

    test('El cronometro avanza y puede pausarse', () async {
      final GameLogic game = GameLogic(
        random: Random(26),
      );

      addTearDown(game.dispose);

      // Comenzamos con una partida valida y realizamos
      // un movimiento que no produzca la victoria.
      bool started = false;

      for (int row = 0; row < 5; row++) {
        game.restart();
        game.moveRight(row);

        if (!game.won) {
          started = true;
          break;
        }
      }

      expect(started, isTrue);

      await Future<void>.delayed(
        const Duration(milliseconds: 1200),
      );

      expect(game.elapsedSeconds, greaterThanOrEqualTo(1));

      game.pauseTimer();

      final int pausedTime = game.elapsedSeconds;

      await Future<void>.delayed(
        const Duration(milliseconds: 1100),
      );

      expect(game.elapsedSeconds, pausedTime);

      game.resumeTimer();

      await Future<void>.delayed(
        const Duration(milliseconds: 1200),
      );

      expect(
        game.elapsedSeconds,
        greaterThan(pausedTime),
      );

      game.restart();

      expect(game.elapsedSeconds, 0);
      expect(game.formattedTime, '00:00');
    });
  });
}
