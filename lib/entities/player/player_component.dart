import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/services.dart';
import '../../components/tiles/spike_component.dart';
import '../../core/constants.dart';
import '../../core/effect_utils.dart';
import '../../game/my_game.dart';
import '../../components/tiles/tile_map_component.dart';
import 'player_physics.dart';
import 'player_state.dart';
import '../bullet_component.dart';

class PlayerComponent extends SpriteAnimationGroupComponent<PlayerState>
    with KeyboardHandler, HasGameReference<MyGame>, CollisionCallbacks {

  final PlayerPhysics _physics = PlayerPhysics(groundY: GameConstants.playerSpawnY);
  final TileMapComponent map;

  static const int    _attackTotalFrames = 8;
  static const double _attackStepTime   = 0.08;
  static const double _attackDuration   = _attackTotalFrames * _attackStepTime;

  static const double _visualOffsetDefault = 12.0;
  static const double _visualOffsetAttack  = 20.0;

  bool _facingRight      = true;
  bool _left             = false;
  bool _right            = false;
  bool _jumpPressed      = false;
  bool _wasOnGround      = true;
  bool _isAttacking      = false;
  double _attackTimer    = 0.0;
  double _joystickDeltaX = 0.0;
  bool _hudLeft          = false;
  bool _hudRight         = false;
  bool _isShooting      = false;
  double _shootTimer     = 0.0;
  static const double _shootCooldown = 0.3;
  
  double _iFrameTimer = 0.0;
  static const double _iFrameDuration = 1.0; // 1 detik kebal setelah hit
  bool get isInvulnerable => _iFrameTimer > 0;

  int  health = 3;
  bool isDead = false;

  final List<String> inventory = [];
  bool hasKey = false;

  bool    get isOnGround => _physics.isOnGround;
  Vector2 get velocity   => _physics.velocity;

  PlayerComponent({
    required super.position,
    required this.map,
  }) : super(
          size: Vector2(GameConstants.playerDisplayW, GameConstants.playerDisplayH),
          anchor: Anchor.bottomCenter,
          current: PlayerState.idle,
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    animations = {
      PlayerState.idle   : await _loadIdleAnimation(),
      PlayerState.run    : await _loadRunAnimation(),
      PlayerState.jump   : await _loadJumpAnimation(),
      PlayerState.attack : await _loadAttackAnimation(),
      PlayerState.runShoot : await _loadRunShootAnimation(),
      PlayerState.hit : await _loadHitAnimation(),
      PlayerState.death : await _loadDeathAnimation(),
    };
    current = PlayerState.idle;

    // Tambahkan hitbox
    add(RectangleHitbox(
      size: Vector2(size.x * 0.4, size.y * 0.7),
      position: Vector2(size.x * 0.3, size.y * 0.3),
      anchor: Anchor.topLeft,
    ));
  }

  // ── PUBLIC ACTIONS ────────────────────────────────────────────────────────

  void jump() {
    if (_physics.tryJump()) {
      game.world.add(EffectUtils.createDust(position, count: 5, speed: 30));
    }
  }

  void attack() {
    if (_isAttacking || isDead || !_physics.isOnGround) return;
    _isAttacking = true;
    _attackTimer = 0.0;
    current      = PlayerState.attack;
    animationTicker?.reset();
    _physics.stopHorizontal();
  }

  void shoot(bool active) {
    if (isDead || _isAttacking) {
      _isShooting = false;
      return;
    }
    _isShooting = active;
  }

  void _spawnBullet() {
    final direction = _facingRight ? 1.0 : -1.0;
    // Spawn di sekitar tangan player
    final spawnPos = Vector2(position.x + (direction * 24), position.y - 32);
    game.world.add(BulletComponent(position: spawnPos, direction: direction));
  }

  void setJoystickDirection(double deltaX) {
    _joystickDeltaX = deltaX;
  }

  void moveLeft()  { _hudLeft = true;  _hudRight = false; }
  void moveRight() { _hudRight = true; _hudLeft  = false; }
  void stopMove()  { _hudLeft = false; _hudRight = false; }

  // ── INPUT ─────────────────────────────────────────────────────────────────

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    final key = event.logicalKey;

    if (event is KeyDownEvent) {
      if (key == LogicalKeyboardKey.arrowLeft  || key == LogicalKeyboardKey.keyA) {
        _left  = true;
        _right = false;
      }
      if (key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.keyD) {
        _right = true;
        _left  = false;
      }
      if (key == LogicalKeyboardKey.space    ||
          key == LogicalKeyboardKey.arrowUp  ||
          key == LogicalKeyboardKey.keyW) {
        if (!_jumpPressed) jump();
        _jumpPressed = true;
      }
      if (key == LogicalKeyboardKey.keyZ || key == LogicalKeyboardKey.keyX) {
        attack();
      }
      if (key == LogicalKeyboardKey.keyF || key == LogicalKeyboardKey.keyJ) {
        shoot(true);
      }
    }

    if (event is KeyUpEvent) {
      if (key == LogicalKeyboardKey.arrowLeft  || key == LogicalKeyboardKey.keyA) _left  = false;
      if (key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.keyD) _right = false;
      if (key == LogicalKeyboardKey.space    ||
          key == LogicalKeyboardKey.arrowUp  ||
          key == LogicalKeyboardKey.keyW) {
        _jumpPressed = false;
      }
      if (key == LogicalKeyboardKey.keyF || key == LogicalKeyboardKey.keyJ) {
        shoot(false);
      }
    }

    return true;
  }

  // ── UPDATE ────────────────────────────────────────────────────────────────

  @override
  void update(double dt) {
    if (_iFrameTimer > 0) {
      _iFrameTimer -= dt;
      // Efek berkedip saat kebal
      opacity = ( (_iFrameTimer * 10).toInt() % 2 == 0) ? 1.0 : 0.5;
    } else {
      opacity = 1.0;
    }

    super.update(dt);

    if (_isShooting && !isDead && !_isAttacking) {
      _shootTimer += dt;
      if (_shootTimer >= _shootCooldown) {
        _shootTimer = 0.0;
        _spawnBullet();
      }
    } else {
      _shootTimer = _shootCooldown; 
    }

    // RESTORE: Logika timer attack agar animasi bisa selesai
    if (_isAttacking) {
      _attackTimer += dt;
      if (_attackTimer >= _attackDuration) {
        _isAttacking = false;
        _attackTimer = 0.0;
      }
    }

    if (isDead) {
      _physics.stopHorizontal();
    } else if (current == PlayerState.hit) {
      // Berhenti sejenak saat kena hit
      _physics.stopHorizontal();
    } else if (_isAttacking) {
      // Opsional: stop jalan saat menyerang sesuai logika attack()
    } else {
      _applyMovement();
    }

    final currentGroundY = map.getGroundYAt(position.x, position.y);
    // Cek ground di depan (misal 15px ke depan sesuai arah hadap/gerak) untuk deteksi dinding
    final direction = _physics.velocity.x >= 0 ? 1 : -1;
    final nextGroundY = map.getGroundYAt(position.x + (direction * 15), position.y);
    
    position.setFrom(_physics.update(dt, position, currentGroundY, nextGroundY));

    if (_physics.isOnGround && !_wasOnGround) {
      game.world.add(EffectUtils.createDust(position, count: 12, speed: 60));
    }
    _wasOnGround = _physics.isOnGround;

    _updateFacing();
    _updateAnimation();
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (other is SpikeComponent || other is SpikePlaceholder) {
      takeDamage(1);
    }
  }

  void _applyMovement() {
    if (_left && !_right) {
      _physics.setHorizontal(-GameConstants.moveSpeed);
      return;
    }
    if (_right && !_left) {
      _physics.setHorizontal(GameConstants.moveSpeed);
      return;
    }
    if (_hudLeft) {
      _physics.setHorizontal(-GameConstants.moveSpeed);
      return;
    }
    if (_hudRight) {
      _physics.setHorizontal(GameConstants.moveSpeed);
      return;
    }
    if (_joystickDeltaX < -0.2) {
      _physics.setHorizontal(-GameConstants.moveSpeed);
      return;
    }
    if (_joystickDeltaX > 0.2) {
      _physics.setHorizontal(GameConstants.moveSpeed);
      return;
    }
    _physics.stopHorizontal();
  }

  // ── RENDER ────────────────────────────────────────────────────────────────

  @override
  void render(Canvas canvas) {
    final offset = _isAttacking ? _visualOffsetAttack : _visualOffsetDefault;
    canvas.save();
    canvas.translate(0, offset);
    super.render(canvas);
    canvas.restore();
  }

  // ── PRIVATE HELPERS ───────────────────────────────────────────────────────

  void _updateFacing() {
    if (_physics.velocity.x > 0.1 && !_facingRight) {
      _facingRight = true;
      scale.x = 1;
    } else if (_physics.velocity.x < -0.1 && _facingRight) {
      _facingRight = false;
      scale.x = -1;
    }
  }

  void _updateAnimation() {
    // 1. Prioritas Status Vital (Death & Hit)
    if (isDead) {
      current = PlayerState.death;
      return;
    }
    if (_iFrameTimer > 0.7) {
      current = PlayerState.hit;
      return;
    }

    // 2. Prioritas Status Aksi (Attack)
    if (_isAttacking) {
      current = PlayerState.attack;
      return;
    }

    // 3. Logika Asli (Jump, Shoot, Run, Idle)
    if (!_physics.isOnGround) {
      current = PlayerState.jump;
    } else if (_isShooting) {
      // Kembali ke logika asli (dengan pengecekan velocity jika perlu)
      if (_physics.velocity.x.abs() > 0.1) {
        current = PlayerState.runShoot;
      } else {
        current = PlayerState.runShoot;
      }
    } else if (_physics.velocity.x.abs() > 0.1) {
      current = PlayerState.run;
    } else {
      current = PlayerState.idle;
    }
  }

  // ── INVENTORY & DAMAGE ────────────────────────────────────────────────────

  void addItem(String itemType) {
    inventory.add(itemType);
    if (itemType == 'key') hasKey = true;
    print("Player got: $itemType. Total items: ${inventory.length}");
  }

  void takeDamage(int amount) {
    if (isDead || isInvulnerable) return;
    health -= amount;
    _iFrameTimer = _iFrameDuration;
    
    if (health <= 0) {
      health = 0;
      isDead = true;
      _physics.velocity = Vector2.zero();
      current = PlayerState.death;
    } else {
      current = PlayerState.hit;
      animationTicker?.reset();
      // Berikan sedikit dorongan ke belakang saat kena hit
      _physics.velocity.y = -200;
      _physics.velocity.x = _facingRight ? -100 : 100;
    }
    print("Player health: $health");
  }

  // ── ANIMATION LOADERS ─────────────────────────────────────────────────────

  Future<SpriteAnimation> _loadIdleAnimation() async {
    final image = await game.images.load('player/player_idle.png');
    return SpriteSheet(image: image, srcSize: Vector2(96, 96))
        .createAnimation(row: 0, stepTime: 0.1, to: 10);
  }

  Future<SpriteAnimation> _loadRunAnimation() async {
    final image = await game.images.load('player/player_run.png');
    return SpriteSheet(image: image, srcSize: Vector2(48, 48))
        .createAnimation(row: 0, stepTime: 0.1, to: 8);
  }

  Future<SpriteAnimation> _loadJumpAnimation() async {
    final image = await game.images.load('player/player_jump.png');
    return SpriteSheet(image: image, srcSize: Vector2(48, 48))
        .createAnimation(row: 0, stepTime: 0.1, to: 6, loop: false);
  }

  Future<SpriteAnimation> _loadAttackAnimation() async {
    final image = await game.images.load('player/player_attack.png');
    return SpriteSheet(image: image, srcSize: Vector2(64, 64))
        .createAnimation(row: 0, stepTime: _attackStepTime, to: _attackTotalFrames, loop: false);
  }

  Future<SpriteAnimation> _loadRunShootAnimation() async {
    final image = await game.images.load('player/player_run_shoot.png');
    return SpriteSheet(image: image, srcSize: Vector2(48, 48))
        .createAnimation(row: 0, stepTime: 0.08, to: 8);
  }
  Future<SpriteAnimation> _loadHitAnimation() async {
    final image = await game.images.load('player/player_hit.png');
    return SpriteSheet(image: image, srcSize: Vector2(48, 48))
        .createAnimation(row: 0, stepTime: 0.1, to: 4, loop: false);
  }

  Future<SpriteAnimation> _loadDeathAnimation() async {
    final image = await game.images.load('player/player_death.png');
    return SpriteSheet(image: image, srcSize: Vector2(48, 48))
        .createAnimation(row: 0, stepTime: 0.1, to: 8, loop: false);
  }
}