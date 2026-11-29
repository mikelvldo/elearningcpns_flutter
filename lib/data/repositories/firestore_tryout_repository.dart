import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants/firestore_paths.dart';
import '../models/tryout.dart';
import '../models/tryout_question.dart';
import '../models/tryout_result.dart';
import 'tryout_repository.dart';

/// Membaca paket & soal tryout dari Firestore dan menyimpan hasil pengguna.
class FirestoreTryoutRepository implements TryoutRepository {
  FirestoreTryoutRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>>? get _resultsRef {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    return _db
        .collection(FirestorePaths.users)
        .doc(uid)
        .collection(FirestorePaths.tryoutResults);
  }

  @override
  Future<List<Tryout>> getTryouts() async {
    // Hanya orderBy (tanpa where) agar tidak butuh composite index;
    // paket yang is_published == false disaring di sini.
    final snapshot = await _db
        .collection(FirestorePaths.tryouts)
        .orderBy(FirestoreFields.order)
        .get();

    return snapshot.docs
        .where((d) => d.data()[FirestoreFields.isPublished] != false)
        .map((d) => Tryout.fromMap(d.id, d.data()))
        .toList();
  }

  @override
  Future<List<TryoutQuestion>> getQuestions(String tryoutId) async {
    final snapshot = await _db
        .collection(FirestorePaths.tryouts)
        .doc(tryoutId)
        .collection(FirestorePaths.tryoutQuestions)
        .orderBy(FirestoreFields.order)
        .get();

    return snapshot.docs
        .map((d) => TryoutQuestion.fromMap(d.id, d.data()))
        .toList();
  }

  @override
  Future<void> saveResult(TryoutResult result) async {
    final ref = _resultsRef;
    if (ref == null) return;
    await ref.add({
      ...result.toMap(),
      FirestoreFields.finishedAt: FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<Map<String, TryoutResult>> getLatestResults() async {
    final ref = _resultsRef;
    if (ref == null) return {};

    final snapshot = await ref
        .orderBy(FirestoreFields.finishedAt, descending: true)
        .limit(200)
        .get();

    final latest = <String, TryoutResult>{};
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final ts = data[FirestoreFields.finishedAt];
      final result = TryoutResult.fromMap(
        data,
        finishedAt: ts is Timestamp ? ts.toDate() : null,
      );
      latest.putIfAbsent(result.tryoutId, () => result); // terbaru dulu
    }
    return latest;
  }
}
