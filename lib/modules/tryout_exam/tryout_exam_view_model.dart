import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../data/models/tryout.dart';
import '../../data/models/tryout_question.dart';
import '../../data/models/tryout_result.dart';
import '../../data/repositories/tryout_repository.dart';
import '../tryout_list/tryout_list_view_model.dart';
import '../tryout_result/tryout_result_args.dart';
import 'tryout_exam_args.dart';

/// Pilihan di dialog saat tombol kembali ditekan.
enum _ExitChoice { stay, quit, finish }

class TryoutExamViewModel extends GetxController {
  TryoutExamViewModel(this._repository);

  final TryoutRepository _repository;

  late final Tryout tryout = (Get.arguments as TryoutExamArgs).tryout;

  final questions = <TryoutQuestion>[].obs;
  final isLoading = true.obs;
  final errorMessage = RxnString();

  final currentIndex = 0.obs;

  /// Index opsi terpilih per soal (null = belum dijawab).
  final answers = <int?>[].obs;
  final flagged = <bool>[].obs;

  final remainingSeconds = 0.obs;
  final isSubmitting = false.obs;

  final scrollController = ScrollController();

  Timer? _timer;
  DateTime? _startedAt;
  DateTime? _endsAt;
  bool _finished = false;

  @override
  void onInit() {
    super.onInit();
    remainingSeconds.value = tryout.durationSeconds;
    loadQuestions();
  }

  @override
  void onClose() {
    _timer?.cancel();
    scrollController.dispose();
    super.onClose();
  }

  // ---------------------------------------------------------------- data

  Future<void> loadQuestions() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final result = await _repository.getQuestions(tryout.id);
      if (result.isEmpty) {
        errorMessage.value = 'Soal untuk paket ini belum tersedia.';
      } else {
        questions.assignAll(result);
        answers.assignAll(List<int?>.filled(result.length, null));
        flagged.assignAll(List<bool>.filled(result.length, false));
        currentIndex.value = 0;
        _startTimer(); // waktu baru berjalan setelah soal siap
      }
    } catch (_) {
      errorMessage.value = 'Gagal memuat soal. Periksa koneksi lalu coba lagi.';
    } finally {
      isLoading.value = false;
    }
  }

  // --------------------------------------------------------------- timer

  void _startTimer() {
    _timer?.cancel();
    _startedAt = DateTime.now();
    _endsAt = _startedAt!.add(Duration(seconds: tryout.durationSeconds));
    remainingSeconds.value = tryout.durationSeconds;

    // Berbasis jam dinding: tetap akurat walau aplikasi sempat di latar.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final left = (_endsAt!.difference(DateTime.now()).inMilliseconds / 1000)
          .ceil();
      remainingSeconds.value = left < 0 ? 0 : left;
      if (left <= 0) finish(timedOut: true);
    });
  }

  bool get isTimeLow {
    final threshold = (tryout.durationSeconds ~/ 10).clamp(60, 600);
    return remainingSeconds.value <= threshold;
  }

  // ---------------------------------------------------------- navigation

  TryoutQuestion get current => questions[currentIndex.value];

  bool get isFirst => currentIndex.value == 0;
  bool get isLast => currentIndex.value == questions.length - 1;

  void goTo(int index) {
    if (index < 0 || index >= questions.length) return;
    currentIndex.value = index;
    if (scrollController.hasClients) scrollController.jumpTo(0);
  }

  void previous() => goTo(currentIndex.value - 1);

  void next() {
    if (isLast) {
      requestFinish();
    } else {
      goTo(currentIndex.value + 1);
    }
  }

  void goToSection(TryoutSection section) {
    final index = questions.indexWhere((q) => q.section == section);
    if (index >= 0) goTo(index);
  }

  // ------------------------------------------------------------- answers

  /// Memilih opsi. Mengetuk opsi yang sama sekali lagi membatalkan jawaban.
  void select(int optionIndex) {
    final i = currentIndex.value;
    answers[i] = answers[i] == optionIndex ? null : optionIndex;
  }

  void toggleFlag() {
    final i = currentIndex.value;
    flagged[i] = !flagged[i];
  }

  int get answeredCount => answers.where((a) => a != null).length;
  int get flaggedCount => flagged.where((f) => f).length;
  int get unansweredCount => questions.length - answeredCount;

  int totalIn(TryoutSection s) => questions.where((q) => q.section == s).length;

  int answeredIn(TryoutSection s) {
    var count = 0;
    for (var i = 0; i < questions.length; i++) {
      if (questions[i].section == s && answers[i] != null) count++;
    }
    return count;
  }

  // -------------------------------------------------------------- finish

  Future<void> requestFinish() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Akhiri ujian?'),
        content: Text(
          'Terjawab $answeredCount dari ${questions.length} soal.\n'
          'Belum dijawab: $unansweredCount · Ragu-ragu: $flaggedCount.\n\n'
          'Setelah diakhiri, jawaban tidak dapat diubah.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Lanjut mengerjakan'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Ya, akhiri'),
          ),
        ],
      ),
    );
    if (confirmed == true) await finish();
  }

  /// Tombol kembali sistem / tombol silang di header.
  Future<void> onBackPressed() async {
    if (isLoading.value || errorMessage.value != null || _finished) {
      Get.back();
      return;
    }

    final choice = await Get.dialog<_ExitChoice>(
      AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Tinggalkan ujian?'),
        content: const Text(
          'Jika keluar, hasil tidak disimpan. Atau akhiri ujian sekarang agar '
          'jawaban yang sudah terisi dinilai.',
        ),
        actionsOverflowDirection: VerticalDirection.down,
        actions: [
          TextButton(
            onPressed: () => Get.back(result: _ExitChoice.stay),
            child: const Text('Lanjut mengerjakan'),
          ),
          TextButton(
            onPressed: () => Get.back(result: _ExitChoice.finish),
            child: const Text('Akhiri & nilai'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Get.back(result: _ExitChoice.quit),
            child: const Text('Keluar tanpa menyimpan'),
          ),
        ],
      ),
    );

    if (choice == _ExitChoice.quit) {
      _finished = true;
      _timer?.cancel();
      Get.back();
    } else if (choice == _ExitChoice.finish) {
      await finish();
    }
  }

  Future<void> finish({bool timedOut = false}) async {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();

    // Tutup dialog / sheet yang mungkin sedang terbuka (mis. saat waktu habis).
    for (var i = 0; i < 3; i++) {
      if (Get.isDialogOpen == true || Get.isBottomSheetOpen == true) Get.back();
    }

    isSubmitting.value = true;

    final used = _startedAt == null
        ? 0
        : DateTime.now()
            .difference(_startedAt!)
            .inSeconds
            .clamp(0, tryout.durationSeconds)
            .toInt();

    final result = TryoutResult.calculate(
      tryout: tryout,
      questions: questions.toList(),
      answers: answers.toList(),
      durationUsedSeconds: timedOut ? tryout.durationSeconds : used,
      timedOut: timedOut,
    );

    var saved = true;
    try {
      // Tanpa koneksi, tulisan Firestore antre dan terkirim nanti; jangan
      // biarkan pengguna menunggu hasilnya terlalu lama.
      await _repository.saveResult(result).timeout(const Duration(seconds: 8));
    } catch (_) {
      saved = false;
    }

    if (Get.isRegistered<TryoutListViewModel>()) {
      Get.find<TryoutListViewModel>().refreshResults();
    }

    Get.offNamed(
      Routes.tryoutResult,
      arguments: TryoutResultArgs(
        tryout: tryout,
        questions: questions.toList(),
        answers: answers.toList(),
        result: result,
        saved: saved,
      ),
    );
  }
}
