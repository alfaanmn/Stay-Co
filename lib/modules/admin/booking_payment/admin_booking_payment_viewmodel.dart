import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class AdminBookingItem {
  final String id;
  final String userId;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String villaId;
  final String villaName;
  final String villaLocation;
  final String ownerId;
  final String ownerName;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final String paymentMethod; // "transfer" / "qris"
  final String bank; // "BRI" / "BCA" / "OVO" / dll
  final int totalPrice;
  final int adminFee;
  final int ownerIncome;
  final String paymentStatus; // "waiting_verification" / ...
  final String status; // "pending" / "confirmed"
  final DateTime? createdAt;
  final bool hasPaymentProof;
  final String? paymentProofUrl;
  final String? paymentProofFileName;

  AdminBookingItem({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.villaId,
    required this.villaName,
    required this.villaLocation,
    required this.ownerId,
    required this.ownerName,
    required this.checkIn,
    required this.checkOut,
    required this.paymentMethod,
    required this.bank,
    required this.totalPrice,
    required this.adminFee,
    required this.ownerIncome,
    required this.paymentStatus,
    required this.status,
    required this.createdAt,
    required this.hasPaymentProof,
    required this.paymentProofUrl,
    required this.paymentProofFileName,
  });

  String get bankOrWallet => bank;

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get canConfirm => isPending && hasPaymentProof;
}

class AdminBookingPaymentViewModel extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final isLoading = false.obs;
  final bookings = <AdminBookingItem>[].obs;
  final errorMessage = ''.obs;

  final totalAdminIncome = 0.obs;
  final totalOwnerIncome = 0.obs;
  final totalRevenue = 0.obs;

  final selectedMonth = DateTime.now().month.obs;
  final selectedYear = DateTime.now().year.obs;

  @override
  void onInit() {
    super.onInit();
    loadBookings();
  }

  void setMonthYear({required int month, required int year}) {
    selectedMonth.value = month;
    selectedYear.value = year;
    loadBookings();
  }

  int _numToInt(dynamic v) {
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  DateTime? _tsToDate(dynamic v) {
    if (v is Timestamp) return v.toDate();
    return null;
  }

  DateTime _startOfMonth(int year, int month) => DateTime(year, month, 1);
  DateTime _startOfNextMonth(int year, int month) =>
      DateTime(year, month + 1, 1);

  Future<void> loadBookings() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final m = selectedMonth.value;
      final y = selectedYear.value;

      final fromTs =
          Timestamp.fromDate(_startOfMonth(y, m));
      final toTs =
          Timestamp.fromDate(_startOfNextMonth(y, m));

      final snap = await _db
          .collection('bookings')
          .where('created_at', isGreaterThanOrEqualTo: fromTs)
          .where('created_at', isLessThan: toTs)
          .get();

      final Map<String, String> userNameCache = {};
      final List<AdminBookingItem> items = [];

      for (final doc in snap.docs) {
        items.add(await _mapBookingDoc(doc, userNameCache));
      }

      // =====================================================
      // 🔥 FIX UTAMA: BUANG BOOKING GAGAL
      // booking gagal = payment_method '-' DAN bank '-'
      // =====================================================
      items.removeWhere((b) {
        return b.paymentMethod.trim() == '-' &&
            b.bank.trim() == '-';
      });

      // sort by createdAt desc
      items.sort((a, b) {
        final da =
            a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final db =
            b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return db.compareTo(da);
      });

      bookings.assignAll(items);
      calculateIncomeFromLoadedList();
    } catch (e, st) {
      print('ERROR loadBookings: $e\n$st');
      errorMessage.value = e.toString();
      bookings.clear();
      totalAdminIncome.value = 0;
      totalOwnerIncome.value = 0;
      totalRevenue.value = 0;
    } finally {
      isLoading.value = false;
    }
  }

  Future<AdminBookingItem> _mapBookingDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
    Map<String, String> userNameCache,
  ) async {
    final data = doc.data();

    final userId = (data['user_id'] ?? '').toString();
    String customerName = (data['customer_name'] ?? '').toString();

    if (customerName.trim().isEmpty && userId.isNotEmpty) {
      if (userNameCache.containsKey(userId)) {
        customerName = userNameCache[userId]!;
      } else {
        final userDoc =
            await _db.collection('users').doc(userId).get();
        customerName =
            (userDoc.data()?['name'] ?? '-').toString();
        userNameCache[userId] = customerName;
      }
    }

    final ownerId = (data['owner_id'] ?? '').toString();
    String ownerName = '-';
    if (ownerId.isNotEmpty) {
      if (userNameCache.containsKey(ownerId)) {
        ownerName = userNameCache[ownerId]!;
      } else {
        final ownerDoc =
            await _db.collection('users').doc(ownerId).get();
        ownerName =
            (ownerDoc.data()?['name'] ?? '-').toString();
        userNameCache[ownerId] = ownerName;
      }
    }

    return AdminBookingItem(
      id: doc.id,
      userId: userId,
      customerName: customerName,
      customerEmail: (data['customer_email'] ?? '-').toString(),
      customerPhone: (data['customer_phone'] ?? '-').toString(),
      villaId: (data['villa_id'] ?? '').toString(),
      villaName: (data['villa_name'] ?? '-').toString(),
      villaLocation:
          (data['villa_location'] ?? '-').toString(),
      ownerId: ownerId,
      ownerName: ownerName,
      checkIn: _tsToDate(data['check_in']),
      checkOut: _tsToDate(data['check_out']),
      createdAt: _tsToDate(data['created_at']),
      paymentMethod:
          (data['payment_method'] ?? '-').toString(),
      bank: (data['bank'] ?? '-').toString(),
      totalPrice: _numToInt(data['total_price']),
      adminFee: _numToInt(data['admin_fee']),
      ownerIncome: _numToInt(data['owner_income']),
      paymentStatus:
          (data['payment_status'] ?? 'waiting_verification')
              .toString(),
      status: (data['status'] ?? 'pending').toString(),
      hasPaymentProof:
          (data['has_payment_proof'] ?? false) == true,
      paymentProofUrl:
          data['payment_proof_url']?.toString(),
      paymentProofFileName:
          data['payment_proof_file_name']?.toString(),
    );
  }

  void calculateIncomeFromLoadedList() {
    int adminIncome = 0;
    int ownerIncome = 0;
    int revenue = 0;

    for (final b in bookings) {
      if (b.status != 'confirmed') continue;
      adminIncome += b.adminFee;
      ownerIncome += b.ownerIncome;
      revenue += b.totalPrice;
    }

    totalAdminIncome.value = adminIncome;
    totalOwnerIncome.value = ownerIncome;
    totalRevenue.value = revenue;
  }

  Future<void> refresh() async => loadBookings();

  Future<void> confirmBooking(AdminBookingItem booking) async {
    try {
      isLoading.value = true;

      final adminFee = (booking.totalPrice * 0.10).round();
      final ownerIncome = booking.totalPrice - adminFee;

      await _db.collection('bookings').doc(booking.id).update({
        'status': 'confirmed',
        'payment_status': 'paid',
        'admin_fee': adminFee,
        'owner_income': ownerIncome,
        'updated_at': FieldValue.serverTimestamp(),
      });

      await loadBookings();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> setPending(AdminBookingItem booking) async {
    try {
      isLoading.value = true;

      await _db.collection('bookings').doc(booking.id).update({
        'status': 'pending',
        'payment_status': 'waiting_verification',
        'admin_fee': 0,
        'owner_income': 0,
        'updated_at': FieldValue.serverTimestamp(),
      });

      await loadBookings();
    } finally {
      isLoading.value = false;
    }
  }
}
