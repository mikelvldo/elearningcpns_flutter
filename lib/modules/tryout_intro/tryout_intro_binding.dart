import 'package:get/get.dart';

import 'tryout_intro_view_model.dart';

class TryoutIntroBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TryoutIntroViewModel>(() => TryoutIntroViewModel());
  }
}
