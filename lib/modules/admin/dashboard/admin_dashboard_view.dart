import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'admin_dashboard_viewmodel.dart';
import 'widgets/sidebar_widget.dart';
import 'widgets/top_bar_widget.dart';
import 'widgets/stats_section_widget.dart';
import 'widgets/content_area_widget.dart';

class AdminDashboardView extends GetView<AdminDashboardViewModel> {
  AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final dashboardC = controller; // ✅ ambil SEKALI aja

    return Scaffold(
      backgroundColor: const Color(0xFFF3E9FF),

      // ❌ FLOATING ACTION BUTTON DIHAPUS TOTAL

      body: SafeArea(
        child: Row(
          children: [
            // =========================
            // SIDEBAR
            // =========================
            SidebarWidget(controller: dashboardC),

            // =========================
            // MAIN CONTENT
            // =========================
            Expanded(
              child: Column(
                children: [
                  // TOP BAR
                  TopBarWidget(controller: dashboardC),

                  const SizedBox(height: 16),

                  // STAT CARDS (HIDDEN SAAT MENU PESAN)
                  Obx(() {
                    if (dashboardC.currentMenuTitle.toLowerCase() == 'pesan') {
                      return const SizedBox.shrink();
                    }
                    return StatsSectionWidget(controller: dashboardC);
                  }),

                  const SizedBox(height: 16),

                  // CONTENT AREA
                  Expanded(
                    child: ContentAreaWidget(controller: dashboardC),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
