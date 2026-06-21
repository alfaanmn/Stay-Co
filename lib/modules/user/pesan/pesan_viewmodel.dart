import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:utp_flutter/app_session.dart';
import 'package:utp_flutter/data/repositories/chat_repository.dart';

class PesanViewModel extends GetxController {
  final ChatRepository _repository;

  PesanViewModel(this._repository);

  final userId = RxnString();

  /// stream chat user
  Stream<QuerySnapshot<Map<String, dynamic>>>? chatsStream;

  @override
  void onInit() {
    super.onInit();

    final uid = AppSession.userDocId;
    userId.value = uid;

    if (uid != null) {
      chatsStream = _repository.getChatsForUser(uid);
    }
  }

  // ============================================================
  // 🔥 FIX UTAMA: NORMALISASI DATA OWNER
  // ============================================================
  Future<Map<String, dynamic>?> getOwnerDetail(String ownerId) async {
    if (ownerId.isEmpty) return null;

    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(ownerId)
          .get();

      if (!snap.exists) return null;

      final data = snap.data()!;

      return {
        ...data,

        // 🔥 PENTING: mapping field Firestore → View
        'profileImg': data['profile_img'] ?? '',
        'name': data['name'] ?? 'Owner',
      };
    } catch (e) {
      print('❌ getOwnerDetail error: $e');
      return null;
    }
  }

  // ============================================================
  // 🔥 SUDAH ADA (TIDAK DIUBAH)
  // ============================================================
  Future<Map<String, dynamic>?> getVillaDetail(String villaId) async {
    if (villaId.isEmpty) return null;

    final snap = await _repository.getVillaDetail(villaId);
    if (!snap.exists) return null;

    return snap.data();
  }
}
