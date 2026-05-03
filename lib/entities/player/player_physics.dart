import 'package:flame/components.dart';
import '../../core/constants.dart';

class PlayerPhysics {
  Vector2 velocity = Vector2.zero();
  bool isOnGround = false;

  PlayerPhysics({required double groundY});

  void setHorizontal(double speed) {
    velocity.x = speed;
  }

  void stopHorizontal() {
    velocity.x = 0;
  }

  bool tryJump() {
    if (!isOnGround) return false;
    velocity.y = GameConstants.jumpForce;
    isOnGround = false;
    return true;
  }

  Vector2 update(double dt, Vector2 currentPos, double currentGroundY, double nextGroundY) {
    // 1. Cek apakah player masih di atas tanah?
    // Jika currentGroundY jauh di bawah player (lubang), maka player tidak lagi di tanah
    if (isOnGround && currentPos.y < currentGroundY - 2) {
      isOnGround = false;
    }

    // 2. Terapkan Gravitasi jika tidak di tanah
    if (!isOnGround) {
      velocity.y += GameConstants.gravity * dt;
    }

    double newX = currentPos.x + velocity.x * dt;
    
    // ✅ CEK DINDING (Horizontal Collision):
    // Jika tanah di depan (nextGroundY) jauh lebih tinggi (naik > 10px) 
    // daripada posisi kaki player saat ini (currentPos.y), maka itu adalah dinding.
    // Player harus melompat agar posisi Y mereka lebih tinggi dari nextGroundY untuk lewat.
    if (nextGroundY < currentPos.y - 10) {
      newX = currentPos.x;
      velocity.x = 0; 
    }

    // ✅ BATAS DUNIA: Player tidak bisa keluar dari x=0 sampai x=6000
    if (newX < 0) newX = 0;
    if (newX > 6000) newX = 6000;
    double newY = currentPos.y + velocity.y * dt;

    // 3. Logika Mendarat: Jika sedang jatuh dan posisi Y melewati batas tanah
    if (velocity.y >= 0 && newY >= currentGroundY) {
      newY = currentGroundY; // SNAP ke permukaan tanah
      velocity.y = 0;
      isOnGround = true;
    }

    // 4. Respawn jika jatuh ke jurang dalam
    if (newY > 800) {
      newX = GameConstants.playerSpawnX;
      newY = 100; // Muncul lagi dari atas
      velocity = Vector2.zero();
      isOnGround = false;
    }

    return Vector2(newX, newY);
  }
}
