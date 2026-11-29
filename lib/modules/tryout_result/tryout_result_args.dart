import '../../data/models/tryout.dart';
import '../../data/models/tryout_question.dart';
import '../../data/models/tryout_result.dart';

/// Dipakai bersama oleh layar hasil dan layar pembahasan.
class TryoutResultArgs {
  const TryoutResultArgs({
    required this.tryout,
    required this.questions,
    required this.answers,
    required this.result,
    required this.saved,
  });

  final Tryout tryout;
  final List<TryoutQuestion> questions;
  final List<int?> answers;
  final TryoutResult result;

  /// false bila hasil gagal dikirim ke Firestore (mis. sedang offline).
  final bool saved;
}
