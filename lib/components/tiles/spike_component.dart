import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class SpikeComponent extends SpriteComponent with CollisionCallbacks {
  SpikeComponent({
    required super.sprite,
    required super.position,
    required super.size,
    super.anchor = Anchor.bottomLeft,
    super.priority = 5,
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Tambahkan hitbox yang sedikit lebih kecil dari visualnya agar terasa fair
    add(RectangleHitbox(
      size: Vector2(size.x, size.y * 0.5),
      position: Vector2(0, size.y * 0.5),
    ));
  }
}

// Placeholder jika gambar gagal
class SpikePlaceholder extends RectangleComponent with CollisionCallbacks {
  SpikePlaceholder({
    required super.position,
    required super.size,
    super.anchor = Anchor.bottomLeft,
    super.priority = 5,
  }) : super(paint: Paint()..color = Colors.red.withOpacity(0.5));

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox(
      size: Vector2(size.x, size.y * 0.5),
      position: Vector2(0, size.y * 0.5),
    ));
  }
}
