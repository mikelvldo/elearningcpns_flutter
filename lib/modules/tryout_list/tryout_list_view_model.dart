import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../data/models/tryout.dart';
import '../../data/models/tryout_result.dart';
import '../../data/repositories/tryout_repository.dart';

class TryoutListViewModel extends GetxController {
  TryoutListViewModel(this._repository);

  final TryoutRepository _repository;

  final tryouts = <Tryout>[].obs;
  final latestResults = <String, TryoutResult>{}.obs;
  final isLoading = true.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      tryouts.assignAll(await _repository.getTryouts());
    } catch (_) {
      errorMessage.value = 'Gagal memuat tryout. Periksa koneksi lalu coba lagi.';
    } finally {
      isLoading.value = false;
    }
    refreshResults();
  }

  /// Dipanggil juga dari layar ujian setelah hasil tersimpan.
  Future<void> refreshResults() async {
    try {
      latestResults.assignAll(await _repository.getLatestResults());
    } catch (_) {
      // Hasil lama hanya pelengkap; gagal dibaca tidak perlu mengganggu.
    }
  }

  void open(Tryout tryout) => Get.toNamed(Routes.tryoutIntro, arguments: tryout);
}
