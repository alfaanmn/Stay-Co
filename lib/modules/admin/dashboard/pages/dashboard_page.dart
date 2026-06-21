import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';

import '../admin_dashboard_viewmodel.dart';

class DashboardPage extends GetView<AdminDashboardViewModel> {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // =========================
          // LEFT CHART - BOOKING
          // =========================
          Expanded(
            child: _buildCard(
              title: 'Grafik Jumlah Pesanan per Bulan',
              child: _buildBookingChart(),
            ),
          ),
          const SizedBox(width: 24),

          // =========================
          // RIGHT CHART - REVENUE
          // =========================
          Expanded(
            child: _buildCard(
              title: 'Grafik Pendapatan per Bulan',
              child: _buildRevenueChart(),
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // CARD WRAPPER
  // =========================
  Widget _buildCard({
    required String title,
    required Widget child,
  }) {
    return Container(
      height: 340,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            offset: const Offset(0, 4),
            color: Colors.black.withOpacity(0.05),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(child: child),
        ],
      ),
    );
  }

  // =========================
  // BOOKING CHART
  // =========================
  Widget _buildBookingChart() {
    return Obx(() {
      final data = controller.bookingChartData;

      if (data.isEmpty) {
        return const Center(child: Text('Data belum tersedia'));
      }

      return BarChart(
        BarChartData(
          barGroups: data.entries.map((e) {
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: e.value.toDouble(),
                  color: Colors.blueAccent,
                  width: 12,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            );
          }).toList(),
          titlesData: _monthTitlesBooking(),
          gridData: FlGridData(show: true),
          borderData: FlBorderData(show: false),
        ),
      );
    });
  }

  // =========================
  // REVENUE CHART
  // =========================
  Widget _buildRevenueChart() {
    return Obx(() {
      final data = controller.revenueChartData;

      if (data.isEmpty) {
        return const Center(child: Text('Data belum tersedia'));
      }

      return BarChart(
        BarChartData(
          barGroups: data.entries.map((e) {
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: e.value,
                  color: Colors.green,
                  width: 12,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            );
          }).toList(),
          titlesData: _monthTitlesRevenue(),
          gridData: FlGridData(show: true),
          borderData: FlBorderData(show: false),
        ),
      );
    });
  }

  // =========================
  // TITLES - BOOKING (FIXED)
  // =========================
  FlTitlesData _monthTitlesBooking() {
    return FlTitlesData(
      bottomTitles: _bottomMonthTitles(),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 40,
          interval: _getBookingInterval(), // 🔥 FIX UTAMA
        ),
      ),
      topTitles: AxisTitles(
        sideTitles: SideTitles(showTitles: false),
      ),
      rightTitles: AxisTitles(
        sideTitles: SideTitles(showTitles: false),
      ),
    );
  }

  // =========================
  // TITLES - REVENUE
  // =========================
  FlTitlesData _monthTitlesRevenue() {
    return FlTitlesData(
      bottomTitles: _bottomMonthTitles(),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 52,
          interval: _getRevenueInterval(),
          getTitlesWidget: (value, meta) {
            if (value == 0) return const Text('0');

            final juta = value / 1000000;
            return Text(
              '${juta.toStringAsFixed(0)} jt',
              style: const TextStyle(fontSize: 10),
            );
          },
        ),
      ),
      topTitles: AxisTitles(
        sideTitles: SideTitles(showTitles: false),
      ),
      rightTitles: AxisTitles(
        sideTitles: SideTitles(showTitles: false),
      ),
    );
  }

  // =========================
  // BOTTOM MONTH LABEL
  // =========================
  AxisTitles _bottomMonthTitles() {
    return AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        getTitlesWidget: (value, meta) {
          const months = [
            '',
            'Jan',
            'Feb',
            'Mar',
            'Apr',
            'Mei',
            'Jun',
            'Jul',
            'Agu',
            'Sep',
            'Okt',
            'Nov',
            'Des',
          ];
          return Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              months[value.toInt()],
              style: const TextStyle(fontSize: 10),
            ),
          );
        },
      ),
    );
  }

  // =========================
  // BOOKING INTERVAL HELPER 🔥
  // =========================
  double _getBookingInterval() {
    final values = controller.bookingChartData.values;
    if (values.isEmpty) return 1;

    final max = values.reduce((a, b) => a > b ? a : b);
    if (max <= 10) return 1;
    if (max <= 20) return 2;
    if (max <= 50) return 5;
    return 10;
  }

  // =========================
  // REVENUE INTERVAL HELPER
  // =========================
  double _getRevenueInterval() {
    final values = controller.revenueChartData.values;
    if (values.isEmpty) return 1000000;

    final max = values.reduce((a, b) => a > b ? a : b);
    if (max <= 1000000) return 250000;
    if (max <= 5000000) return 1000000;
    if (max <= 10000000) return 2000000;
    return 5000000;
  }
}
