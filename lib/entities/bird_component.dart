import 'dart:math';
import 'package:flame/components.dart';
import '../game/my_game.dart';

enum BirdState { idling, walking, eating, flying }

class BirdComponent extends SpriteAnimationGroupComponent<BirdState> with HasGameReference<MyGame> {
  final double speed;
  final double amplitude;
  final double frequency;
  final double groundY;
  final bool startFlying;
  
  late double _flyTargetY;
  double _time = 0;
  double _stateTimer = 0;
  final Random _random = Random();

  BirdComponent({
    required Vector2 position,
    required this.speed,
    required this.amplitude,
    required this.frequency,
    required this.groundY,
    this.startFlying = false,
    double scale = 1.2, 
  }) : super(position: position, size: Vector2.all(24 * scale), priority: -1) {
    _flyTargetY = position.y; 
  }

  @override
  Future<void> onLoad() async {
    // 1. Idle Animation
    final idleFrames = <Sprite>[];
    for (int i = 1; i <= 2; i++) idleFrames.add(await game.loadSprite('tiles/bird/BirdIdle$i.png'));
    final idleAnim = SpriteAnimation.spriteList(idleFrames, stepTime: 0.3);

    // 2. Walking Animation
    final walkFrames = <Sprite>[];
    for (int i = 1; i <= 3; i++) walkFrames.add(await game.loadSprite('tiles/bird/BirdWalking$i.png'));
    final walkAnim = SpriteAnimation.spriteList(walkFrames, stepTime: 0.15);

    // 3. Eating Animation
    final eatFrames = <Sprite>[];
    for (int i = 1; i <= 3; i++) eatFrames.add(await game.loadSprite('tiles/bird/BirdEating$i.png'));
    final eatAnim = SpriteAnimation.spriteList(eatFrames, stepTime: 0.2);

    // 4. Flying Animation
    final flyFrames = <Sprite>[];
    for (int i = 1; i <= 8; i++) flyFrames.add(await game.loadSprite('tiles/bird/BirdFlying$i.png'));
    final flyAnim = SpriteAnimation.spriteList(flyFrames, stepTime: 0.1);

    animations = {
      BirdState.idling: idleAnim,
      BirdState.walking: walkAnim,
      BirdState.eating: eatAnim,
      BirdState.flying: flyAnim,
    };

    if (startFlying) {
      current = BirdState.flying;
      _time = _random.nextDouble() * pi * 2;
    } else {
      // Start on ground
      current = BirdState.idling;
      position.y = groundY - size.y + 4;
      _stateTimer = 2.0 + _random.nextDouble() * 3.0;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (current != BirdState.flying) {
      _stateTimer -= dt;
      
      if (current == BirdState.walking) {
        position.x -= 20 * dt; // Jalan pelan ke kiri
      }

      if (_stateTimer <= 0) {
        _changeGroundState();
      }
    } else {
      // Logic Terbang Smooth
      _time += dt;
      position.x -= speed * dt;
      
      // Target ketinggian dengan gelombang sinus
      final targetY = _flyTargetY + sin(_time * frequency) * amplitude;
      
      // Gunakan lerp-like interpolation agar transisi ketinggian tidak kaku (patah-patah)
      // Faktor 5.0 memberikan respon yang cepat tapi tetap halus
      position.y += (targetY - position.y) * 5.0 * dt;

      if (position.x < -100) removeFromParent();
    }
  }

  void _changeGroundState() {
    final r = _random.nextDouble();
    if (r < 0.3) {
      current = BirdState.idling;
      _stateTimer = 2.0 + _random.nextDouble() * 2.0;
    } else if (r < 0.6) {
      current = BirdState.eating;
      _stateTimer = 1.5 + _random.nextDouble() * 2.0;
    } else if (r < 0.8) {
      current = BirdState.walking;
      _stateTimer = 1.0 + _random.nextDouble() * 2.0;
    } else {
      // Lepas Landas!
      current = BirdState.flying;
      _time = 0;
    }
  }
}
