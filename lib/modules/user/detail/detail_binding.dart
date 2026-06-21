import 'package:get/get.dart';
import 'detail_viewmodel.dart';

class DetailBinding extends Bindings {
  final String villaId;
  final Map<String, dynamic> villaData;

  DetailBinding(this.villaId, this.villaData);

  @override
  void dependencies() {
    // =====================================================
    // DetailViewModel
    // - SATU controller per villa (pakai tag villaId)
    // - DI-INJECT SEKALI lewat Binding
    // =====================================================
    Get.lazyPut<DetailViewModel>(
      () => DetailViewModel(villaId, villaData),
      tag: villaId,
      fenix: false, // controller akan dihapus saat page ditutup
    );
  }
}
