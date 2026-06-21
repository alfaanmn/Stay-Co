import 'package:get/get.dart';
import 'package:utp_flutter/modules/admin/booking_payment/admin_booking_payment_viewmodel.dart';
import 'package:utp_flutter/modules/admin/dashboard/admin_dashboard_viewmodel.dart';

class AdminDashboardBinding extends Bindings {
  @override
  void dependencies() {
    // =============================
    // 🔥 DASHBOARD VIEWMODEL (SINGLETON)
    // =============================
    Get.put<AdminDashboardViewModel>(
      AdminDashboardViewModel(),
      permanent: true, // ⬅️ PENTING
    );

    // =============================
    // BOOKING PAYMENT VM (BOLEH LAZY)
    // =============================
    Get.lazyPut<AdminBookingPaymentViewModel>(
      () => AdminBookingPaymentViewModel(),
    );
  }
}
