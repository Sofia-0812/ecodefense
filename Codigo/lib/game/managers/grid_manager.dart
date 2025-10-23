import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

class GridManager extends PositionComponent with TapCallbacks {
  final void Function(Vector2 cellPosition) onGridTap;

  final Vector2 gridSize; // tamanho total do mapa em tiles (40,23) 
  final double tileSize; // px por tile (32)
  final Vector2 gridOffsetTiles; // onde começa o grid clicável, em tiles (Vector2(6,4))
  final int cellTileSize; // quantos tiles formam uma célula (3)
  final int cols; // número de colunas de células (9)
  final int rows; // número de linhas de células (5)

  Vector2? highlightedCell; // coordenadas da célula (col,row) 
  double highlightAnimation = 0;
  bool isAnimating = false;

  GridManager({
    required this.onGridTap,
    required this.gridSize,
    required this.tileSize,
    required this.gridOffsetTiles,
    required this.cellTileSize,
    required this.cols,
    required this.rows,
  });

  double get cellSizePx => cellTileSize * tileSize;
  double get offsetPxX => gridOffsetTiles.x * tileSize;
  double get offsetPxY => gridOffsetTiles.y * tileSize;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    position = Vector2.zero();
    size = Vector2(gridSize.x * tileSize, gridSize.y * tileSize);
    debugPrint('GridManager onLoad: position=$position size=$size');
  }

  // Converte uma posição local (pixels, event.localPosition) para célula (col,row),
  // ou retorna null se fora da área clicável.
  Vector2? _localPosToCell(Vector2 localPos) {
    final lx = localPos.x;
    final ly = localPos.y;

    // Ajusta com offset em pixels
    final relX = lx - offsetPxX;
    final relY = ly - offsetPxY;

    if (relX < 0 || relY < 0) return null;

    final col = (relX / cellSizePx).floor();
    final row = (relY / cellSizePx).floor();

    if (col < 0 || col >= cols || row < 0 || row >= rows) return null;

    return Vector2(col.toDouble(), row.toDouble());
  }

  // Retorna a posição em pixels da célula (col,row) relativa ao componente.
  Rect cellRectPx(int col, int row) {
    final x = offsetPxX + col * cellSizePx;
    final y = offsetPxY + row * cellSizePx;
    return Rect.fromLTWH(x, y, cellSizePx, cellSizePx);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isAnimating) {
      highlightAnimation += dt * 8;
      if (highlightAnimation >= 1) {
        highlightAnimation = 0;
        isAnimating = false;
        highlightedCell = null;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (highlightedCell != null && isAnimating) {
      final cellX = highlightedCell!.x.toInt();
      final cellY = highlightedCell!.y.toInt();
      final rect = cellRectPx(cellX, cellY);

      final opacity = highlightAnimation < 0.5
          ? highlightAnimation * 2
          : (1 - highlightAnimation) * 2;

      final paint = Paint()
        ..color =  Colors.white.withValues(alpha: opacity * 0.6)
        ..style = PaintingStyle.fill;

      canvas.drawRect(rect, paint);

      final borderPaint = Paint()
        ..color = Colors.white.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawRect(rect, borderPaint);
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    final local = event.localPosition;

    final cell = _localPosToCell(local);
    debugPrint('Click local: $local -> cell: $cell');

    if (cell != null) {
      // Guarda e anima
      highlightedCell = Vector2(cell.x.toDouble(), cell.y.toDouble());
      highlightAnimation = 0;
      isAnimating = true;

      // Chama o callback com coordenadas de célula (col, row)
      onGridTap(Vector2(cell.x.toDouble(), cell.y.toDouble()));
    }
  }
}
