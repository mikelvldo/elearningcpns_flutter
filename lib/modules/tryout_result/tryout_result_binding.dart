import 'package:get/get.dart';

import 'tryout_result_view_model.dart';

class TryoutResultBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TryoutResultViewModel>(() => TryoutResultViewModel());
  }
}
