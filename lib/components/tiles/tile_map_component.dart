import 'dart:math';
import 'package:flame/components.dart';

import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';
import '../../core/constants.dart';
import 'reward_chest.dart';
import 'spike_component.dart';


class TileMapComponent extends PositionComponent with HasGameReference {
  late SpriteSheet _sheet;

  // Koordinat Tanah FIX
  // Koordinat Tanah (Sesuai dengan platformer_sheet.png 16x16)
  static const int _TL_r = 2, _TL_c = 1;
  static const int _TM_r = 2, _TM_c = 2;
  static const int _TR_r = 2, _TR_c = 3;
  static const int _ML_r = 3, _ML_c = 1;
  static const int _MM_r = 3, _MM_c = 2;
  static const int _MR_r = 3, _MR_c = 3;
  static const int _BL_r = 4, _BL_c = 1;
  static const int _BM_r = 4, _BM_c = 2;
  static const int _BR_r = 4, _BR_c = 3;

  // Koordinat Jembatan
  static const int _bridgePoleL_r = 7, _bridgePoleL_c = 12;
  static const int _bridgeMid_r = 7, _bridgeMid_c = 13;
  static const int _bridgePoleR_r = 7, _bridgePoleR_c = 15;

  // Koordinat Dekorasi
  static const int _flowerRed_r = 1, _flowerRed_c = 9;
  static const int _flowerBlue_r = 1, _flowerBlue_c = 11;
  static const int _bush_r = 4, _bush_c = 5;

  // Koordinat Item (Harta & Botol) - FINAL CORRECTED
  static const int _chestClosed_r = 1, _chestClosed_c = 11;
  static const int _chestOpen_r   = 1, _chestOpen_c   = 9;
  static const int _keyGold_r     = 1, _keyGold_c     = 10;
  static const int _bottleRed_r   = 1, _bottleRed_c   = 12;
  static const int _bottleBlue_r  = 1, _bottleBlue_c  = 13;

  // Layout Platform (Mario-style)
  final List<Map<String, int>> _platforms = [
    // Ground Floor
    {'startCol': -5,  'endCol': 20, 'groundRow': 13, 'isSolid': 1}, 
    {'startCol': 25, 'endCol': 45, 'groundRow': 13, 'isSolid': 1}, 
    {'startCol': 50, 'endCol': 100, 'groundRow': 13, 'isSolid': 1}, 

    // Floating Islands (Middle Level)
    {'startCol': 10, 'endCol': 14, 'groundRow': 10, 'isSolid': 0}, 
    {'startCol': 30, 'endCol': 35, 'groundRow': 10, 'isSolid': 0}, 
    {'startCol': 55, 'endCol': 65, 'groundRow': 10, 'isSolid': 0}, 

    // High Level Islands
    {'startCol': 32, 'endCol': 33, 'groundRow': 7, 'isSolid': 0},
    {'startCol': 60, 'endCol': 62, 'groundRow': 7, 'isSolid': 0},

    // Staircase (Steps)
    {'startCol': 75, 'endCol': 75, 'groundRow': 12, 'isSolid': 1},
    {'startCol': 76, 'endCol': 76, 'groundRow': 11, 'isSolid': 1},
    {'startCol': 77, 'endCol': 77, 'groundRow': 10, 'isSolid': 1},
    {'startCol': 78, 'endCol': 78, 'groundRow': 9, 'isSolid': 1},
    {'startCol': 83, 'endCol': 83, 'groundRow': 9, 'isSolid': 1},
    {'startCol': 84, 'endCol': 84, 'groundRow': 10, 'isSolid': 1},
    {'startCol': 85, 'endCol': 85, 'groundRow': 11, 'isSolid': 1},
    {'startCol': 86, 'endCol': 86, 'groundRow': 12, 'isSolid': 1},

    // ✅ AREA BARU (6000px) - JARAK SUDAH DIRAPATKAN (Bisa Dilompati)
    {'startCol': 104, 'endCol': 120, 'groundRow': 13, 'isSolid': 1}, // Gap cuma 4 col dari col 100
    {'startCol': 124, 'endCol': 130, 'groundRow': 10, 'isSolid': 1}, // Bukit lebih dekat
    {'startCol': 134, 'endCol': 140, 'groundRow': 7,  'isSolid': 0}, // Platform melayang lebih dekat
    {'startCol': 145, 'endCol': 160, 'groundRow': 11, 'isSolid': 1}, // Tanah lembah
    {'startCol': 165, 'endCol': 187, 'groundRow': 13, 'isSolid': 1}, // Tanah ujung
  ];

  final List<Map<String, int>> _bridges = [
    {'startCol': 120, 'endCol': 124, 'row': 10}, // Jembatan pendek ke bukit
    {'startCol': 130, 'endCol': 134, 'row': 10}, // Jembatan tengah
    {'startCol': 140, 'endCol': 145, 'row': 7},  // Jembatan tinggi
    {'startCol': 160, 'endCol': 165, 'row': 11}, // Jembatan ujung
  ];

  final List<Map<String, dynamic>> _decorations = [
    {'col': 2, 'row': 13, 'type': 'flowerRed'},
    {'col': 5, 'row': 13, 'type': 'bush'},
    {'col': 12, 'row': 10, 'type': 'flowerBlue'},
    {'col': 32, 'row': 10, 'type': 'bush'},
    {'col': 58, 'row': 10, 'type': 'flowerRed'},
    {'col': 62, 'row': 10, 'type': 'flowerBlue'},
    {'col': 90, 'row': 13, 'type': 'bush'},
  ];

  final List<Vector2> _chestPositions = [
    Vector2(12, 10), // Di platform melayang pertama
    Vector2(32, 7),  // Di platform tinggi
    Vector2(60, 10), // Di platform melayang ketiga
    Vector2(78, 9),  // Di puncak tangga
  ];

  TileMapComponent({super.size}) : super();

  @override
  Future<void> onLoad() async {
    final image = await game.images.load('tiles/platformer_sheet.png');
    _sheet = SpriteSheet(image: image, srcSize: Vector2(16, 16));

    // Spawn Chests
    final ts = GameConstants.scaledTile;
    for (final pos in _chestPositions) {
      final chestX = pos.x * ts;
      final chestY = (pos.y - 1) * ts;

      final chest = RewardChest(
        position: Vector2(chestX, chestY),
        size: Vector2(ts, ts),
        closedSprite: _sheet.getSprite(_chestClosed_r, _chestClosed_c),
        openSprite: _sheet.getSprite(_chestOpen_r, _chestOpen_c),
        rewardSprites: {
          'key':    _sheet.getSprite(_keyGold_r, _keyGold_c),
          'potion_red':  _sheet.getSprite(_bottleRed_r, _bottleRed_c),
          'potion_blue': _sheet.getSprite(_bottleBlue_r, _bottleBlue_c),
        },
      );
      add(chest);
    }

    // ── SPAWN POHON CAMPURAN (Green, Brown, Pink) ──
    final treeImage = await game.images.load('tiles/tree4.png');
    final halfW = treeImage.width / 2;
    final halfH = treeImage.height / 2;

    final treeSprites = [
      Sprite(treeImage, srcPosition: Vector2(0, 0), srcSize: Vector2(halfW, halfH)),     // Green
      Sprite(treeImage, srcPosition: Vector2(halfW, 0), srcSize: Vector2(halfW, halfH)), // Brown
      Sprite(treeImage, srcPosition: Vector2(0, halfH), srcSize: Vector2(halfW, halfH)), // Pink
    ];

    // Daftar 15 posisi kolom yang tersebar di seluruh dunia (hanya di tanah solid)
    final treeCols = [5, 15, 30, 42, 55, 65, 75, 88, 95, 108, 115, 168, 175, 182, 186];
    final random = Random();

    for (final col in treeCols) {
      final sprite = treeSprites[random.nextInt(treeSprites.length)];
      add(SpriteComponent(
        sprite: sprite,
        position: Vector2(col * ts, 13 * ts + 24), 
        size: Vector2(ts * 3, ts * 4),        
        anchor: Anchor.bottomCenter,         
        priority: 1,                         
      ));
    }

    // ── SPAWN RUMAH (Standalone Image) ──
    final houseImage = await game.images.load('tiles/house.png');
    final house = SpriteComponent(
      sprite: Sprite(houseImage),
      position: Vector2(-ts * 2, 13 * ts), // Geser ke kiri (negatif) agar terpotong di pojok
      size: Vector2(ts * 8, ts * 8), // Ukuran rumah diperbesar maksimal (8x tile)
      anchor: Anchor.bottomLeft,     // Dasar rumah menempel di lantai pojok kiri
      priority: 0,                   
    );

    /*
    // Efek bayangan di atap
    house.add(RectangleComponent(
      size: Vector2(ts * 8, ts * 3.5), // Menutupi area atap
      paint: Paint()..color = Colors.black.withOpacity(0.25),
    ));
    */

    add(house);

    // ── SPAWN DURI KAYU (Multi-Path & Placeholder) ──
    try {
      late dynamic spikeImage;
      bool loaded = false;
      
      // Coba folder tiles
      try {
        spikeImage = await game.images.load('tiles/spikes.png');
        loaded = true;
      } catch (_) {
        // Coba folder root
        try {
          spikeImage = await game.images.load('spikes.png');
          loaded = true;
        } catch (_) {}
      }

      if (loaded) {
        add(SpikeComponent(
          sprite: Sprite(spikeImage),
          position: Vector2(79 * ts, 13 * ts), 
          size: Vector2(ts * 4, ts),           
        ));
      } else {
        throw "File tidak ditemukan di tiles/ atau images/";
      }
    } catch (e) {
      // Tampilkan pesan error di layar untuk debugging
      add(TextComponent(
        text: 'Error loading spikes: $e',
        position: Vector2(79 * ts, 13 * ts - 50),
        textRenderer: TextPaint(style: const TextStyle(color: Colors.red, fontSize: 8)),
      ));

      // Placeholder kotak merah jika gambar gagal
      add(SpikePlaceholder(
        position: Vector2(79 * ts, 13 * ts),
        size: Vector2(ts * 4, ts),
      ));
      print("Info: Duri menggunakan placeholder merah karena $e");
    }

  }

  @override
  void render(Canvas canvas) {
    if (!isLoaded) return;

    final ts = GameConstants.scaledTile;
    
    // Paint untuk memberikan efek bayangan (sedikit gelap) pada tanah
    final shadowPaint = Paint()..colorFilter = ColorFilter.mode(
      Colors.black.withOpacity(0.15), 
      BlendMode.srcATop
    );

    // 1. Gambar Tanah
    for (final p in _platforms) {
      final startCol  = p['startCol']!;
      final endCol    = p['endCol']!;
      final groundRow = p['groundRow']!;
      final isSolid   = p['isSolid'] == 1; 

      for (int col = startCol; col <= endCol; col++) {
        final x       = col * ts;
        final isLeft  = col == startCol;
        final isRight = col == endCol;
        final topY    = groundRow * ts;

        _getSprite(isLeft, isRight, _TL_r, _TL_c, _TM_r, _TM_c, _TR_r, _TR_c)
            .render(canvas, position: Vector2(x, topY), size: Vector2(ts, ts));

        if (isSolid) {
          for (double y = topY + ts; y < 1000; y += ts) {
            _getSprite(isLeft, isRight, _ML_r, _ML_c, _MM_r, _MM_c, _MR_r, _MR_c)
                .render(canvas, position: Vector2(x, y), size: Vector2(ts, ts), overridePaint: shadowPaint);
          }
        } else {
          _getSprite(isLeft, isRight, _BL_r, _BL_c, _BR_r, _BR_c, _BR_r, _BR_c)
              .render(canvas, position: Vector2(x, topY + ts), size: Vector2(ts, ts), overridePaint: shadowPaint);
        }
      }
    }

    // 2. Gambar Jembatan
    for (final b in _bridges) {
      final start = b['startCol']!;
      final end = b['endCol']!;
      final y = b['row']! * ts;
      for (int col = start; col <= end; col++) {
        final x = col * ts;
        Sprite sprite;
        if (col == start) sprite = _sheet.getSprite(_bridgePoleL_r, _bridgePoleL_c);
        else if (col == end) sprite = _sheet.getSprite(_bridgePoleR_r, _bridgePoleR_c);
        else sprite = _sheet.getSprite(_bridgeMid_r, _bridgeMid_c);
        sprite.render(canvas, position: Vector2(x, y), size: Vector2(ts, ts));
      }
    }

    // 3. Gambar Dekorasi
    for (final dec in _decorations) {
      final x = dec['col'] * ts;
      final y = (dec['row'] - 1) * ts;
      Sprite? decSprite;
      switch (dec['type']) {
        case 'flowerRed':  decSprite = _sheet.getSprite(_flowerRed_r, _flowerRed_c); break;
        case 'flowerBlue': decSprite = _sheet.getSprite(_flowerBlue_r, _flowerBlue_c); break;
        case 'bush':       decSprite = _sheet.getSprite(_bush_r, _bush_c); break;
      }
      decSprite?.render(canvas, position: Vector2(x, y), size: Vector2(ts, ts));
    }

    // ── RENDER CHILDREN (Jamur, Serangga, Spike, dll) ──
    // super.render akan menggambar semua component yang ditambahkan via add()
    super.render(canvas);
  }

  Sprite _getSprite(bool isLeft, bool isRight, int lr, int lc, int mr, int mc, int rr, int rc) {
    if (isLeft)  return _sheet.getSprite(lr, lc);
    if (isRight) return _sheet.getSprite(rr, rc);
    return _sheet.getSprite(mr, mc);
  }

  double getGroundYAt(double x, double playerY) {
    final ts  = GameConstants.scaledTile;
    final col = (x / ts).floor();
    double bestY = 1500.0; // Nilai besar di bawah layar (jurang)
    for (final p in _platforms) {
      if (col >= p['startCol']! && col <= p['endCol']!) {
        double groundY = p['groundRow']! * ts;
        
        // Logika: 
        // 1. Jika player di atas tanah (playerY <= groundY + 10)
        // 2. ATAU jika tanah ini solid (pillar), kita harus menganggapnya ada untuk wall collision
        if (playerY <= groundY + 10 || p['isSolid'] == 1) {
          if (groundY < bestY) bestY = groundY;
        }
      }
    }
    return bestY;
  }
}