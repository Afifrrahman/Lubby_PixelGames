import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../game/my_game.dart';
import 'slime_spiked_component.dart';

class BulletComponent extends CircleComponent 
    with HasGameReference<MyGame>, CollisionCallbacks {
  final double speed;
  final double direction; // 1 untuk kanan, -1 untuk kiri

  BulletComponent({
    required Vector2 position,
    required this.direction,
    this.speed = 400.0,
  }) : super(
          position: position,
          radius: 4,
          anchor: Anchor.center,
          paint: Paint()..color = Colors.yellow,
        );

  @override
  Future<void> onLoad() async {
    add(CircleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    // Gerak horizontal
    position.x += direction * speed * dt;

    // Hapus jika keluar layar (batas kasar 1000px dari spawn atau batas world)
    if (position.x < -100 || position.x > 5000) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    
    if (other is SlimeSpikedComponent) {
      other.takeDamage(1);
      removeFromParent();
    }
  }
}
