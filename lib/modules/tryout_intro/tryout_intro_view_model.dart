import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../data/models/tryout.dart';
import '../tryout_exam/tryout_exam_args.dart';

class TryoutIntroViewModel extends GetxController {
  /// Dikirim dari daftar tryout lewat Get.toNamed(arguments: tryout).
  late final Tryout tryout = Get.arguments as Tryout;

  final agreed = false.obs;

  void toggleAgreed(bool? value) => agreed.value = value ?? false;

  /// offNamed: halaman petunjuk diganti halaman ujian, sehingga tombol
  /// kembali dari hasil ujian langsung menuju daftar tryout.
  void start() {
    if (!agreed.value) return;
    Get.offNamed(Routes.tryoutExam, arguments: TryoutExamArgs(tryout));
  }
}
