import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';

class EffectUtils {
  static final Random _rng = Random();

  /// Membuat efek debu/kabut tanah di posisi tertentu
  static ParticleSystemComponent createDust(Vector2 position, {int count = 8, double speed = 50}) {
    return ParticleSystemComponent(
      particle: Particle.generate(
        count: count,
        lifespan: 0.5,
        generator: (i) {
          // Gerakan menyebar ke samping dan sedikit ke atas
          final direction = Vector2((_rng.nextDouble() - 0.5) * 2, -_rng.nextDouble());
          
          return AcceleratedParticle(
            position: position.clone(),
            speed: direction * speed,
            acceleration: Vector2(0, 50), // Perlahan melambat ke bawah
            child: ComputedParticle(
              renderer: (canvas, particle) {
                final paint = Paint()
                  ..color = Colors.white.withOpacity(0.5 * (1 - particle.progress)); // Semakin menghilang
                
                // Gambar bulatan debu kecil
                canvas.drawCircle(
                  Offset.zero, 
                  2 + (4 * particle.progress), // Semakin membesar sedikit
                  paint
                );
              },
            ),
          );
        },
      ),
    );
  }
}
