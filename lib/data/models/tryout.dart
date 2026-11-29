/// Subtes SKD. Di CAT BKN: TWK 30 soal, TIU 35 soal, TKP 45 soal.
enum TryoutSection {
  twk('twk', 'TWK', 'Tes Wawasan Kebangsaan'),
  tiu('tiu', 'TIU', 'Tes Intelegensia Umum'),
  tkp('tkp', 'TKP', 'Tes Karakteristik Pribadi');

  const TryoutSection(this.code, this.label, this.fullName);

  final String code;
  final String label;
  final String fullName;

  static TryoutSection fromCode(String? code) {
    for (final s in TryoutSection.values) {
      if (s.code == code) return s;
    }
    return TryoutSection.twk;
  }
}

int _toInt(dynamic value, int fallback) =>
    value is num ? value.toInt() : fallback;

/// Satu paket tryout (dokumen tryouts/{id}).
class Tryout {
  const Tryout({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.order,
    required this.durationMinutes,
    required this.twkCount,
    required this.tiuCount,
    required this.tkpCount,
    required this.passingTwk,
    required this.passingTiu,
    required this.passingTkp,
  });

  final String id;
  final String title;
  final String subtitle;
  final String description;
  final int order;
  final int durationMinutes;
  final int twkCount;
  final int tiuCount;
  final int tkpCount;
  final int passingTwk;
  final int passingTiu;
  final int passingTkp;

  /// Nilai maksimal per soal (jawaban benar TWK/TIU = 5, TKP maksimal 5).
  static const pointsPerQuestion = 5;

  int get totalQuestions => twkCount + tiuCount + tkpCount;
  int get durationSeconds => durationMinutes * 60;
  int get maxScore => totalQuestions * pointsPerQuestion;

  /// true bila komposisi sama dengan SKD resmi (30 + 35 + 45 = 110 soal).
  bool get isOfficialSize => twkCount == 30 && tiuCount == 35 && tkpCount == 45;

  int countOf(TryoutSection s) {
    switch (s) {
      case TryoutSection.twk:
        return twkCount;
      case TryoutSection.tiu:
        return tiuCount;
      case TryoutSection.tkp:
        return tkpCount;
    }
  }

  int maxOf(TryoutSection s) => countOf(s) * pointsPerQuestion;

  int passingOf(TryoutSection s) {
    switch (s) {
      case TryoutSection.twk:
        return passingTwk;
      case TryoutSection.tiu:
        return passingTiu;
      case TryoutSection.tkp:
        return passingTkp;
    }
  }

  factory Tryout.fromMap(String id, Map<String, dynamic> map) {
    return Tryout(
      id: id,
      title: (map['title'] as String?) ?? 'Tryout',
      subtitle: (map['subtitle'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      order: _toInt(map['order'], 0),
      durationMinutes: _toInt(map['duration_minutes'], 100),
      twkCount: _toInt(map['twk_count'], 30),
      tiuCount: _toInt(map['tiu_count'], 35),
      tkpCount: _toInt(map['tkp_count'], 45),
      passingTwk: _toInt(map['passing_twk'], 65),
      passingTiu: _toInt(map['passing_tiu'], 80),
      passingTkp: _toInt(map['passing_tkp'], 166),
    );
  }
}
