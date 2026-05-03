import 'dart:math';
import 'package:flame/game.dart';

import 'package:flame/components.dart';
import 'package:flame/input.dart';
import 'package:flame/experimental.dart';
import 'package:flutter/material.dart';
import '../components/background/background_component.dart';
import '../components/tiles/tile_map_component.dart';
import '../entities/player/player_component.dart';
import '../core/constants.dart';
import '../ui/hud_component.dart';
import '../entities/bird_component.dart';
import '../entities/slime_spiked_component.dart';
import '../ui/health_hud.dart';

class MyGame extends FlameGame with HasKeyboardHandlerComponents, HasCollisionDetection {
  late final PlayerComponent player;
  late final TileMapComponent tileMap;
  late final BackgroundComponent background;
  late final JoystickComponent joystick;
  late final TextComponent debugText;
  
  bool isGameStarted = false; // Flag untuk mengontrol gerakan game

  double _birdTimer = 0;
  int _spawnIndex = 0;
  int _totalSpawns = 0;
  final List<int> _spawnSequence = [4, 2, 1, 3];
  final Random _random = Random();

  // @override
  // bool get debugMode => true;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    background = BackgroundComponent();
    camera.backdrop.add(background); // ✅ Masukkan ke backdrop agar selalu penuh di layar

    tileMap = TileMapComponent(size: Vector2(6000, 1000));
    world.add(tileMap);

    player = PlayerComponent(
      position: Vector2(GameConstants.playerSpawnX, 100),
      map: tileMap,
    );
    world.add(player);

    camera.follow(player);
    camera.viewfinder.anchor = const Anchor(0.3, 0.8); // Tekan tanah ke bawah layar
    camera.setBounds(Rectangle.fromLTWH(64, -100, 6000, 700)); // Geser lebih ke kanan agar rumah terpotong setengah dan sisi kiri bersih

    // Joystick tetap ada (fallback) tapi tidak dipakai utama
    final knob = CircleComponent(radius: 20, paint: Paint()..color = Colors.white.withOpacity(0.0));
    final bg   = CircleComponent(radius: 50, paint: Paint()..color = Colors.white.withOpacity(0.0));
    joystick = JoystickComponent(
      knob: knob,
      background: bg,
      margin: const EdgeInsets.only(left: 40, bottom: 40),
    );
    camera.viewport.add(joystick);

    // ── TOMBOL KIRI ──────────────────────────────────────
    final leftBtn = HudButtonComponent(
      button: CircleComponent(
        radius: 40,
        paint: Paint()..color = Colors.white.withOpacity(0.25),
      ),
      buttonDown: CircleComponent(
        radius: 40,
        paint: Paint()..color = Colors.white.withOpacity(0.5),
      ),
      margin: const EdgeInsets.only(left: 20, bottom: 40),
      onPressed:  () => player.moveLeft(),
      onReleased: () => player.stopMove(),
    );
    camera.viewport.add(leftBtn);

    // ── TOMBOL KANAN ─────────────────────────────────────
    final rightBtn = HudButtonComponent(
      button: CircleComponent(
        radius: 40,
        paint: Paint()..color = Colors.white.withOpacity(0.25),
      ),
      buttonDown: CircleComponent(
        radius: 40,
        paint: Paint()..color = Colors.white.withOpacity(0.5),
      ),
      margin: const EdgeInsets.only(left: 120, bottom: 40),
      onPressed:  () => player.moveRight(),
      onReleased: () => player.stopMove(),
    );
    camera.viewport.add(rightBtn);

    // ── TOMBOL JUMP ──────────────────────────────────────
    final jumpBtn = HudButtonComponent(
      button: CircleComponent(
        radius: 40,
        paint: Paint()..color = Colors.orange.withOpacity(0.5),
      ),
      buttonDown: CircleComponent(
        radius: 40,
        paint: Paint()..color = Colors.orange.withOpacity(0.8),
      ),
      margin: const EdgeInsets.only(right: 20, bottom: 40),
      onPressed: () => player.jump(),
    );
    camera.viewport.add(jumpBtn);

    // ── TOMBOL ATTACK ────────────────────────────────────
    final attackBtn = HudButtonComponent(
      button: CircleComponent(
        radius: 40,
        paint: Paint()..color = Colors.red.withOpacity(0.5),
      ),
      buttonDown: CircleComponent(
        radius: 40,
        paint: Paint()..color = Colors.red.withOpacity(0.8),
      ),
      margin: const EdgeInsets.only(right: 130, bottom: 40),
      onPressed: () => player.attack(),
    );
    camera.viewport.add(attackBtn);

    // ── TOMBOL SHOOT ─────────────────────────────────────
    final shootBtn = HudButtonComponent(
      button: CircleComponent(
        radius: 40,
        paint: Paint()..color = Colors.blue.withOpacity(0.5),
      ),
      buttonDown: CircleComponent(
        radius: 40,
        paint: Paint()..color = Colors.blue.withOpacity(0.8),
      ),
      margin: const EdgeInsets.only(right: 240, bottom: 40),
      onPressed:  () => player.shoot(true),
      onReleased: () => player.shoot(false),
    );
    camera.viewport.add(shootBtn);

    /*
    debugText = TextComponent(
      text: 'Initializing...',
      position: Vector2(10, 10),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.red,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    camera.viewport.add(debugText);
    */
    camera.viewport.add(HealthHud());

    // ── SPAWN SLIME SPIKED ──
    final slimePositions = [
      Vector2(600,  13 * 32.0),
      Vector2(1100, 13 * 32.0),
      Vector2(1600, 13 * 32.0),
      Vector2(2200, 13 * 32.0),
    ];
    for (final pos in slimePositions) {
      world.add(SlimeSpikedComponent(position: pos, groundY: 13 * 32.0));
    }

    // camera.viewport.add(HudComponent()); // Removed item UI as requested
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (!isGameStarted) return; // Stop semua logika jika game belum mulai
    if (joystick.relativeDelta.x.abs() > 0.2) {
      player.setJoystickDirection(joystick.relativeDelta.x);
    } else {
      player.setJoystickDirection(0.0);
    }

    /*
    debugText.text =
        "X: ${player.position.x.toStringAsFixed(1)} | "
        "Y: ${player.position.y.toStringAsFixed(1)} | "
        "ground: ${player.isOnGround}";
    */

    background.parallax?.baseVelocity.x = player.velocity.x * 0.1;

    // ── SPAWN KAWANAN BURUNG (Sequence: 4 -> 2 -> 1 -> 3) ──
    if (_totalSpawns < _spawnSequence.length) {
      _birdTimer += dt;
      if (_birdTimer > 4.0 + _random.nextDouble() * 4.0) {
        _birdTimer = 0;
        
        final int birdCount = _spawnSequence[_spawnIndex];
        _spawnIndex++; 
        _totalSpawns++;
      
      final startX = player.position.x + 800;
      final startY = 40.0 + _random.nextDouble() * 120.0;
      
      // Tentukan formasi berdasarkan jumlah burung
      List<Vector2> currentFormation = [];
      if (birdCount == 4) {
        currentFormation = [Vector2(0, 0), Vector2(-40, 30), Vector2(-30, -40), Vector2(-80, -10)];
      } else if (birdCount == 2) {
        currentFormation = [Vector2(0, 0), Vector2(-50, 40)];
      } else if (birdCount == 1) {
        currentFormation = [Vector2(0, 0)];
      } else if (birdCount == 3) {
        currentFormation = [Vector2(0, 0), Vector2(-40, 30), Vector2(-40, -30)];
      }

        for (final offset in currentFormation) {
          world.add(BirdComponent(
            position: Vector2(startX + offset.x, startY + offset.y),
            speed: 85.0 + _random.nextDouble() * 15.0, // Kecepatan lebih stabil agar smooth
            amplitude: 8.0 + _random.nextDouble() * 8.0, 
            frequency: 1.2 + _random.nextDouble() * 0.8,
            groundY: 13 * 32.0,
            scale: 0.6 + _random.nextDouble() * 0.2,
            startFlying: true,
          ));
        }
      }
    }
  }
}