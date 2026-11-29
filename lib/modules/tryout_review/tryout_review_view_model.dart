import 'package:get/get.dart';

import '../../data/models/tryout.dart';
import '../tryout_result/tryout_result_args.dart';

class TryoutReviewViewModel extends GetxController {
  late final TryoutResultArgs args = Get.arguments as TryoutResultArgs;

  /// null = semua subtes.
  final section = Rxn<TryoutSection>();
  final onlyMistakes = false.obs;

  void selectSection(TryoutSection? value) => section.value = value;

  void toggleMistakes() => onlyMistakes.value = !onlyMistakes.value;

  /// true bila jawaban kurang tepat: TWK/TIU salah atau kosong,
  /// TKP belum memilih opsi bernilai tertinggi.
  bool isMistake(int index) {
    final q = args.questions[index];
    return q.scoreOf(args.answers[index]) < q.options[q.bestIndex].score;
  }

  /// Index soal yang lolos filter aktif.
  List<int> get visibleIndices {
    final s = section.value;
    return [
      for (var i = 0; i < args.questions.length; i++)
        if ((s == null || args.questions[i].section == s) &&
            (!onlyMistakes.value || isMistake(i)))
          i,
    ];
  }
}
