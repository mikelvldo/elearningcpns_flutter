/// 1423 -> "23 mnt", 5400 -> "1j 30m"
String formatDuration(int seconds) {
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  if (hours > 0) return minutes == 0 ? '${hours}j' : '${hours}j ${minutes}m';
  return '${minutes < 1 ? 1 : minutes} mnt';
}

String levelLabel(String level) {
  switch (level) {
    case 'beginner':
      return 'Pemula';
    case 'intermediate':
      return 'Menengah';
    case 'advanced':
      return 'Lanjutan';
    default:
      return level;
  }
}

/// 3725 -> "01:02:05" (format jam CAT BKN).
String formatClock(int seconds) {
  final s = seconds < 0 ? 0 : seconds;
  final h = (s ~/ 3600).toString().padLeft(2, '0');
  final m = ((s % 3600) ~/ 60).toString().padLeft(2, '0');
  final sec = (s % 60).toString().padLeft(2, '0');
  return '$h:$m:$sec';
}
