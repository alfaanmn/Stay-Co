import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data_villa/admin_data_villa_view.dart';
import '../data_villa/admin_data_villa_viewmodel.dart';
import '../admin_dashboard_viewmodel.dart';

class DataVillaPage extends StatelessWidget {
  DataVillaPage({super.key}) {
    // register viewmodel khusus data villa
    Get.put(AdminDataVillaViewModel(), permanent: false);
  }

  final dashboardC = Get.find<AdminDashboardViewModel>();

  @override
  Widget build(BuildContext context) {
    // 🔥 SATU BARIS INI SAJA
    dashboardC.syncSidebar(1); // Data Villa

    return AdminDataVillaView();
  }
}
