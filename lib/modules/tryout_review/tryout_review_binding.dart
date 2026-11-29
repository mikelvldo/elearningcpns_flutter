import 'package:get/get.dart';

import 'tryout_review_view_model.dart';

class TryoutReviewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TryoutReviewViewModel>(() => TryoutReviewViewModel());
  }
}
