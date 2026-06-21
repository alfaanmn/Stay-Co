import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:utp_flutter/app_session.dart';
import 'package:utp_flutter/services/user_collections.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailViewModel extends GetxController {
  final String villaId;
  final Map<String, dynamic> villaData;

  DetailViewModel(this.villaId, this.villaData);

  // ================== SESSION ==================

  String get uid {
    final id = AppSession.userDocId;
    if (id == null) throw 'User belum login';
    return id;
  }

  String? get firstImageUrl {
    final dynamic rawImages = villaData['images'];
    if (rawImages is List &&
        rawImages.isNotEmpty &&
        rawImages.first is String) {
      return rawImages.first as String;
    } else if (rawImages is String) {
      return rawImages;
    }
    return null;
  }

  // ================== SLIDER FOTO ==================

  final currentImageIndex = 0.obs;
  late final PageController imagePageController;

  List<String> get images {
    final raw = villaData['images'];
    if (raw is List) {
      return raw.map((e) => e.toString()).toList();
    }
    return const [];
  }

  void onImagePageChanged(int index) {
    currentImageIndex.value = index;
  }

  // ================== TANGGAL ==================

  final checkIn = Rxn<DateTime>();
  final checkOut = Rxn<DateTime>();

  final focusedDay = DateTime.now().obs;
  late DateTime firstDay;
  late DateTime lastDay;
  late DateTime todayNorm;

  final bookedDates = <DateTime>[].obs;

  final loadingCalendar = true.obs;
  final loadingBooking = false.obs;

  // ================== RATING (ADA + DI-UPGRADE) ==================
  final ratingAvg = 0.0.obs;
  final ratingCount = 0.obs;

  final selectedRating = 0.obs;
  final ratingComment = TextEditingController();
  final submittingRating = false.obs;

  // 🔥 BARU: validasi hanya user yang pernah booking bisa rating
  final canRate = false.obs;
  final checkingCanRate = true.obs;

  @override
  void onInit() {
    super.onInit();
    imagePageController = PageController();

    final now = DateTime.now();
    focusedDay.value = DateTime(now.year, now.month, now.day);
    firstDay = focusedDay.value;
    lastDay = DateTime(now.year + 2, 12, 31);
    todayNorm = _normalize(now);

    _loadRating(); // ✅ tetap
    _loadBookedDates(); // ✅ tetap

    // ✅ BARU: cek apakah user boleh rating
    _checkCanRate();
  }

  @override
  void onClose() {
    imagePageController.dispose();
    ratingComment.dispose();
    super.onClose();
  }

  // ================== UTIL ==================

  DateTime _normalize(DateTime d) => DateTime(d.year, d.month, d.day);

  int parsePrice(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  int calculateTotalPrice() {
    if (checkIn.value == null || checkOut.value == null) return 0;

    final int weekdayPrice = parsePrice(villaData['weekday_price']);
    final int weekendPrice = parsePrice(villaData['weekend_price']);

    DateTime day = _normalize(checkIn.value!);
    DateTime last = _normalize(checkOut.value!);

    int total = 0;
    while (!day.isAfter(last.subtract(const Duration(days: 1)))) {
      final isWeekend =
          day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;
      total += isWeekend ? weekendPrice : weekdayPrice;
      day = day.add(const Duration(days: 1));
    }
    return total;
  }

  void _loadRating() {
    ratingAvg.value = (villaData['rating_avg'] as num?)?.toDouble() ?? 0.0;
    ratingCount.value = (villaData['rating_count'] as int?) ?? 0;
  }

  // ================== PAYMENT STATUS HELPER (BARU) ==================

  bool _isPaymentSuccess(Map<String, dynamic> data) {
    final status = (data['status'] ?? '').toString().toLowerCase();
    final payment = (data['payment_status'] ?? '').toString().toLowerCase();

    const validStatus = {'paid', 'confirmed', 'success', 'completed'};

    const validPayment = {
      'paid',
      'success',
      'succeeded',
      'settlement',
      'completed',
    };

    return validStatus.contains(status) || validPayment.contains(payment);
  }

  // ================== BOOKED CHECK ==================

  bool isBooked(DateTime day) {
    final d = _normalize(day);
    return bookedDates.any((e) {
      final ne = _normalize(e);
      return ne.year == d.year && ne.month == d.month && ne.day == d.day;
    });
  }

  bool isSelected(DateTime day) {
    final d = _normalize(day);
    return (checkIn.value != null && _normalize(checkIn.value!) == d) ||
        (checkOut.value != null && _normalize(checkOut.value!) == d);
  }

  bool isInSelectedRange(DateTime day) {
    if (checkIn.value == null || checkOut.value == null) return false;
    final d = _normalize(day);
    return d.isAfter(_normalize(checkIn.value!)) &&
        d.isBefore(_normalize(checkOut.value!));
  }

  // ================== LOAD BOOKED DATES (FIX UTAMA) ==================

  Future<void> _loadBookedDates() async {
    try {
      loadingCalendar.value = true;

      final snap = await FirebaseFirestore.instance
          .collection('bookings')
          .where('villa_id', isEqualTo: villaId)
          .get();

      final List<DateTime> booked = [];

      for (final doc in snap.docs) {
        final data = doc.data();

        // 🔥 HANYA LOCK JIKA PAYMENT BERHASIL
        if (!_isPaymentSuccess(data)) continue;

        final inRaw = data['check_in'];
        final outRaw = data['check_out'];
        if (inRaw is! Timestamp || outRaw is! Timestamp) continue;

        DateTime day = _normalize(inRaw.toDate());
        final last = _normalize(outRaw.toDate());

        while (day.isBefore(last)) {
          booked.add(day);
          day = day.add(const Duration(days: 1));
        }
      }

      bookedDates.assignAll(booked);
    } finally {
      loadingCalendar.value = false;
    }
  }

  // ================== SELECT DAY ==================

  void onSelectDay(DateTime day, BuildContext context) {
    final d = _normalize(day);

    if (d.isBefore(todayNorm)) return;

    if (isBooked(d)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal ini sudah dibooking.')),
      );
      return;
    }

    if (checkIn.value == null || checkOut.value != null) {
      checkIn.value = d;
      checkOut.value = null;
      return;
    }

    if (d.isBefore(checkIn.value!)) {
      checkIn.value = d;
      checkOut.value = null;
      return;
    }

    DateTime cursor = _normalize(checkIn.value!);
    while (cursor.isBefore(d)) {
      if (isBooked(cursor)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Range tanggal melewati tanggal yang sudah dibooking.',
            ),
          ),
        );
        return;
      }
      cursor = cursor.add(const Duration(days: 1));
    }

    checkOut.value = d;
  }

  void onPageChanged(DateTime newFocused) {
    focusedDay.value = newFocused;
  }

  // ================== CEK RANGE (FIX) ==================

  Future<bool> isDateRangeAvailable() async {
    if (checkIn.value == null || checkOut.value == null) return false;

    final start = _normalize(checkIn.value!);
    final end = _normalize(checkOut.value!);

    final snap = await FirebaseFirestore.instance
        .collection('bookings')
        .where('villa_id', isEqualTo: villaId)
        .get();

    for (final doc in snap.docs) {
      final data = doc.data();

      if (!_isPaymentSuccess(data)) continue;

      final inRaw = data['check_in'];
      final outRaw = data['check_out'];
      if (inRaw is! Timestamp || outRaw is! Timestamp) continue;

      final existingIn = _normalize(inRaw.toDate());
      final existingOut = _normalize(outRaw.toDate());

      if (existingIn.isBefore(end) && existingOut.isAfter(start)) {
        return false;
      }
    }
    return true;
  }

  // ================== BOOKING ==================

  Future<void> createBooking(BuildContext context) async {
    if (checkIn.value == null || checkOut.value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi tanggal booking')),
      );
      return;
    }

    final userId = AppSession.userDocId;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan login terlebih dahulu')),
      );
      return;
    }

    final ownerId = villaData['owner_id']?.toString();
    if (ownerId == null || ownerId.isEmpty) return;

    final totalPrice = calculateTotalPrice();
    if (totalPrice <= 0) return;

    loadingBooking.value = true;

    final available = await isDateRangeAvailable();
    if (!available) {
      loadingBooking.value = false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal sudah dibooking.')),
      );
      _loadBookedDates();
      return;
    }

    final bookingRef = await FirebaseFirestore.instance.collection('bookings').add({
      'user_id': userId,
      'user_name': AppSession.name,
      'villa_id': villaId,
      'owner_id': ownerId,
      'villa_name': villaData['name'],
      'villa_location': villaData['location'],
      'status': 'pending',
      'payment_status': 'waiting_payment',
      'check_in': Timestamp.fromDate(checkIn.value!),
      'check_out': Timestamp.fromDate(checkOut.value!),
      'total_price': totalPrice,
      'created_at': Timestamp.now(),
    });

    loadingBooking.value = false;

    Get.toNamed(
      '/payment',
      arguments: {
        'bookingId': bookingRef.id,
        'villaName': villaData['name'],
        'totalPrice': totalPrice,
        'checkIn': checkIn.value!,
        'checkOut': checkOut.value!,
        'imageUrl': firstImageUrl,
      },
    );
  }

  // ================== RATING LOGIC (DIMODIFIKASI SAJA) ==================

  Future<void> _checkCanRate() async {
    final userId = AppSession.userDocId;
    if (userId == null) {
      canRate.value = false;
      checkingCanRate.value = false;
      return;
    }

    final snap = await FirebaseFirestore.instance
        .collection('bookings')
        .where('villa_id', isEqualTo: villaId)
        .where('user_id', isEqualTo: userId)
        .get();

    bool allowed = false;
    for (final doc in snap.docs) {
      final data = doc.data();
      if (_isPaymentSuccess(data)) {
        allowed = true;
        break;
      }
    }

    canRate.value = allowed;
    checkingCanRate.value = false;
  }

  Future<void> submitRating(BuildContext context) async {
    // ✅ validasi hanya user yang pernah menginap / payment sukses
    if (!canRate.value) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hanya user yang pernah menginap dapat memberi rating'),
        ),
      );
      return;
    }

    if (selectedRating.value < 1 || selectedRating.value > 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rating harus 1–5 bintang')),
      );
      return;
    }

    final userId = AppSession.userDocId;
    if (userId == null) return;

    submittingRating.value = true;

    final villaRef =
        FirebaseFirestore.instance.collection('villas').doc(villaId);

    try {
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final villaSnap = await tx.get(villaRef);

        final currentAvg =
            (villaSnap.data()?['rating_avg'] as num?)?.toDouble() ?? 0.0;
        final currentCount =
            (villaSnap.data()?['rating_count'] as int?) ?? 0;

        // ✅ cek review existing (1 user = 1 review)
        final existingReviewQuery = await FirebaseFirestore.instance
            .collection('villa_reviews')
            .where('villa_id', isEqualTo: villaId)
            .where('user_id', isEqualTo: userId)
            .limit(1)
            .get();

        if (existingReviewQuery.docs.isEmpty) {
          // ===== REVIEW BARU =====
          final newCount = currentCount + 1;
          final newAvg =
              ((currentAvg * currentCount) + selectedRating.value) / newCount;

          tx.set(
            FirebaseFirestore.instance.collection('villa_reviews').doc(),
            {
              'villa_id': villaId,
              'user_id': userId,
              'rating': selectedRating.value,
              'comment': ratingComment.text,
              'created_at': FieldValue.serverTimestamp(),
            },
          );

          tx.update(villaRef, {
            'rating_avg': newAvg,
            'rating_count': newCount,
          });

          ratingAvg.value = newAvg;
          ratingCount.value = newCount;
        } else {
          // ===== UPDATE REVIEW =====
          final reviewDoc = existingReviewQuery.docs.first;
          final oldRating = (reviewDoc.data()['rating'] as num?)?.toInt() ?? 0;

          // jika currentCount == 0 (harusnya tidak terjadi), fallback aman
          final safeCount = currentCount <= 0 ? 1 : currentCount;

          final newAvg =
              ((currentAvg * safeCount) - oldRating + selectedRating.value) /
                  safeCount;

          tx.update(reviewDoc.reference, {
            'rating': selectedRating.value,
            'comment': ratingComment.text,
            'updated_at': FieldValue.serverTimestamp(),
          });

          tx.update(villaRef, {'rating_avg': newAvg});

          ratingAvg.value = newAvg;
          // ratingCount tidak berubah
        }
      });

      ratingComment.clear();
      selectedRating.value = 0;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ulasan berhasil disimpan')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan ulasan: $e')),
      );
    } finally {
      submittingRating.value = false;
    }
  }

  // ================== CHAT & MAPS ==================

  void openChatRoom(BuildContext context) {
    final ownerId = villaData['owner_id']?.toString();
    final userId = AppSession.userDocId;
    if (ownerId == null || userId == null) return;

    Get.toNamed(
      '/chat-room',
      arguments: {'villaId': villaId, 'ownerId': ownerId, 'userId': userId},
    );
  }

  Future<void> openMaps(BuildContext context, String url) async {
    if (url.isEmpty) return;
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.platformDefault);
  }

  // ================== FAVORIT ==================

  Stream<bool> favoriteStream() {
    return UserCollections.isFavoriteStream(villaId);
  }

  Future<void> toggleFavorite(BuildContext context) async {
    await UserCollections.toggleFavorite(villaId);
  }
}
