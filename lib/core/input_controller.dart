import 'package:flutter/services.dart';

/// Sistem Input Global yang menangkap sinyal langsung dari Flutter.
class InputController {
  static final InputController instance = InputController();

  bool leftPressed = false;
  bool rightPressed = false;
  bool jumpPressed = false;

  void handleKeyEvent(KeyEvent event) {
    final isDown = event is KeyDownEvent || event is KeyRepeatEvent;
    final key = event.logicalKey;

    if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.keyA) {
      leftPressed = isDown;
    }
    if (key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.keyD) {
      rightPressed = isDown;
    }
    if (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.keyW) {
      jumpPressed = isDown;
    }
  }
}
