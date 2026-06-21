import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../bikin_owner/admin_data_owner_view.dart';
import '../bikin_owner/admin_data_owner_viewmodel.dart';
import '../admin_dashboard_viewmodel.dart';

class BikinOwnerPage extends StatelessWidget {
  BikinOwnerPage({super.key}) {
    // Mendaftarkan ViewModel untuk Data Owner
    Get.put(AdminDataOwnerViewModel(), permanent: false);
  }

  final dashboardC = Get.find<AdminDashboardViewModel>();

  @override
  Widget build(BuildContext context) {
    // 🔥 AUTO SELECT SIDEBAR KE BIKIN OWNER
    WidgetsBinding.instance.addPostFrameCallback((_) {
      dashboardC.setActiveMenu(5); // index Bikin Akun Owner
    });
    Get.find<AdminDashboardViewModel>().syncSidebar(5);

    return AdminDataOwnerView(); // ❌ jangan const
  }
}
