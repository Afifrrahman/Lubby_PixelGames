import 'dart:math';
import 'package:flutter/material.dart';

/// Callback ketika user menekan tombol Play
typedef OnPlayPressed = void Function();

class TitleScreen extends StatefulWidget {
  final OnPlayPressed onPlay;

  const TitleScreen({super.key, required this.onPlay});

  @override
  State<TitleScreen> createState() => _TitleScreenState();
}

class _TitleScreenState extends State<TitleScreen>
    with TickerProviderStateMixin {
  // ─── Animasi Controller ─────────────────────────────────
  late AnimationController _floatCtrl;   // Judul naik-turun
  late AnimationController _glowCtrl;    // Glow efek judul
  late AnimationController _blinkCtrl;   // Kedip teks "TAP TO PLAY"
  late AnimationController _fadeCtrl;    // Fade-out saat play ditekan
  late AnimationController _bgCtrl;      // Parallax bintang

  late Animation<double> _floatAnim;
  late Animation<double> _glowAnim;
  late Animation<double> _blinkAnim;
  late Animation<double> _fadeAnim;

  bool _isExiting = false;

  // ─── Bintang acak ───────────────────────────────────────
  final List<_Star> _stars = List.generate(
    80,
    (_) => _Star(
      x: Random().nextDouble(),
      y: Random().nextDouble() * 0.65, // hanya di area langit
      size: Random().nextDouble() * 2.0 + 0.5,
      speed: Random().nextDouble() * 0.0002 + 0.00005,
      alpha: Random().nextDouble(),
    ),
  );

  @override
  void initState() {
    super.initState();

    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _floatAnim = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut),
    );

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );

    _blinkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _blinkAnim = Tween<double>(begin: 0.2, end: 1.0).animate(_blinkCtrl);

    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    _glowCtrl.dispose();
    _blinkCtrl.dispose();
    _bgCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  /// Dipanggil saat user tap/klik PLAY
  void _handlePlay() {
    if (_isExiting) return;
    setState(() => _isExiting = true);

    // 1. Jalankan animasi fade-out
    _fadeCtrl.forward();

    // 2. Setelah fade selesai, panggil callback onPlay
    _fadeCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onPlay();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _fadeAnim,
      builder: (ctx, _) {
        return Opacity(
          opacity: _fadeAnim.value,
          child: GestureDetector(
            onTap: _handlePlay, // Tap di mana saja
            child: Stack(
              children: [
                // ── 1. Overlay Hitam Transparan (Glassmorphism Effect) ──
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                  ),
                ),

                // ── 4. Konten judul (center) ────────────────────────
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Subtitle kecil di atas
                      const Text(
                        '◆  AN ADVENTURE AWAITS  ◆',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          color: Color(0xFF7ecfff),
                          letterSpacing: 3,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // ── JUDUL UTAMA ──
                      AnimatedBuilder(
                        animation: Listenable.merge([_floatAnim, _glowAnim]),
                        builder: (_, __) {
                          return Transform.translate(
                            offset: Offset(0, _floatAnim.value),
                            child: ShaderMask(
                              shaderCallback: (rect) => const LinearGradient(
                                colors: [
                                  Color(0xFFFFE566),
                                  Color(0xFFf5c842),
                                  Color(0xFFFFE566),
                                ],
                              ).createShader(rect),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'THE',
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 8,
                                      shadows: [
                                        Shadow(color: Colors.black, offset: Offset(2, 2)),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    'ADVENTURE',
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 48,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      height: 1.0,
                                      letterSpacing: 4,
                                      shadows: [
                                        Shadow(color: Color(0xFF8b6914), offset: Offset(4, 4)),
                                        Shadow(color: Colors.black, offset: Offset(6, 6)),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    'OF LUBBY THE LOST MAN',
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 2,
                                      shadows: [
                                        Shadow(color: Colors.black, offset: Offset(2, 2)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      // Garis pembatas
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: SizedBox(
                          width: 280,
                          height: 2,
                          child: DecoratedBox(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(colors: [
                                Colors.transparent,
                                Color(0xFFf5c842),
                                Colors.transparent,
                              ]),
                            ),
                          ),
                        ),
                      ),

                      // ── TOMBOL PLAY ──
                      _PixelButton(
                        label: '▶  PLAY',
                        onTap: _handlePlay,
                      ),

                      const SizedBox(height: 18),

                      // Teks kedip
                      AnimatedBuilder(
                        animation: _blinkAnim,
                        builder: (_, __) => Opacity(
                          opacity: _blinkAnim.value,
                          child: const Text(
                            '— OR TAP ANYWHERE —',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 10,
                              color: Colors.white54,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── 5. Corner dekorasi (pixel style) ───────────────
                ..._buildCorners(),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildCorners() {
    const color = Color(0x99f5c842);
    const size = 22.0;
    const thick = 3.0;
    const pad = 18.0;

    return [
      // Kiri Atas
      Positioned(
        top: pad, left: pad,
        child: _Corner(width: size, height: size, color: color, thick: thick,
            top: true, left: true),
      ),
      // Kanan Atas
      Positioned(
        top: pad, right: pad,
        child: _Corner(width: size, height: size, color: color, thick: thick,
            top: true, left: false),
      ),
      // Kiri Bawah
      Positioned(
        bottom: pad, left: pad,
        child: _Corner(width: size, height: size, color: color, thick: thick,
            top: false, left: true),
      ),
      // Kanan Bawah
      Positioned(
        bottom: pad, right: pad,
        child: _Corner(width: size, height: size, color: color, thick: thick,
            top: false, left: false),
      ),
    ];
  }
}

// ─────────────────────────────────────────────────────────────
// Widget Tombol Pixel
// ─────────────────────────────────────────────────────────────
class _PixelButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _PixelButton({required this.label, required this.onTap});

  @override
  State<_PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<_PixelButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 50),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 12),
          decoration: BoxDecoration(
            color: _pressed ? Colors.white.withOpacity(0.2) : Colors.transparent,
            border: Border.all(color: Colors.white, width: 1.0),
            boxShadow: [
              if (!_pressed)
                const BoxShadow(
                  color: Colors.black26,
                  offset: Offset(4, 4),
                ),
            ],
          ),
          child: Text(
            widget.label,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 4,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Silhouette Pemandangan (Pohon + Bukit)
// ─────────────────────────────────────────────────────────────
class _SceneSilhouette extends StatelessWidget {
  const _SceneSilhouette();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(MediaQuery.of(context).size.width, 160),
      painter: _SilhouettePainter(),
    );
  }
}

class _SilhouettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintFar = Paint()..color = const Color(0x661a3a1a);
    final paintMid = Paint()..color = const Color(0x991a3a1a);
    final paintNear = Paint()..color = const Color(0xFF0d200d);
    final groundPaint = Paint()..color = const Color(0xFF0d200d);

    // Tanah
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 40, size.width, 40),
      groundPaint,
    );

    // Bukit jauh
    _drawHill(canvas, paintFar, size.width * 0.1, size.height - 40, 180, 90);
    _drawHill(canvas, paintFar, size.width * 0.5, size.height - 40, 220, 110);
    _drawHill(canvas, paintFar, size.width * 0.85, size.height - 40, 160, 80);

    // Bukit tengah
    _drawHill(canvas, paintMid, size.width * 0.25, size.height - 40, 140, 70);
    _drawHill(canvas, paintMid, size.width * 0.7, size.height - 40, 170, 85);

    // Pohon kiri
    _drawTree(canvas, paintNear, size.width * 0.05, size.height - 40, 30, 70);
    _drawTree(canvas, paintNear, size.width * 0.12, size.height - 40, 22, 55);
    _drawTree(canvas, paintNear, size.width * 0.18, size.height - 40, 18, 45);

    // Pohon kanan
    _drawTree(canvas, paintNear, size.width * 0.82, size.height - 40, 26, 60);
    _drawTree(canvas, paintNear, size.width * 0.88, size.height - 40, 32, 75);
    _drawTree(canvas, paintNear, size.width * 0.95, size.height - 40, 20, 50);
  }

  void _drawHill(Canvas canvas, Paint p, double cx, double baseY,
      double w, double h) {
    final path = Path()
      ..moveTo(cx - w / 2, baseY)
      ..quadraticBezierTo(cx, baseY - h, cx + w / 2, baseY)
      ..close();
    canvas.drawPath(path, p);
  }

  void _drawTree(Canvas canvas, Paint p, double cx, double baseY,
      double w, double h) {
    // Batang
    canvas.drawRect(
      Rect.fromCenter(
          center: Offset(cx, baseY - 12),
          width: w * 0.25,
          height: 24),
      p,
    );
    // Mahkota segitiga
    final path = Path()
      ..moveTo(cx, baseY - h)
      ..lineTo(cx - w / 2, baseY - h * 0.4)
      ..lineTo(cx + w / 2, baseY - h * 0.4)
      ..close();
    canvas.drawPath(path, p);

    final path2 = Path()
      ..moveTo(cx, baseY - h * 0.65)
      ..lineTo(cx - w * 0.6, baseY - h * 0.15)
      ..lineTo(cx + w * 0.6, baseY - h * 0.15)
      ..close();
    canvas.drawPath(path2, p);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─────────────────────────────────────────────────────────────
// Painter Bintang
// ─────────────────────────────────────────────────────────────
class _Star {
  double x, y, size, speed, alpha;
  _Star({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.alpha,
  });
}

class _StarPainter extends CustomPainter {
  final List<_Star> stars;
  _StarPainter(this.stars);

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in stars) {
      final twinkle = (sin(s.alpha * 6.28) + 1) / 2;
      final opacity = 0.2 + twinkle * 0.75;
      s.alpha += s.speed * 10;
      final paint = Paint()
        ..color = Color.fromRGBO(255, 255, 200, opacity);
      canvas.drawCircle(
        Offset(s.x * size.width, s.y * size.height),
        s.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) => true;
}

// ─────────────────────────────────────────────────────────────
// Widget Corner Dekorasi
// ─────────────────────────────────────────────────────────────
class _Corner extends StatelessWidget {
  final double width, height, thick;
  final Color color;
  final bool top, left;

  const _Corner({
    required this.width,
    required this.height,
    required this.thick,
    required this.color,
    required this.top,
    required this.left,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _CornerPainter(
            color: color, thick: thick, top: top, left: left),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final double thick;
  final bool top, left;

  _CornerPainter(
      {required this.color,
      required this.thick,
      required this.top,
      required this.left});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thick
      ..style = PaintingStyle.stroke;

    final path = Path();
    if (top && left) {
      path.moveTo(0, size.height);
      path.lineTo(0, 0);
      path.lineTo(size.width, 0);
    } else if (top && !left) {
      path.moveTo(0, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width, size.height);
    } else if (!top && left) {
      path.moveTo(0, 0);
      path.lineTo(0, size.height);
      path.lineTo(size.width, size.height);
    } else {
      path.moveTo(0, size.height);
      path.lineTo(size.width, size.height);
      path.lineTo(size.width, 0);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}