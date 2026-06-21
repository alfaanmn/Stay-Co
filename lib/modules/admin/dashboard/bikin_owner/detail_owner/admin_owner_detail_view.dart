import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'admin_owner_detail_viewmodel.dart';

class AdminOwnerDetailView
    extends GetView<AdminOwnerDetailViewModel> {
  const AdminOwnerDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          'Detail Owner',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: controller.loadDetail,
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (controller.errorMessage.value.isNotEmpty) {
            return Center(
              child: Text(
                controller.errorMessage.value,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            );
          }

          return ListView(
            children: [
              // =============================
              // INFORMASI OWNER
              // =============================
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Informasi Owner',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 14),

                    _row('UID', controller.ownerId.value),
                    _row('Nama', controller.name.value),
                    _row('Email', controller.email.value),
                    _row('Telepon', controller.phone.value),
                    _row('Role', controller.role.value),

                    _row(
                      'Status',
                      controller.isActive.value
                          ? 'Aktif'
                          : 'Nonaktif',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // =============================
              // VILLA OWNER
              // =============================
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Villa Milik Owner',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 14),

                    Text(
                      'Total Villa: ${controller.totalVilla.value}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (controller.villaNames.isEmpty)
                      const Text(
                        'Owner ini belum punya villa.',
                        style: TextStyle(color: Colors.grey),
                      )
                    else
                      ...controller.villaNames.map(
                        (n) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            '• $n',
                            style: const TextStyle(
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  // =============================
  // CARD (STRUKTUR ASLI)
  // =============================
  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            offset: const Offset(0, 6),
            color: Colors.black.withOpacity(0.05),
          ),
        ],
      ),
      child: child,
    );
  }

  // =============================
  // ROW (STRUKTUR ASLI)
  // =============================
  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }
}
