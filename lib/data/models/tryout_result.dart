import 'tryout.dart';
import 'tryout_question.dart';

/// Hasil satu kali pengerjaan tryout.
class TryoutResult {
  const TryoutResult({
    required this.tryoutId,
    required this.tryoutTitle,
    required this.scoreTwk,
    required this.scoreTiu,
    required this.scoreTkp,
    required this.maxScore,
    required this.passed,
    required this.answeredCount,
    required this.totalQuestions,
    required this.durationUsedSeconds,
    required this.timedOut,
    this.finishedAt,
  });

  final String tryoutId;
  final String tryoutTitle;
  final int scoreTwk;
  final int scoreTiu;
  final int scoreTkp;
  final int maxScore;
  final bool passed;
  final int answeredCount;
  final int totalQuestions;
  final int durationUsedSeconds;
  final bool timedOut;
  final DateTime? finishedAt;

  int get totalScore => scoreTwk + scoreTiu + scoreTkp;

  int scoreOf(TryoutSection s) {
    switch (s) {
      case TryoutSection.twk:
        return scoreTwk;
      case TryoutSection.tiu:
        return scoreTiu;
      case TryoutSection.tkp:
        return scoreTkp;
    }
  }

  /// Menghitung nilai: jumlah skor opsi terpilih per subtes. Lolos bila
  /// ketiga subtes mencapai passing grade paket (aturan formasi umum).
  factory TryoutResult.calculate({
    required Tryout tryout,
    required List<TryoutQuestion> questions,
    required List<int?> answers,
    required int durationUsedSeconds,
    required bool timedOut,
  }) {
    final scores = {for (final s in TryoutSection.values) s: 0};
    var answered = 0;
    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      final selected = answers[i];
      if (selected != null) answered++;
      scores[q.section] = scores[q.section]! + q.scoreOf(selected);
    }
    final passed = TryoutSection.values
        .every((s) => scores[s]! >= tryout.passingOf(s));

    return TryoutResult(
      tryoutId: tryout.id,
      tryoutTitle: tryout.title,
      scoreTwk: scores[TryoutSection.twk]!,
      scoreTiu: scores[TryoutSection.tiu]!,
      scoreTkp: scores[TryoutSection.tkp]!,
      maxScore: tryout.maxScore,
      passed: passed,
      answeredCount: answered,
      totalQuestions: questions.length,
      durationUsedSeconds: durationUsedSeconds,
      timedOut: timedOut,
    );
  }

  Map<String, dynamic> toMap() => {
        'tryout_id': tryoutId,
        'tryout_title': tryoutTitle,
        'score_twk': scoreTwk,
        'score_tiu': scoreTiu,
        'score_tkp': scoreTkp,
        'max_score': maxScore,
        'passed': passed,
        'answered_count': answeredCount,
        'total_questions': totalQuestions,
        'duration_used_seconds': durationUsedSeconds,
        'timed_out': timedOut,
      };

  factory TryoutResult.fromMap(Map<String, dynamic> map, {DateTime? finishedAt}) {
    int n(String key) => (map[key] as num?)?.toInt() ?? 0;
    return TryoutResult(
      tryoutId: (map['tryout_id'] as String?) ?? '',
      tryoutTitle: (map['tryout_title'] as String?) ?? '',
      scoreTwk: n('score_twk'),
      scoreTiu: n('score_tiu'),
      scoreTkp: n('score_tkp'),
      maxScore: n('max_score'),
      passed: (map['passed'] as bool?) ?? false,
      answeredCount: n('answered_count'),
      totalQuestions: n('total_questions'),
      durationUsedSeconds: n('duration_used_seconds'),
      timedOut: (map['timed_out'] as bool?) ?? false,
      finishedAt: finishedAt,
    );
  }
}
