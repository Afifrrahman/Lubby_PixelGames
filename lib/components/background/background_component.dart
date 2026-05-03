import 'package:flame/components.dart';
import 'package:flame/parallax.dart';
import 'package:flutter/widgets.dart';

/// Komponen latar belakang dengan ukuran yang dipaksa.
class BackgroundComponent extends ParallaxComponent with HasGameReference {
  BackgroundComponent();

  @override
  Future<void> onLoad() async {
    // Paksa ukuran background mengikuti layar
    size = game.size;

    parallax = await game.loadParallax(
      [
        ParallaxImageData('background/Summer8.png'),
      ],
      baseVelocity: Vector2(0, 0),
      velocityMultiplierDelta: Vector2(1.0, 0),
      repeat: ImageRepeat.repeat, // Ulang di X dan Y agar penuh
    );
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = size;
  }
}
