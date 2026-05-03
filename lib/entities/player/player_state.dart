/// State animasi player.
/// Pisahkan di file sendiri agar bisa dipakai di mana saja tanpa import circular.
enum PlayerState {
  idle,
  jump,
  run,
  attack,
  shoot,      // Tembak diam
  runShoot,   // Tembak sambil lari
  death,
  hit,
}
