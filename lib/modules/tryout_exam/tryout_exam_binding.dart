import 'package:get/get.dart';

import 'tryout_exam_view_model.dart';

class TryoutExamBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TryoutExamViewModel>(() => TryoutExamViewModel(Get.find()));
  }
}
