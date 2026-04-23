import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_config.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_state.dart';

class GameBoardWidget extends StatelessWidget {
  final GameState gameState;
  final void Function(int row, int col) onCellTap;

  const GameBoardWidget({
    super.key,
    required this.gameState,
    required this.onCellTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final maxBoard = (size.shortestSide * 0.9).clamp(200.0, 540.0);
    final cellSize = maxBoard / gameState.gridSize;

    return SizedBox(
      width: maxBoard,
      height: maxBoard,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: gameState.gridSize,
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
        ),
        itemCount: gameState.gridSize * gameState.gridSize,
        itemBuilder: (context, index) {
          final row = index ~/ gameState.gridSize;
          final col = index % gameState.gridSize;
          return _BoardCell(
            value: gameState.board[row][col],
            waifu: gameState.primaryWaifu,
            isWinning: _isWinningCell(row, col),
            isTrick: gameState.trickRow == row && gameState.trickCol == col,
            powerType: gameState.powerCells['${row}_$col'],
            isPeek: gameState.peekRow == row && gameState.peekCol == col,
            isOracle: gameState.oracleRow == row && gameState.oracleCol == col,
            isSwapSelected:
                gameState.swapFirstCell != null &&
                gameState.swapFirstCell![0] == row &&
                gameState.swapFirstCell![1] == col,
            onTap: () => onCellTap(row, col),
            cellSize: cellSize,
          );
        },
      ),
    );
  }

  bool _isWinningCell(int row, int col) {
    final cells = gameState.winningCells;
    if (cells == null) return false;
    return cells.any((c) => c[0] == row && c[1] == col);
  }
}

class _BoardCell extends StatefulWidget {
  final int? value;
  final dynamic waifu;
  final bool isWinning;
  final bool isTrick;
  final PowerCellType? powerType;
  final bool isPeek;
  final bool isOracle;
  final bool isSwapSelected;
  final VoidCallback onTap;
  final double cellSize;

  const _BoardCell({
    required this.value,
    required this.waifu,
    required this.isWinning,
    required this.isTrick,
    this.powerType,
    this.isPeek = false,
    this.isOracle = false,
    this.isSwapSelected = false,
    required this.onTap,
    required this.cellSize,
  });

  @override
  State<_BoardCell> createState() => _BoardCellState();
}

class _BoardCellState extends State<_BoardCell>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    if (widget.value != null) _controller.forward();
  }

  @override
  void didUpdateWidget(_BoardCell old) {
    super.didUpdateWidget(old);
    if (widget.value != null && old.value == null) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = widget.waifu.primaryColor as Color;
    final accent = widget.waifu.accentColor as Color;

    final isPlayer = widget.value == 0;
    final isAI = widget.value == 1;

    Color borderColor = Colors.white.withAlpha(20);
    Color bgColor = Colors.white.withAlpha(8);

    if (widget.isWinning) {
      borderColor = const Color(0xFFFFD700);
      bgColor = const Color(0x33FFD700);
    } else if (widget.isSwapSelected) {
      borderColor = const Color(0xFFFFD700);
      bgColor = const Color(0x22FFD700);
    } else if (widget.isPeek) {
      borderColor = const Color(0x994FC3F7);
      bgColor = const Color(0x224FC3F7);
    } else if (widget.isOracle) {
      borderColor = const Color(0x9966C7A5);
      bgColor = const Color(0x2266C7A5);
    } else if (widget.isTrick) {
      borderColor = primary;
      bgColor = primary.withAlpha(20);
    } else if (isAI) {
      borderColor = primary.withAlpha(100);
      bgColor = primary.withAlpha(15);
    } else if (isPlayer) {
      borderColor = const Color(0x66FF8FAB);
      bgColor = const Color(0x12FF8FAB);
    }

    Widget cellContent = Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Center(child: _buildSymbol(isPlayer, isAI, primary, accent)),
    );

    if (widget.isTrick && widget.value == null) {
      cellContent = cellContent
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .shimmer(
            color: primary.withAlpha(80),
            duration: const Duration(milliseconds: 800),
          );
    }

    if (widget.isWinning) {
      cellContent = cellContent
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .shimmer(
            color: const Color(0xFFFFD700),
            duration: const Duration(milliseconds: 600),
          );
    }

    return GestureDetector(
      onTap: (widget.value == null && widget.powerType != PowerCellType.locked)
          ? widget.onTap
          : null,
      child: cellContent,
    );
  }

  Widget _buildPowerIcon(PowerCellType type) {
    final icon = switch (type) {
      PowerCellType.bomb => '💣',
      PowerCellType.star => '⭐',
      PowerCellType.locked => '🔒',
      PowerCellType.waifuFavor => '💕',
    };
    return Text(
          icon,
          style: TextStyle(
            fontSize: (widget.cellSize * 0.35).clamp(14.0, 36.0),
          ),
        )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scale(
          begin: const Offset(0.85, 0.85),
          end: const Offset(1.1, 1.1),
          duration: const Duration(milliseconds: 900),
        );
  }

  Widget _buildSymbol(bool isPlayer, bool isAI, Color primary, Color accent) {
    if (!isPlayer && !isAI) {
      // Show power cell icon for empty cells
      if (widget.powerType != null) return _buildPowerIcon(widget.powerType!);
      return const SizedBox.shrink();
    }

    final iconSize = (widget.cellSize * 0.5).clamp(20.0, 52.0);

    Widget symbol;
    if (isPlayer) {
      symbol = Text(
        '✕',
        style: TextStyle(
          fontSize: iconSize,
          fontWeight: FontWeight.w900,
          color: const Color(0xFFFF8FAB),
          shadows: [
            Shadow(
              color: const Color(0xFFFF8FAB).withAlpha(120),
              blurRadius: 8,
            ),
          ],
        ),
      );
    } else {
      symbol = Text(
        '♡',
        style: TextStyle(
          fontSize: iconSize,
          fontWeight: FontWeight.w900,
          color: primary,
          shadows: [Shadow(color: primary.withAlpha(150), blurRadius: 8)],
        ),
      );
    }

    return ScaleTransition(
      scale: CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
      child: symbol,
    );
  }
}
