import '../models/tryout.dart';
import '../models/tryout_question.dart';
import '../models/tryout_result.dart';

abstract class TryoutRepository {
  /// Daftar paket tryout (urut `order`). Jumlahnya mengikuti isi Firestore.
  Future<List<Tryout>> getTryouts();

  /// Seluruh soal satu paket, urut `order`.
  Future<List<TryoutQuestion>> getQuestions(String tryoutId);

  /// Menyimpan hasil ke users/{uid}/tryout_results.
  Future<void> saveResult(TryoutResult result);

  /// Hasil terbaru milik pengguna, dipetakan per tryout id.
  Future<Map<String, TryoutResult>> getLatestResults();
}
