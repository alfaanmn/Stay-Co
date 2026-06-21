import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:utp_flutter/app_session.dart';
import 'package:utp_flutter/app/routes/app_routes.dart';

// ✅ Booking & Payment VM
import '../booking_payment/admin_booking_payment_viewmodel.dart';

class AdminDashboardViewModel extends GetxController {
  void syncMenuWithRoute() {
    final route = Get.currentRoute;

    if (route.contains('admin-dashboard')) {
      selectedMenuIndex.value = 0;
    } else if (route.contains('admin-data-villa')) {
      selectedMenuIndex.value = 1;
    } else if (route.contains('admin-data-user')) {
      selectedMenuIndex.value = 2;
    } else if (route.contains('booking')) {
      selectedMenuIndex.value = 3;
    } else if (route.contains('admin-messages')) {
      selectedMenuIndex.value = 4;
    } else if (route.contains('admin-data-owner')) {
      selectedMenuIndex.value = 5;
    }
  }

  @override
  void onReady() {
    super.onReady();
    syncMenuWithRoute();
  }

  // =========================
  // PROFIL ADMIN
  // =========================
  final name = ''.obs;
  final email = ''.obs;

  // =========================
  // SEARCH
  // =========================
  final searchController = TextEditingController();
  final searchText = ''.obs;

  // =========================
  // SIDEBAR MENU
  // =========================
  final menuItems = <String>[
    'Dashboard',
    'Data Villa',
    'Data User',
    'Booking & Pembayaran',
    'Pesan',
    'Bikin Akun Owner',
  ].obs;

  final selectedMenuIndex = 0.obs;

  // =========================
  // STATISTIK
  // =========================
  final totalVilla = 0.obs;
  final totalPesanan = 0.obs;

  // =========================
  // DATA VILLA
  // =========================
  final villas = <Map<String, dynamic>>[].obs;

  // =========================
  // PENDAPATAN (CONFIRMED ONLY)
  // =========================
  final totalPendapatan = 0.0.obs;
  final pendapatanAdmin = 0.0.obs;
  final pendapatanOwner = 0.0.obs;
  final ownerPendapatanMap = <String, double>{}.obs;

  // =========================
  // FILTER BULAN & TAHUN
  // =========================
  final selectedMonth = DateTime.now().month.obs;
  final selectedYear = DateTime.now().year.obs;

  // =========================
  // CHART DATA (PER BULAN - 1 TAHUN)
  // =========================
  /// bulan (1..12) -> jumlah pesanan
  final bookingChartData = <int, int>{}.obs;

  /// bulan (1..12) -> total pendapatan (confirmed)
  final revenueChartData = <int, double>{}.obs;

  // =========================
  // LIFECYCLE
  // =========================
  @override
  void onInit() {
    super.onInit();
    _loadProfile();
    loadDashboardStats();
    loadMonthlyChartData(); // ✅ TAMBAHAN (UNTUK GRAFIK)
    _syncPeriodToBookingVM();
  }

  // =========================
  // PROFILE
  // =========================
  void _loadProfile() {
    name.value = AppSession.name ?? 'Admin Stay&Co';
    email.value = AppSession.email ?? '-';
  }

  // =========================
  // SIDEBAR CONTROL
  // =========================

  /// Dipakai saat klik sidebar
  void selectMenu(int index) {
    selectedMenuIndex.value = index;
  }

  /// 🔥 Dipakai saat halaman dibuka dari route / tombol / card
  /// 👉 AUTO SYNC SIDEBAR
  void setActiveMenu(int index) {
    if (selectedMenuIndex.value != index) {
      selectedMenuIndex.value = index;
    }
  }

  /// Aman dari index error
  String get currentMenuTitle {
    final i = selectedMenuIndex.value;
    if (i < 0 || i >= menuItems.length) return 'Dashboard';
    return menuItems[i];
  }

  // =========================
  // SEARCH
  // =========================
  void onSearchSubmitted(String value) {
    searchText.value = value.trim();
    if (searchText.value.isNotEmpty) {
      Get.snackbar(
        'Search',
        'Kamu mencari: "${searchText.value}"',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // =========================
  // SYNC PERIOD KE BOOKING VM
  // =========================
  void _syncPeriodToBookingVM() {
    try {
      if (Get.isRegistered<AdminBookingPaymentViewModel>()) {
        final bookingVM = Get.find<AdminBookingPaymentViewModel>();
        bookingVM.setMonthYear(
          month: selectedMonth.value,
          year: selectedYear.value,
        );
      }
    } catch (_) {}
  }

  void setMonthYear({required int month, required int year}) {
    selectedMonth.value = month;
    selectedYear.value = year;
    loadDashboardStats();
    loadMonthlyChartData(); // ✅ TAMBAHAN (BIAR GRAFIK UPDATE JUGA)
    _syncPeriodToBookingVM();
  }

  // =========================
  // UTIL DATE & PARSE
  // =========================
  DateTime _startOfMonth(int year, int month) => DateTime(year, month, 1);
  DateTime _startOfNextMonth(int year, int month) =>
      DateTime(year, month + 1, 1);

  int _numToInt(dynamic v) {
    if (v is int) return v;
    if (v is double) return v.round();
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  // =========================
  // LOAD DASHBOARD STATS
  // =========================
  Future<void> loadDashboardStats() async {
    try {
      // ----- VILLA -----
      final villasSnap =
          await FirebaseFirestore.instance.collection('villas').get();
      totalVilla.value = villasSnap.size;

      final List<Map<String, dynamic>> villaList = [];
      for (final doc in villasSnap.docs) {
        final data = doc.data();
        villaList.add({
          'id': doc.id,
          'name': data['name'] ?? '',
          'location': data['location'] ?? '',
          'weekdayPrice': (data['weekday_price'] ?? 0).toDouble(),
          'weekendPrice': (data['weekend_price'] ?? 0).toDouble(),
          'capacity': data['capacity'] ?? 0,
        });
      }
      villas.assignAll(villaList);

      // ----- BOOKING (PERIODE) -----
      final from = _startOfMonth(selectedYear.value, selectedMonth.value);
      final to = _startOfNextMonth(selectedYear.value, selectedMonth.value);

      final bookingsSnap = await FirebaseFirestore.instance
          .collection('bookings')
          .where('created_at', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
          .where('created_at', isLessThan: Timestamp.fromDate(to))
          .get();

      totalPesanan.value = bookingsSnap.size;

      int rescheduleCount = 0;
      double confirmedRevenue = 0;
      double adminFeeTotal = 0;
      double ownerIncomeTotal = 0;
      final Map<String, double> tempOwnerMap = {};

      for (final doc in bookingsSnap.docs) {
        final data = doc.data();
        final status = (data['status'] ?? '').toString().toLowerCase();

        if (status == 'reschedule') rescheduleCount++;

        if (status != 'confirmed') continue;

        final int totalPrice = _numToInt(data['total_price']);
        final int adminFee = _numToInt(data['admin_fee']);
        int ownerIncome = _numToInt(data['owner_income']);

        if (ownerIncome <= 0) {
          ownerIncome = (totalPrice * 0.90).round();
        }

        confirmedRevenue += totalPrice.toDouble();
        adminFeeTotal += adminFee.toDouble();
        ownerIncomeTotal += ownerIncome.toDouble();

        final ownerId = (data['owner_id'] ?? '').toString();
        if (ownerId.isNotEmpty) {
          tempOwnerMap[ownerId] =
              (tempOwnerMap[ownerId] ?? 0) + ownerIncome.toDouble();
        }
      }

      totalPendapatan.value = confirmedRevenue;
      pendapatanAdmin.value = adminFeeTotal;
      pendapatanOwner.value = ownerIncomeTotal;
      ownerPendapatanMap.assignAll(tempOwnerMap);
    } catch (e) {
      debugPrint('Error loadDashboardStats: $e');
    }
  }

  // =========================
  // LOAD CHART DATA (PER BULAN, 1 TAHUN)
  // =========================
  /// Mengambil data bookings dalam 1 tahun (selectedYear),
  /// lalu dibuat agregasi:
  /// - bookingChartData: jumlah booking per bulan (SEMUA status)
  /// - revenueChartData: pendapatan per bulan (HANYA confirmed)
  Future<void> loadMonthlyChartData() async {
    try {
      final Map<int, int> bookingMap = {};
      final Map<int, double> revenueMap = {};

      // default 1..12 biar chart rapi walau data kosong
      for (int month = 1; month <= 12; month++) {
        bookingMap[month] = 0;
        revenueMap[month] = 0.0;
      }

      final from = DateTime(selectedYear.value, 1, 1);
      final to = DateTime(selectedYear.value + 1, 1, 1);

      final snap = await FirebaseFirestore.instance
          .collection('bookings')
          .where('created_at', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
          .where('created_at', isLessThan: Timestamp.fromDate(to))
          .get();

      for (final doc in snap.docs) {
        final data = doc.data();
        final status = (data['status'] ?? '').toString().toLowerCase();

        final createdAt = data['created_at'];
        if (createdAt is! Timestamp) continue;

        final month = createdAt.toDate().month;

        // jumlah pesanan per bulan (semua status)
        bookingMap[month] = (bookingMap[month] ?? 0) + 1;

        // pendapatan per bulan (confirmed saja)
        if (status == 'confirmed') {
          final totalPrice = _numToInt(data['total_price']).toDouble();
          revenueMap[month] = (revenueMap[month] ?? 0) + totalPrice;
        }
      }

      bookingChartData.assignAll(bookingMap);
      revenueChartData.assignAll(revenueMap);
    } catch (e) {
      debugPrint('Error loadMonthlyChartData: $e');
      // fallback biar UI tetap aman
      if (bookingChartData.isEmpty) {
        bookingChartData.assignAll({for (var i = 1; i <= 12; i++) i: 0});
      }
      if (revenueChartData.isEmpty) {
        revenueChartData.assignAll({for (var i = 1; i <= 12; i++) i: 0.0});
      }
    }
  }

  // =========================
  // DETAIL VILLA
  // =========================
  Future<Map<String, String>> getVillaDetails(String villaId) async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('villas')
          .doc(villaId)
          .get();

      if (!snap.exists) {
        return {'villaName': 'N/A', 'ownerName': 'N/A'};
      }

      final data = snap.data()!;
      return {
        'villaName': (data['name'] ?? 'Unknown').toString(),
        'ownerName': (data['owner_name'] ?? 'Unknown').toString(),
      };
    } catch (_) {
      return {'villaName': 'Error', 'ownerName': 'Error'};
    }
  }

  // =========================
  // LOGOUT
  // =========================
  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      await AppSession.clear();
      Get.offAllNamed(Routes.login);
    } catch (e) {
      debugPrint('Logout error: $e');
    }
  }

  void syncSidebar(int index) {
    selectedMenuIndex.value = index;
  }
}
