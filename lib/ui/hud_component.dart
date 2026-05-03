import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game/my_game.dart';

class HudComponent extends PositionComponent with HasGameReference<MyGame> {
  HudComponent() : super(priority: 10);

  @override
  Future<void> onLoad() async {
    // (Health HUD dihapus)

    // 2. INVENTORY SLOTS (Kanan Atas)
    final invBg = RectangleComponent(
      size: Vector2(140, 50),
      position: Vector2(game.size.x - 160, 20),
      paint: Paint()..color = Colors.black.withOpacity(0.5),
    );
    add(invBg);

    // Border Inventory
    invBg.add(RectangleComponent(
      size: invBg.size,
      paint: Paint()
        ..color = Colors.orange.withOpacity(0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    ));

    // Judul Inventory
    add(TextComponent(
      text: 'ITEMS',
      position: Vector2(game.size.x - 90, 10),
      anchor: Anchor.center,
      textRenderer: TextPaint(style: const TextStyle(color: Colors.yellow, fontSize: 10, fontWeight: FontWeight.bold)),
    ));

    // Slot Kosong (3 Slot)
    for (int i = 0; i < 3; i++) {
      add(RectangleComponent(
        size: Vector2(32, 32),
        position: Vector2(game.size.x - 150 + (i * 40), 30),
        paint: Paint()
          ..color = Colors.white.withOpacity(0.1)
          ..style = PaintingStyle.fill,
      )..add(RectangleComponent(
          size: Vector2(32, 32),
          paint: Paint()
            ..color = Colors.white.withOpacity(0.3)
            ..style = PaintingStyle.stroke,
        )));
    }
  }
}
