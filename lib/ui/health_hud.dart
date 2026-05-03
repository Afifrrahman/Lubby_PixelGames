import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game/my_game.dart';

class HealthHud extends PositionComponent with HasGameReference<MyGame> {
  HealthHud() : super(position: Vector2(40, 45), priority: 10);

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    final health = game.player.health;
    const maxHealth = 3; 
    
    for (int i = 0; i < maxHealth; i++) {
      final x = i * 45.0; // Jarak antar hati lebih lebar
      final isFull = i < health;
      
      _drawHeart(canvas, Vector2(x, 0), 32, isFull);
    }
  }

  void _drawHeart(Canvas canvas, Vector2 pos, double size, bool isFull) {
    final paint = Paint()
      ..color = isFull ? const Color(0xFFFF4444) : Colors.grey.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    // Grid 7x7 untuk membentuk hati pixel-art yang manis
    final List<List<int>> heartGrid = [
      [0, 1, 1, 0, 1, 1, 0],
      [1, 1, 1, 1, 1, 1, 1],
      [1, 1, 1, 1, 1, 1, 1],
      [1, 1, 1, 1, 1, 1, 1],
      [0, 1, 1, 1, 1, 1, 0],
      [0, 0, 1, 1, 1, 0, 0],
      [0, 0, 0, 1, 0, 0, 0],
    ];

    final pixelSize = size / 7;

    for (int row = 0; row < heartGrid.length; row++) {
      for (int col = 0; col < heartGrid[row].length; col++) {
        if (heartGrid[row][col] == 1) {
          canvas.drawRect(
            Rect.fromLTWH(
              pos.x + col * pixelSize, 
              pos.y + row * pixelSize, 
              pixelSize + 0.5, // Sedikit overlap agar tidak ada celah antar pixel
              pixelSize + 0.5
            ),
            paint,
          );
        }
      }
    }

    // Tambahkan sedikit efek kilauan (highlight) di pojok kiri atas hati agar terlihat 3D
    if (isFull) {
      final highlightPaint = Paint()..color = Colors.white.withOpacity(0.5);
      canvas.drawRect(
        Rect.fromLTWH(pos.x + pixelSize, pos.y + pixelSize, pixelSize, pixelSize),
        highlightPaint,
      );
    }
  }
}
