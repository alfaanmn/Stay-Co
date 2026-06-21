import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../admin_booking_payment_viewmodel.dart';
import '../widgets/booking_proof_dialog.dart';
import 'admin_booking_detail_viewmodel.dart';

class AdminBookingDetailView extends GetView<AdminBookingDetailViewModel> {
  const AdminBookingDetailView({super.key});

  String _formatDate(DateTime? dt) {
    if (dt == null) return '-';
    return '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year}';
  }

  String _formatCurrency(int value) {
    final s = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final idxFromEnd = s.length - i;
      buffer.write(s[i]);
      if (idxFromEnd > 1 && idxFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp ${buffer.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    final AdminBookingItem b = controller.booking;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          'Detail Booking',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ======================
            // USER CARD
            // ======================
            _SectionCard(
              title: 'Data User',
              children: [
                _detailRow('Nama', b.customerName),
                _detailRow('Email', b.customerEmail),
                _detailRow('No Telepon', b.customerPhone),
              ],
            ),

            const SizedBox(height: 16),

            // ======================
            // VILLA CARD
            // ======================
            _SectionCard(
              title: 'Data Villa',
              children: [
                _detailRow('Nama Villa', b.villaName),
                _detailRow('Lokasi', b.villaLocation),
                _detailRow('Check-in', _formatDate(b.checkIn)),
                _detailRow('Check-out', _formatDate(b.checkOut)),
              ],
            ),

            const SizedBox(height: 16),

            // ======================
            // PAYMENT CARD
            // ======================
            _SectionCard(
              title: 'Pembayaran',
              children: [
                _detailRow('Metode', b.paymentMethod),
                _detailRow(
                    'Bank / E-Wallet', b.bank.isEmpty ? '-' : b.bank),
                _detailRow('Total', _formatCurrency(b.totalPrice)),
                _detailRow(
                    'Biaya Admin 10%', _formatCurrency(b.adminFee)),
                _detailRow(
                    'Pendapatan Owner',
                    _formatCurrency(b.ownerIncome)),
                _detailRow('Status Pembayaran', b.paymentStatus),
                _detailRow('Status Booking', b.status),
                _detailRow('Dibuat pada', _formatDate(b.createdAt)),
              ],
            ),

            const SizedBox(height: 16),

            // ======================
            // PROOF CARD
            // ======================
            _SectionCard(
              title: 'Bukti Transfer',
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.receipt_long),
                    label: const Text('Lihat Bukti Pembayaran'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4F46E5),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      BookingProofDialog.show(
                        context,
                        url: b.paymentProofUrl,
                        fileName: b.paymentProofFileName,
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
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

// ======================
// SECTION CARD WIDGET
// ======================
class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}
