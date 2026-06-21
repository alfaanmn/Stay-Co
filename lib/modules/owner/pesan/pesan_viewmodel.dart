import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:utp_flutter/app_session.dart';

/// =======================================================
/// RINGKASAN SATU CHAT (UNTUK LIST PESAN OWNER)
/// =======================================================
class OwnerChatSummary {
  final String chatId;
  final String userId;
  final String ownerId;
  final String villaId;

  final String userName;     // ✅ dari users.name
  final String userAvatar;   // ✅ dari users.profile_img

  final String villaName;
  final String lastMessage;
  final DateTime? lastTimestamp;
  final int unreadCount;

  OwnerChatSummary({
    required this.chatId,
    required this.userId,
    required this.ownerId,
    required this.villaId,
    required this.userName,
    required this.userAvatar,
    required this.villaName,
    required this.lastMessage,
    required this.lastTimestamp,
    required this.unreadCount,
  });

  /// ===========================================
  /// FORMAT WAKTU RINGKAS UNTUK UI
  /// ===========================================
  String get timeText {
    if (lastTimestamp == null) return '';
    final now = DateTime.now();
    final diff = now.difference(lastTimestamp!);

    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mnt';
    if (diff.inHours < 24) return '${diff.inHours} jam';

    return '${lastTimestamp!.day}/${lastTimestamp!.month}';
  }
}

/// =======================================================
/// VIEW MODEL PESAN OWNER
/// =======================================================
class OwnerPesanViewModel extends GetxController {
  final chats = <OwnerChatSummary>[].obs;
  final isLoading = false.obs;

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get ownerId => AppSession.userDocId ?? '';

  @override
  void onInit() {
    super.onInit();
    if (ownerId.isNotEmpty) {
      _listenOwnerChats();
    }
  }

  /// =======================================================
  /// AMBIL PROFIL USER (NAME + PROFILE IMAGE)
  /// =======================================================
  Future<Map<String, String>> _getUserProfile(String userId) async {
    try {
      final doc = await _db.collection('users').doc(userId).get();
      if (doc.exists) {
        final data = doc.data()!;
        return {
          'name': data['name']?.toString() ?? 'User',
          'avatar': data['profile_img']?.toString() ?? '',
        };
      }
    } catch (_) {}
    return {
      'name': 'User',
      'avatar': '',
    };
  }

  /// =======================================================
  /// LISTEN CHAT MILIK OWNER
  /// =======================================================
  void _listenOwnerChats() {
    isLoading.value = true;

    _db
        .collection('chats') // pastikan sesuai Firestore kamu
        .where('owner_id', isEqualTo: ownerId)
        .snapshots()
        .listen(
      (snapshot) async {
        final List<OwnerChatSummary> temp = [];

        for (final doc in snapshot.docs) {
          final data = doc.data();
          final userId = data['user_id']?.toString() ?? '';

          final userProfile = await _getUserProfile(userId);

          temp.add(
            OwnerChatSummary(
              chatId: doc.id,
              userId: userId,
              ownerId: data['owner_id']?.toString() ?? '',
              villaId: data['villa_id']?.toString() ?? '',
              userName: userProfile['name']!,          // ✅ REAL NAME
              userAvatar: userProfile['avatar']!,      // ✅ REAL AVATAR
              villaName: data['villa_name']?.toString() ?? '',
              lastMessage: data['last_message']?.toString() ?? '',
              lastTimestamp: (data['last_timestamp'] is Timestamp)
                  ? (data['last_timestamp'] as Timestamp).toDate()
                  : null,
              unreadCount: 0, // bisa dikembangkan nanti
            ),
          );
        }

        chats.assignAll(temp);
        isLoading.value = false;

        // debug log
        // ignore: avoid_print
        print(
          'OwnerPesanViewModel: loaded ${temp.length} chat(s) with user profile',
        );
      },
      onError: (e) {
        // ignore: avoid_print
        print('OwnerPesanViewModel error: $e');
        isLoading.value = false;
      },
    );
  }
}
