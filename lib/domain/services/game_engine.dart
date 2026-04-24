import 'dart:math';

import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_config.dart';

class GameEngine {
  static const int player = 0;
  static const int ai = 1;

  // ── Win Detection ──────────────────────────────────────────────────────────

  /// Returns a list of winning cells [[row,col], ...] or null if no winner.
  static List<List<int>>? checkWin(
    List<List<int?>> board,
    int gridSize,
    int winLength,
  ) {
    // Rows
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c <= gridSize - winLength; c++) {
        final val = board[r][c];
        if (val == null) continue;
        bool win = true;
        for (int k = 1; k < winLength; k++) {
          if (board[r][c + k] != val) {
            win = false;
            break;
          }
        }
        if (win) return List.generate(winLength, (k) => [r, c + k]);
      }
    }
    // Columns
    for (int c = 0; c < gridSize; c++) {
      for (int r = 0; r <= gridSize - winLength; r++) {
        final val = board[r][c];
        if (val == null) continue;
        bool win = true;
        for (int k = 1; k < winLength; k++) {
          if (board[r + k][c] != val) {
            win = false;
            break;
          }
        }
        if (win) return List.generate(winLength, (k) => [r + k, c]);
      }
    }
    // Diagonals ↘
    for (int r = 0; r <= gridSize - winLength; r++) {
      for (int c = 0; c <= gridSize - winLength; c++) {
        final val = board[r][c];
        if (val == null) continue;
        bool win = true;
        for (int k = 1; k < winLength; k++) {
          if (board[r + k][c + k] != val) {
            win = false;
            break;
          }
        }
        if (win) return List.generate(winLength, (k) => [r + k, c + k]);
      }
    }
    // Diagonals ↙
    for (int r = 0; r <= gridSize - winLength; r++) {
      for (int c = winLength - 1; c < gridSize; c++) {
        final val = board[r][c];
        if (val == null) continue;
        bool win = true;
        for (int k = 1; k < winLength; k++) {
          if (board[r + k][c - k] != val) {
            win = false;
            break;
          }
        }
        if (win) return List.generate(winLength, (k) => [r + k, c - k]);
      }
    }
    return null;
  }

  static bool isDraw(List<List<int?>> board, int gridSize) {
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (board[r][c] == null) return false;
      }
    }
    return true;
  }

  // ── AI Move Selection ──────────────────────────────────────────────────────

  static (int, int) getBestMove(
    List<List<int?>> board,
    int gridSize,
    int winLength,
    Difficulty difficulty,
    Random rng,
  ) {
    switch (difficulty) {
      case Difficulty.easy:
        return _getRandomMove(board, gridSize, rng);
      case Difficulty.normal:
        final depth = gridSize <= 3 ? 6 : (gridSize <= 4 ? 3 : 2);
        return _getMinimaxMove(board, gridSize, winLength, depth, rng);
      case Difficulty.hard:
        final depth = gridSize <= 3 ? 9 : (gridSize <= 4 ? 5 : 3);
        return _getMinimaxMove(board, gridSize, winLength, depth, rng);
    }
  }

  static (int, int) _getRandomMove(
    List<List<int?>> board,
    int gridSize,
    Random rng,
  ) {
    final empty = <(int, int)>[];
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (board[r][c] == null) empty.add((r, c));
      }
    }
    if (empty.isEmpty) return (-1, -1);
    return empty[rng.nextInt(empty.length)];
  }

  static (int, int) _getMinimaxMove(
    List<List<int?>> board,
    int gridSize,
    int winLength,
    int maxDepth,
    Random rng,
  ) {
    int bestScore = -10000;
    final bestMoves = <(int, int)>[];
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (board[r][c] != null) continue;
        board[r][c] = ai;
        final score = _minimax(
          board,
          maxDepth - 1,
          false,
          -10000,
          10000,
          gridSize,
          winLength,
        );
        board[r][c] = null;
        if (score > bestScore) {
          bestScore = score;
          bestMoves
            ..clear()
            ..add((r, c));
        } else if (score == bestScore) {
          bestMoves.add((r, c));
        }
      }
    }
    if (bestMoves.isEmpty) return _getRandomMove(board, gridSize, rng);
    return bestMoves[rng.nextInt(bestMoves.length)];
  }

  static int _minimax(
    List<List<int?>> board,
    int depth,
    bool isMaximizing,
    int alpha,
    int beta,
    int gridSize,
    int winLength,
  ) {
    final winCells = checkWin(board, gridSize, winLength);
    if (winCells != null) {
      final winner = board[winCells[0][0]][winCells[0][1]];
      return winner == ai ? 10 + depth : -10 - depth;
    }
    if (isDraw(board, gridSize)) return 0;
    if (depth == 0) return _evaluateBoard(board, gridSize, winLength);

    if (isMaximizing) {
      int best = -10000;
      outer:
      for (int r = 0; r < gridSize; r++) {
        for (int c = 0; c < gridSize; c++) {
          if (board[r][c] != null) continue;
          board[r][c] = ai;
          best = max(
            best,
            _minimax(board, depth - 1, false, alpha, beta, gridSize, winLength),
          );
          board[r][c] = null;
          alpha = max(alpha, best);
          if (beta <= alpha) break outer;
        }
      }
      return best;
    } else {
      int best = 10000;
      outer:
      for (int r = 0; r < gridSize; r++) {
        for (int c = 0; c < gridSize; c++) {
          if (board[r][c] != null) continue;
          board[r][c] = player;
          best = min(
            best,
            _minimax(board, depth - 1, true, alpha, beta, gridSize, winLength),
          );
          board[r][c] = null;
          beta = min(beta, best);
          if (beta <= alpha) break outer;
        }
      }
      return best;
    }
  }

  static int _evaluateBoard(
    List<List<int?>> board,
    int gridSize,
    int winLength,
  ) {
    int score = 0;
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        for (final dir in [
          [0, 1],
          [1, 0],
          [1, 1],
          [1, -1],
        ]) {
          score += _scoreWindow(
            board,
            r,
            c,
            dir[0],
            dir[1],
            gridSize,
            winLength,
          );
        }
      }
    }
    return score;
  }

  static int _scoreWindow(
    List<List<int?>> board,
    int row,
    int col,
    int dr,
    int dc,
    int gridSize,
    int winLength,
  ) {
    int aiCount = 0, playerCount = 0;
    for (int k = 0; k < winLength; k++) {
      final r = row + dr * k;
      final c = col + dc * k;
      if (r < 0 || r >= gridSize || c < 0 || c >= gridSize) return 0;
      final cell = board[r][c];
      if (cell == ai) {
        aiCount++;
      } else if (cell == player) {
        playerCount++;
      }
    }
    if (aiCount > 0 && playerCount > 0) return 0;
    if (aiCount > 0) return pow(10, aiCount - 1).toInt();
    if (playerCount > 0) return -pow(10, playerCount - 1).toInt();
    return 0;
  }

  // ── Trick Mechanic ─────────────────────────────────────────────────────────

  /// Returns a cell to "suggest" to the player that looks appealing but doesn't
  /// block an AI win or give the player a winning move.
  static (int, int)? getTrickMove(
    List<List<int?>> board,
    int gridSize,
    int winLength,
    Random rng,
  ) {
    final candidates = <(int, int)>[];
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (board[r][c] != null) continue;

        // Would this let the player win? If so, not a trick cell.
        board[r][c] = player;
        final playerWins = checkWin(board, gridSize, winLength) != null;
        board[r][c] = null;
        if (playerWins) continue;

        // Would this block an imminent AI win? If so, skip — bad trick.
        board[r][c] = ai;
        final aiWins = checkWin(board, gridSize, winLength) != null;
        board[r][c] = null;
        if (aiWins) continue;

        candidates.add((r, c));
      }
    }
    if (candidates.isEmpty) return null;
    candidates.shuffle(rng);
    return candidates.first;
  }

  // ── Board Copy ─────────────────────────────────────────────────────────────

  static List<List<int?>> copyBoard(List<List<int?>> board) =>
      board.map((row) => List<int?>.from(row)).toList();

  // ── Power Cells ────────────────────────────────────────────────────────────

  /// Generates random power cells based on difficulty.
  /// Easy → none. Normal → 1-2. Hard → 1-3.
  static Map<String, PowerCellType> generatePowerCells(
    int gridSize,
    Difficulty difficulty,
    Random rng,
  ) {
    if (difficulty == Difficulty.easy) return {};

    final count = difficulty == Difficulty.normal
        ? rng.nextInt(2) +
              1 // 1-2
        : rng.nextInt(3) + 1; // 1-3

    final allCells = <String>[];
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        allCells.add('${r}_$c');
      }
    }
    allCells.shuffle(rng);

    final types = PowerCellType.values;
    final result = <String, PowerCellType>{};
    for (int i = 0; i < count && i < allCells.length; i++) {
      result[allCells[i]] = types[rng.nextInt(types.length)];
    }
    return result;
  }

  /// Removes all adjacent enemy pieces after a bomb cell is claimed.
  /// [claimedBy] is the player who claimed the bomb (0=player, 1=ai).
  static List<List<int?>> applyBombEffect(
    List<List<int?>> board,
    int row,
    int col,
    int gridSize,
    int claimedBy,
  ) {
    final newBoard = copyBoard(board);
    final enemy = claimedBy == player ? ai : player;
    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        final r = row + dr;
        final c = col + dc;
        if (r < 0 || r >= gridSize || c < 0 || c >= gridSize) continue;
        if (newBoard[r][c] == enemy) newBoard[r][c] = null;
      }
    }
    return newBoard;
  }

  /// Finds the best move for the PLAYER (minimizes AI advantage).
  /// Used by Rei's Oracle power to show the player their optimal move.
  static (int, int) getBestPlayerMove(
    List<List<int?>> board,
    int gridSize,
    int winLength,
    Random rng,
  ) {
    int bestScore = 10000;
    final bestMoves = <(int, int)>[];
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (board[r][c] != null) continue;
        board[r][c] = player;
        // After player moves, AI responds (maximizing) — find move that minimizes AI advantage
        final score = _minimax(
          board,
          4,
          true,
          -10000,
          10000,
          gridSize,
          winLength,
        );
        board[r][c] = null;
        if (score < bestScore) {
          bestScore = score;
          bestMoves
            ..clear()
            ..add((r, c));
        } else if (score == bestScore) {
          bestMoves.add((r, c));
        }
      }
    }
    if (bestMoves.isEmpty) return _getRandomMove(board, gridSize, rng);
    return bestMoves[rng.nextInt(bestMoves.length)];
  }

  /// Returns true if [who] can win in exactly one more move.
  static bool hasImmediateThreat(
    List<List<int?>> board,
    int gridSize,
    int winLength,
    int who,
  ) {
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (board[r][c] != null) continue;
        board[r][c] = who;
        final hasWin = checkWin(board, gridSize, winLength) != null;
        board[r][c] = null;
        if (hasWin) return true;
      }
    }
    return false;
  }
}
