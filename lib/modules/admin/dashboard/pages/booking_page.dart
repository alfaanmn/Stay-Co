import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../admin_dashboard_viewmodel.dart';

class BookingPage extends StatelessWidget {
  BookingPage({super.key});

  final dashboardC = Get.find<AdminDashboardViewModel>();

  @override
  Widget build(BuildContext context) {
    // 🔥 AUTO SELECT SIDEBAR KE BOOKING
    WidgetsBinding.instance.addPostFrameCallback((_) {
      dashboardC.setActiveMenu(3); // index Booking & Pembayaran
    });
    Get.find<AdminDashboardViewModel>().syncSidebar(3);

    return const Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Booking & Pembayaran',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'TODO: Tabel booking + status pembayaran, filter tanggal, dll.',
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
