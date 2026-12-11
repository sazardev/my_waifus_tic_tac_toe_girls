import 'package:flutter/material.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/domain/entities/game_config.dart';
import 'package:my_waifu_playground/domain/entities/game_state.dart';

/// Tablero de juego sobre una superficie plana única.
///
/// Las celdas son tonos sólidos con borde hairline; los estados
/// (victoria, pista, trampa, poder) se distinguen por tinte, no por
/// brillo. Sin animaciones repetitivas por celda: entrada con un solo
/// pulso elástico al colocar la pieza.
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
    const padding = 12.0;
    final cellSize = (maxBoard - padding * 2) / gameState.gridSize;

    return Container(
      padding: const EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppColors.radiusXl),
      ),
      child: SizedBox(
        width: maxBoard - padding * 2,
        height: maxBoard - padding * 2,
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: gameState.gridSize,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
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
              isOracle:
                  gameState.oracleRow == row && gameState.oracleCol == col,
              isSwapSelected:
                  gameState.swapFirstCell != null &&
                  gameState.swapFirstCell![0] == row &&
                  gameState.swapFirstCell![1] == col,
              onTap: () => onCellTap(row, col),
              cellSize: cellSize,
            );
          },
        ),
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
      duration: const Duration(milliseconds: 350),
    );
    if (widget.value != null) _controller.value = 1;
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

    final isPlayer = widget.value == 0;
    final isAI = widget.value == 1;

    // Sin bordes: el estado se lee solo por el tinte de fondo, algo
    // más intenso que en la versión con línea para compensar.
    var bgColor = AppColors.surfaceRaised.withValues(alpha: 0.6);

    if (widget.isWinning) {
      bgColor = AppColors.gold.withValues(alpha: 0.22);
    } else if (widget.isSwapSelected) {
      bgColor = AppColors.gold.withValues(alpha: 0.18);
    } else if (widget.isPeek) {
      bgColor = const Color(0xFF7FB6D9).withValues(alpha: 0.20);
    } else if (widget.isOracle) {
      bgColor = AppColors.success.withValues(alpha: 0.20);
    } else if (widget.isTrick) {
      bgColor = primary.withValues(alpha: 0.16);
    } else if (isAI) {
      bgColor = primary.withValues(alpha: 0.13);
    } else if (isPlayer) {
      bgColor = AppColors.primary.withValues(alpha: 0.11);
    }

    final cellContent = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(child: _buildSymbol(isPlayer, isAI, primary)),
    );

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
      style: TextStyle(fontSize: (widget.cellSize * 0.34).clamp(14.0, 34.0)),
    );
  }

  Widget _buildSymbol(bool isPlayer, bool isAI, Color primary) {
    if (!isPlayer && !isAI) {
      if (widget.powerType != null) return _buildPowerIcon(widget.powerType!);
      if (widget.isTrick) {
        // Punto discreto: marca la casilla-trampa sin parpadeos.
        return Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.75),
            shape: BoxShape.circle,
          ),
        );
      }
      return const SizedBox.shrink();
    }

    final iconSize = (widget.cellSize * 0.46).clamp(20.0, 48.0);

    final symbol = Text(
      isPlayer ? '✕' : '♡',
      style: TextStyle(
        fontSize: iconSize,
        fontWeight: isPlayer ? FontWeight.w800 : FontWeight.w500,
        color: isPlayer ? AppColors.primary : primary,
        height: 1,
      ),
    );

    return ScaleTransition(
      scale: CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
      child: symbol,
    );
  }
}
