import 'tryout.dart';

/// Satu pilihan jawaban. TWK/TIU: kunci bernilai 5, lainnya 0.
/// TKP: setiap pilihan bernilai 1..5.
class TryoutOption {
  const TryoutOption({required this.text, required this.score});

  final String text;
  final int score;

  factory TryoutOption.fromMap(Map<String, dynamic> map) => TryoutOption(
        text: (map['text'] as String?) ?? '',
        score: (map['score'] as num?)?.toInt() ?? 0,
      );
}

class TryoutQuestion {
  const TryoutQuestion({
    required this.id,
    required this.order,
    required this.section,
    required this.category,
    required this.text,
    required this.options,
    required this.explanation,
  });

  final String id;
  final int order;
  final TryoutSection section;
  final String category;
  final String text;
  final List<TryoutOption> options;
  final String explanation;

  /// Index pilihan dengan skor tertinggi (kunci TWK/TIU, jawaban terbaik TKP).
  int get bestIndex {
    var best = 0;
    for (var i = 1; i < options.length; i++) {
      if (options[i].score > options[best].score) best = i;
    }
    return best;
  }

  int scoreOf(int? selected) =>
      selected == null || selected < 0 || selected >= options.length
          ? 0
          : options[selected].score;

  factory TryoutQuestion.fromMap(String id, Map<String, dynamic> map) {
    final rawOptions = (map['options'] as List<dynamic>? ?? const []);
    return TryoutQuestion(
      id: id,
      order: (map['order'] as num?)?.toInt() ?? 0,
      section: TryoutSection.fromCode(map['section'] as String?),
      category: (map['category'] as String?) ?? '',
      text: (map['text'] as String?) ?? '',
      options: rawOptions
          .map((e) => TryoutOption.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      explanation: (map['explanation'] as String?) ?? '',
    );
  }
}
