import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import '../../game/my_game.dart';
import '../../core/effect_utils.dart';

class RewardChest extends SpriteComponent with HasGameReference<MyGame> {
  final Sprite closedSprite;
  final Sprite openSprite;
  final Map<String, Sprite> rewardSprites;
  
  bool isOpened = false;
  final double activationDistance = 80.0;
  final Random _rng = Random();
  
  // Timer manual di update() untuk menghapus chest
  double _removeTimer = 0;
  bool _shouldRemove = false;

  RewardChest({
    required Vector2 position,
    required Vector2 size,
    required this.closedSprite,
    required this.openSprite,
    required this.rewardSprites,
  }) : super(position: position, size: size, sprite: closedSprite);

  @override
  void update(double dt) {
    super.update(dt);
    
    // Countdown hapus chest
    if (_shouldRemove) {
      _removeTimer -= dt;
      
      if (_removeTimer <= 0) {
        _shouldRemove = false;
        sprite = null;       // Hilangkan visual sprite
        removeAll(children); // Hapus semua efek/glow
        removeFromParent();  // Hapus dari world
      }
      return;
    }
    
    if (isOpened) return;

    final player = game.player;
    final chestCenter = absolutePosition + size / 2;
    final playerCenter = player.absolutePosition;
    final distance = chestCenter.distanceTo(playerCenter);

    if (distance < activationDistance) {
      _openChest();
    }
  }

  void _openChest() {
    isOpened = true;
    sprite = openSprite;

    // Efek debu
    game.add(EffectUtils.createDust(
      absolutePosition + size / 2,
      count: 10,
      speed: 40,
    ));

    final rewardKeys = rewardSprites.keys.toList();
    final rewardType = rewardKeys[_rng.nextInt(rewardKeys.length)];
    final rewardSprite = rewardSprites[rewardType]!;

    // Glow effect
    final glow = CircleComponent(
      radius: size.x * 0.5,
      paint: Paint()..color = Colors.yellow.withOpacity(0.4),
      position: Vector2(size.x / 2, size.y / 2),
      anchor: Anchor.center,
    );
    add(glow);

    // Reward item
    final rewardItem = SpriteComponent(
      sprite: rewardSprite,
      position: Vector2(size.x / 2, 0),
      size: size * 2.0,
      anchor: Anchor.bottomCenter,
    );
    add(rewardItem);

    rewardItem.add(MoveByEffect(
      Vector2(0, -70),
      EffectController(duration: 1.2, curve: Curves.easeOut),
    ));

    // Reward fade out
    rewardItem.add(OpacityEffect.fadeOut(
      EffectController(duration: 0.6, startDelay: 1.2),
      onComplete: () => rewardItem.removeFromParent(),
    ));

    // Set flag untuk hapus chest setelah 3 detik
    game.player.addItem(rewardType);
    _shouldRemove = true;
    _removeTimer = 3.0;
  }
}
