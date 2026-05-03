import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'game/my_game.dart';
import 'ui/title_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GameApp());
}

class GameApp extends StatelessWidget {
  const GameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: GameRoot(),
    );
  }
}

/// Root widget yang mengatur perpindahan antara Title Screen dan Game
class GameRoot extends StatefulWidget {
  const GameRoot({super.key});

  @override
  State<GameRoot> createState() => _GameRootState();
}

class _GameRootState extends State<GameRoot> {
  // Status layar: 'title' atau 'game'
  String _screen = 'title';

  // Instance game (dibuat di awal agar terlihat di background)
  late final MyGame _gameInstance;

  @override
  void initState() {
    super.initState();
    _gameInstance = MyGame();
    _gameInstance.isGameStarted = false; // Render tapi jangan gerak dulu
  }

  /// Dipanggil saat user tekan PLAY di title screen
  void _startGame() {
    setState(() {
      _screen = 'game';
      _gameInstance.isGameStarted = true; // Jalankan game
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── GAME selalu ada di background ────────────────────────
          GameWidget(game: _gameInstance),

          // ── TITLE SCREEN overlay ─────────────────────────────────
          if (_screen == 'title')
            TitleScreen(
              onPlay: _startGame,
            ),
        ],
      ),
    );
  }
}