/// Pusat semua konstanta game.
/// Ubah angka di sini untuk menyesuaikan tampilan.
class GameConstants {
  // ─── Ukuran Layar Logika ─────────────────────────────────
  // Ini adalah "kanvas" game. Kamera akan menyesuaikan zoom
  // agar selalu pas di layar HP berapa pun ukurannya.
  static const double gameWidth  = 640.0;
  static const double gameHeight = 360.0;

  // ─── Tile ────────────────────────────────────────────────
  // tileset.png = 256 × 192 px
  // Kita asumsikan grid 16×12 tile → tiap tile 16 × 16 px
  static const double tileSize = 16.0;
  // Diperbesar 2× agar terlihat jelas di layar HP
  static const double tileScale = 2.0;
  // Ukuran tile final di dunia game (32px)
  static const double scaledTile = tileSize * tileScale;

  // ─── Peta (Level) ────────────────────────────────────────
  // Baris ke berapa ground row-nya (0-indexed)
  // Baris 9 × 32px = Y 288 → ini adalah posisi tanah
  static const int groundRow = 9;

  // ─── Player ──────────────────────────────────────────────
  // Ukuran frame asli di player_idle.png
  // player_idle.png = 960 × 96 px → 10 frame berjejer → tiap frame = 96 × 96 px
  static const double playerFrameW = 96.0;
  static const double playerFrameH = 96.0;

  // Ukuran render di dunia game (sama dengan frame asli)
  static const double playerDisplayW = playerFrameW;
  static const double playerDisplayH = playerFrameH;

  // Posisi spawn X awal
  static const double playerSpawnX = 80.0;

  // Posisi spawn Y = tepat di atas tanah
  // groundRow * scaledTile = 9 * 32 = 288
  static double get playerSpawnY => groundRow * scaledTile;

  // ─── Fisika Player ────────────────────────────────────────
  static const double gravity    = 1000.0; // percepatan jatuh
  static const double jumpForce  = -500.0; // lebih tinggi
  static const double moveSpeed  = 250.0;  // Kecepatan lari yang lebih santai
}
