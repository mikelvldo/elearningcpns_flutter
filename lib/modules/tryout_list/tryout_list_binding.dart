import 'package:get/get.dart';

import 'tryout_list_view_model.dart';

class TryoutListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TryoutListViewModel>(() => TryoutListViewModel(Get.find()));
  }
}
