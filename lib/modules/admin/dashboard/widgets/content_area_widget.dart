import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:utp_flutter/modules/admin/booking_payment/admin_booking_payment_view.dart';
import 'package:utp_flutter/modules/admin/admin_messages/admin_messages_view.dart';

import '../admin_dashboard_viewmodel.dart';

// PAGES
import '../../dashboard/pages/dashboard_page.dart';
import '../../dashboard/pages/data_villa_page.dart';
import '../../dashboard/pages/data_user_page.dart';
import '../../dashboard/pages/bikin_owner_page.dart';

class ContentAreaWidget extends StatelessWidget {
  final AdminDashboardViewModel controller;
  const ContentAreaWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final index = controller.selectedMenuIndex.value;

      Widget child;
      switch (index) {
        case 0:
          child = DashboardPage();
          break;
        case 1:
          child = DataVillaPage();
          break;
        case 2:
          child = DataUserPage();
          break;
        case 3:
          child = const AdminBookingPaymentView();
          break;
        case 4:
          child = AdminMessagesView();
          break;
        case 5:
          child = BikinOwnerPage();
          break;
        default:
          child = DashboardPage();
      }

      return Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              blurRadius: 14,
              offset: const Offset(0, 6),
              color: Colors.black.withOpacity(0.06),
            ),
          ],
        ),
        child: child,
      );
    });
  }
}
