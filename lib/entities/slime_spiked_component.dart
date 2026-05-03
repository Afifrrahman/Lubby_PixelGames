import 'dart:async';
import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';
import '../game/my_game.dart';
import 'slime_state.dart';
import 'player/player_component.dart';

class SlimeSpikedComponent extends SpriteAnimationGroupComponent<SlimeState>
    with HasGameReference<MyGame>, CollisionCallbacks {

  // Config
  final double detectRange;   
  final double moveSpeed;     
  final double jumpForce;     
  final int maxHealth;        
  final double groundY;       

  // State internal
  late int _health;
  bool _facingRight = false;  
  SlimeState _prevState = SlimeState.idle;
  double _abilityTimer = 0;
  late double _abilityInterval;    
  double _hitTimer = 0;
  bool _isDead = false;
  bool _isOnGround = true;
  double _velocityY = 0;
  late double _initialX;
  bool _patrolRight = true;
  
  static const double _gravity = 900.0;
  static const double _hitDuration = 0.4;

  SlimeSpikedComponent({
    required Vector2 position,
    required this.groundY,
    this.detectRange = 250.0, // Diperpendek sesuai permintaan
    this.moveSpeed = 100.0, // Dipercepat agar tidak kaku
    this.jumpForce = -350.0,
    this.maxHealth = 3,
    double scale = 2.0,
  }) : super(
          position: position,
          size: Vector2.all(64 * scale),
          anchor: Anchor.bottomCenter,
          priority: 2,
        ) {
    _health = maxHealth;
    _abilityInterval = 3.0 + Random().nextDouble() * 2.0; // Lebih sering menyerang
    _abilityTimer = _abilityInterval;
    _initialX = position.x;
    
    // Set awal di tanah (dengan koreksi offset agar pas di atas rumput)
    this.position.y = groundY + 28;
  }

  @override
  Future<void> onLoad() async {
    // Load Animasi
    animations = {
      SlimeState.idle    : await _loadAnim('Slime_Spiked_Idle.png',    4, 0.15),
      SlimeState.run     : await _loadAnim('Slime_Spiked_Run.png',     4, 0.10),
      SlimeState.hit     : await _loadAnim('Slime_Spiked_Hit.png',     4, 0.08, loop: false),
      SlimeState.ability : await _loadAnim('Slime_Spiked_Ability.png', 4, 0.12, loop: false),
      SlimeState.jump    : await _loadAnim('Slime_Spiked_Jump.png',    4, 0.10, startRow: 0),
      SlimeState.jumpDown: await _loadAnim('Slime_Spiked_Jump.png',    4, 0.10, startRow: 1),
      SlimeState.death   : await _loadAnim('Slime_Spiked_Death.png',   6, 0.10, loop: false),
    };

    current = SlimeState.idle;

    // Hitbox (Dibuat sedikit lebih besar agar mudah terkena peluru)
    add(RectangleHitbox(
      size: Vector2(size.x * 0.6, size.y * 0.65),
      position: Vector2(size.x * 0.2, size.y * 0.35),
    ));
  }

  Future<SpriteAnimation> _loadAnim(String file, int frameCount,
      double stepTime, {bool loop = true, int startRow = 0}) async {
    final image = await game.images.load('enemy/Slime/$file');
    final sheet = SpriteSheet(image: image, srcSize: Vector2(64, 64));
    return sheet.createAnimation(row: startRow, stepTime: stepTime,
        to: frameCount, loop: loop);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_isDead) return;

    // 1. Gravitasi
    if (!_isOnGround) {
      _velocityY += _gravity * dt;
      position.y += _velocityY * dt;
      
      // Koreksi posisi tanah agar benar-benar menapak di rumput
      // Berdasarkan screenshot, slime butuh turun sekitar 30-40 pixel lagi
      if (position.y >= groundY + 28) { 
        position.y = groundY + 28;
        _velocityY = 0;
        _isOnGround = true;
      }
    }

    // 2. Hit timer
    if (_hitTimer > 0) {
      _hitTimer -= dt;
      if (_hitTimer <= 0) {
        current = SlimeState.idle;
      }
      return; 
    }

    // 3. AI Logic
    final playerList = game.world.children.query<PlayerComponent>();
    if (playerList.isEmpty) return;
    final player = playerList.first;
    
    final dx = player.position.x - position.x;
    final dist = dx.abs();

    _abilityTimer -= dt;

    // Logika State Machine
    if (current == SlimeState.hit) {
      if (animationTicker?.done == true) {
        current = SlimeState.idle;
      } else {
        return;
      }
    }

    if (current == SlimeState.ability) {
      // Tunggu sampai animasi selesai (4 frame * 0.12s = 0.48s)
      // Kita beri sedikit buffer 0.5s
      _hitTimer += dt; // Gunakan hitTimer sebagai tracker durasi state sementara
      if (_hitTimer >= 0.5) {
        _hitTimer = 0;
        current = SlimeState.idle;
      } else {
        return; // Jangan lanjut ke logic gerak dulu
      }
    }

    if (dist < detectRange) {
      // ── MODE MENGEJAR PLAYER ──
      _facingRight = dx > 0;
      
      // ✅ CEK JURANG DI DEPAN (Gap Avoidance)
      final direction = _facingRight ? 1.0 : -1.0;
      final checkX = position.x + (direction * 40); // Cek 40px ke depan
      final groundAhead = game.tileMap.getGroundYAt(checkX, position.y - 30);
      
      bool isEdge = groundAhead > 1000; // Jika groundY sangat besar = jurang

      scale.x = _facingRight ? 1.0 : -1.0;
      
      if (dist > 40 && !isEdge) { 
        position.x += direction * moveSpeed * dt;
        if (_isOnGround) current = SlimeState.run;
      } else {
        if (_isOnGround) current = SlimeState.idle;
      }

      // Trigger Ability
      if (_abilityTimer <= 0 && dist < 180) {
        current = SlimeState.ability;
        _abilityTimer = 3.0 + Random().nextDouble() * 2.0;
        _hitTimer = 0; 
        animationTicker?.reset();
        Future.delayed(const Duration(milliseconds: 350), _spawnSpike);
      }
    } else {
      // ── MODE PATROLI (Jika player tidak ada) ──
      if (_isOnGround) {
        final direction = _patrolRight ? 1.0 : -1.0;
        final checkX = position.x + (direction * 40);
        final groundAhead = game.tileMap.getGroundYAt(checkX, position.y - 30);
        bool isEdgeAhead = groundAhead > 1000;

        // Cek juga sisi sebaliknya untuk mendeteksi apakah terjepit di platform kecil
        final backX = position.x - (direction * 40);
        final groundBehind = game.tileMap.getGroundYAt(backX, position.y - 30);
        bool isEdgeBehind = groundBehind > 1000;

        if (isEdgeAhead && isEdgeBehind) {
          // Terjepit di platform sangat kecil, diam saja
          current = SlimeState.idle;
        } else {
          current = SlimeState.run;
          // Balik arah jika ada jurang atau mencapai batas
          if (_patrolRight && (isEdgeAhead || position.x > _initialX + 150)) {
            _patrolRight = false;
          } else if (!_patrolRight && (isEdgeAhead || position.x < _initialX - 150)) {
            _patrolRight = true;
          }
          
          _facingRight = _patrolRight;
          scale.x = _facingRight ? 1.0 : -1.0;
          position.x += (_patrolRight ? 1 : -1) * (moveSpeed * 0.5) * dt;
        }
      }
    }

    // 6. Switch jump frame
    if (!_isOnGround) {
      if (_velocityY > 0) {
        current = SlimeState.jumpDown;
      } else {
        current = SlimeState.jump;
      }
    }
  }

  void _spawnSpike() {
    if (_isDead) return;
    final direction = _facingRight ? 1.0 : -1.0;
    final spawnPos = Vector2(
      position.x + (direction * 30),
      position.y - size.y * 0.4,
    );
    game.world.add(SlimeSpikeProjectile(
      position: spawnPos,
      direction: direction,
    ));
  }

  void takeDamage(int amount) {
    if (_isDead) return;
    _health -= amount;
    if (_health <= 0) {
      _isDead = true;
      current = SlimeState.death;
      animationTicker?.reset();
      Future.delayed(const Duration(milliseconds: 700), removeFromParent);
      return;
    }
    _prevState = current ?? SlimeState.idle;
    _hitTimer = _hitDuration;
    current = SlimeState.hit;
    animationTicker?.reset();
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (other is PlayerComponent && !_isDead) {
      other.takeDamage(1); 
    }
  }
}

class SlimeSpikeProjectile extends CircleComponent
    with HasGameReference<MyGame>, CollisionCallbacks {

  final double direction; 
  final double speed = 220.0;

  SlimeSpikeProjectile({required Vector2 position, required this.direction})
      : super(
          position: position,
          radius: 6,
          anchor: Anchor.center,
          paint: Paint()..color = const Color(0xFF44FF88), 
        );

  @override
  Future<void> onLoad() async {
    add(CircleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.x += direction * speed * dt;
    
    if (position.x < -500 || position.x > 10000) {
      removeFromParent();
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (other is PlayerComponent) {
      other.takeDamage(1);
      removeFromParent();
    }
  }
}
