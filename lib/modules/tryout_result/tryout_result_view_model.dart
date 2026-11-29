import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../data/models/tryout.dart';
import 'tryout_result_args.dart';

class TryoutResultViewModel extends GetxController {
  late final TryoutResultArgs args = Get.arguments as TryoutResultArgs;

  /// Jumlah jawaban benar (skor 5) pada subtes TWK / TIU.
  int correctIn(TryoutSection section) {
    var count = 0;
    for (var i = 0; i < args.questions.length; i++) {
      final q = args.questions[i];
      if (q.section == section &&
          q.scoreOf(args.answers[i]) == Tryout.pointsPerQuestion) {
        count++;
      }
    }
    return count;
  }

  int answeredIn(TryoutSection section) {
    var count = 0;
    for (var i = 0; i < args.questions.length; i++) {
      if (args.questions[i].section == section && args.answers[i] != null) {
        count++;
      }
    }
    return count;
  }

  void openReview() => Get.toNamed(Routes.tryoutReview, arguments: args);

  void backToList() => Get.until((r) => r.settings.name == Routes.tryout);
}
