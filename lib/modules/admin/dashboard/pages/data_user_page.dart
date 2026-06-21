import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data_user/admin_data_user_view.dart';
import '../data_user/admin_data_user_viewmodel.dart';
import '../admin_dashboard_viewmodel.dart';

class DataUserPage extends StatelessWidget {
  DataUserPage({super.key});

  final dashboardC = Get.find<AdminDashboardViewModel>();

  @override
  Widget build(BuildContext context) {
    // pastikan ViewModel ter-inject saat halaman ini dibuat
    Get.put(AdminDataUserViewModel(), permanent: false);

    // 🔥 AUTO SELECT SIDEBAR KE DATA USER
    WidgetsBinding.instance.addPostFrameCallback((_) {
      dashboardC.setActiveMenu(2); // index Data User
    });
    Get.find<AdminDashboardViewModel>().syncSidebar(2);

    return AdminDataUserView(); // ❌ jangan const
  }
}
