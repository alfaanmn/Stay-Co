import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'edit_villa/admin_edit_villa_view.dart';
import 'edit_villa/admin_edit_villa_binding.dart';

import 'admin_data_villa_viewmodel.dart';

class AdminDataVillaView extends GetView<AdminDataVillaViewModel> {
  const AdminDataVillaView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // =============================
            // HEADER
            // =============================
            Container(
              padding: const EdgeInsets.all(20),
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Data Villa',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Tabel data villa dari Firestore',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    tooltip: 'Refresh data',
                    icon: const Icon(Icons.refresh),
                    onPressed: () {
                      controller.loadVillas();
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // =============================
            // CONTENT
            // =============================
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (controller.errorMessage.isNotEmpty) {
                  return Center(
                    child: Text(
                      'Terjadi kesalahan:\n${controller.errorMessage.value}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                final villas = controller.villas;

                if (villas.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada data villa.\n'
                      'Tambah data dari aplikasi user/owner, lalu klik refresh.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                        color: Colors.black.withOpacity(0.04),
                      ),
                    ],
                  ),

                  // 🔥 FIX UTAMA: DOUBLE SCROLL
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columnSpacing: 28,
                        headingRowHeight: 48,
                        dataRowHeight: 56,
                        headingRowColor: MaterialStateProperty.all(
                          const Color(0xFFF4F0FF),
                        ),
                        columns: const [
                          DataColumn(label: Text('No')),
                          DataColumn(label: Text('Nama Villa')),
                          DataColumn(label: Text('Alamat')),
                          DataColumn(label: Text('Kategori')),
                          DataColumn(label: Text('Harga Weekday')),
                          DataColumn(label: Text('Pemilik')),
                          DataColumn(label: Text('Aksi')),
                        ],
                        rows: List.generate(villas.length, (index) {
                          final v = villas[index];

                          return DataRow(
                            cells: [
                              DataCell(Text('${index + 1}')),
                              DataCell(Text(v.name)),
                              DataCell(
                                SizedBox(
                                  width: 260,
                                  child: Text(
                                    v.address,
                                    maxLines: 4,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              DataCell(Text(v.category)),
                              DataCell(
                                Text(
                                  'Rp ${v.price.toStringAsFixed(0)}',
                                ),
                              ),
                              DataCell(Text(v.ownerName)),
                              DataCell(
                                Row(
                                  children: [
                                    // ========= EDIT =========
                                    TextButton(
                                      style: TextButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFFFFC83A),
                                        foregroundColor: Colors.white,
                                        padding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 6,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      onPressed: () async {
                                        final updated = await Get.to(
                                          () => const AdminEditVillaView(),
                                          binding:
                                              AdminEditVillaBinding(),
                                          arguments: v.id,
                                        );

                                        if (updated == true) {
                                          controller.loadVillas();
                                        }
                                      },
                                      child: const Text('Edit'),
                                    ),
                                    const SizedBox(width: 8),

                                    // ========= HAPUS =========
                                    TextButton(
                                      style: TextButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFFFF4D4D),
                                        foregroundColor: Colors.white,
                                        padding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 6,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      onPressed: () async {
                                        final confirm =
                                            await showDialog<bool>(
                                                  context: context,
                                                  builder: (ctx) =>
                                                      AlertDialog(
                                                    title: const Text(
                                                        'Hapus Villa'),
                                                    content: Text(
                                                      'Yakin ingin menghapus "${v.name}"?',
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                ctx,
                                                                false),
                                                        child: const Text(
                                                            'Batal'),
                                                      ),
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                ctx,
                                                                true),
                                                        child: const Text(
                                                            'Hapus'),
                                                      ),
                                                    ],
                                                  ),
                                                ) ??
                                                false;

                                        if (confirm) {
                                          await controller
                                              .deleteVilla(v.id);
                                        }
                                      },
                                      child: const Text('Hapus'),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
