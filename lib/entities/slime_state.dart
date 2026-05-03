enum SlimeState {
  idle,      // Default: diam di tempat
  run,       // Mengejar player jika dalam jarak deteksi
  jump,      // Melompat (fase naik)
  jumpDown,  // Melompat (fase turun)
  ability,   // Menembakkan duri ke player
  hit,       // Kena serangan player (animasi singkat, tidak loop)
  death,     // Mati (animasi tidak loop, lalu removeFromParent)
}
