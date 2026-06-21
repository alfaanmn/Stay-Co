import 'package:get/get.dart';
import 'package:utp_flutter/data/models/villa_model.dart';
import 'package:utp_flutter/data/repositories/villa_repository.dart';

class HomeViewModel extends GetxController {
  final VillaRepository _villaRepository;

  HomeViewModel(this._villaRepository);

  /// Title halaman (reactive)
  final title = 'Stay&Co'.obs;

  /// Semua villa
  final villas = <Villa>[].obs;

  /// 🔥 Villa populer (rating >= 4)
  final popularVillas = <Villa>[].obs;

  /// Status loading
  final isLoading = false.obs;

  /// Jika terjadi error
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadVillas();
  }

  /// Mengambil data dari Firestore lewat Repository
  Future<void> loadVillas() async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      final result = await _villaRepository.fetchVillas();

      // ======================
      // SEMUA VILLA (TETAP)
      // ======================
      villas.assignAll(result);

      // ======================
      // 🔥 FILTER VILLA POPULER
      // rating_avg >= 4
      // ======================
      popularVillas.assignAll(
        result
            .where((villa) => villa.ratingAvg >= 4)
            .toList()
          ..sort(
            (a, b) => b.ratingAvg.compareTo(a.ratingAvg),
          ),
      );

      // Update title (tidak diubah)
      title.value = "Stay&Co (${villas.length} villa)";
    } catch (e) {
      errorMessage.value = 'Gagal memuat data villa: $e';
    } finally {
      isLoading.value = false;
    }
  }

  /// Dipanggil saat user menekan tombol Refresh
  Future<void> refreshData() async {
    await loadVillas();
  }
}
