import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import 'package:utp_flutter/app_session.dart';

class OwnerProfileViewModel extends GetxController {
  // =====================
  // STATE ASLI (PROFILE)
  // =====================
  final name = ''.obs;
  final email = ''.obs;
  final phone = ''.obs;
  final profileImg = ''.obs;
  final isLoading = false.obs;

  // =====================
  // STATE EDIT (SEMENTARA)
  // =====================
  late TextEditingController editNameC;
  late TextEditingController editPhoneC;

  final editNewPasswordC = TextEditingController();
  final editConfirmPasswordC = TextEditingController();

  PlatformFile? selectedProfileImage; // PREVIEW ONLY

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  static const String _baseUrl = 'http://localhost:3000';

  String? get uid => _auth.currentUser?.uid;
  String? get userDocId => AppSession.userDocId;

  // =====================
  // INIT
  // =====================
  @override
  void onInit() {
    super.onInit();
    _loadFromSession();
    loadFromFirestore();

    // 🔥 INIT EDIT CONTROLLER (SEMENTARA)
    editNameC = TextEditingController(text: name.value);
    editPhoneC = TextEditingController(text: phone.value);
  }

  // =====================
  // LOAD SESSION
  // =====================
  void _loadFromSession() {
    name.value = AppSession.name ?? '';
    email.value = AppSession.email ?? '';
    phone.value = AppSession.phone ?? '';
    profileImg.value = AppSession.profileImg ?? '';
  }

  // =====================
  // LOAD FIRESTORE (PROFILE ASLI)
  // =====================
  Future<void> loadFromFirestore() async {
    final id = userDocId;
    if (id == null) return;

    isLoading.value = true;
    try {
      final doc = await _db.collection('users').doc(id).get();
      if (!doc.exists) return;

      final data = doc.data() ?? {};
      name.value = data['name'] ?? '';
      email.value = data['email'] ?? '';
      phone.value = data['phone'] ?? '';
      profileImg.value = data['profile_img'] ?? '';

      AppSession.name = name.value;
      AppSession.email = email.value;
      AppSession.phone = phone.value;
      AppSession.profileImg = profileImg.value;

      // 🔥 SYNC KE FORM EDIT (TAPI TIDAK AUTO UPDATE)
      editNameC.text = name.value;
      editPhoneC.text = phone.value;
    } finally {
      isLoading.value = false;
    }
  }

  // ============================================================
  // 🔥 PILIH FOTO → PREVIEW SAJA (BELUM UPLOAD)
  // ============================================================
  Future<void> pickProfileImagePreview() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    selectedProfileImage = result.files.first;
    update(); // refresh UI preview
  }

  // ============================================================
  // 🔥 SIMPAN SEMUA PERUBAHAN + KEMBALI KE PROFILE
  // ============================================================
  Future<void> saveChangesAndBack() async {
    final id = userDocId;
    if (id == null) return;

    // =====================
    // VALIDASI PASSWORD
    // =====================
    if (editNewPasswordC.text.isNotEmpty &&
        editNewPasswordC.text != editConfirmPasswordC.text) {
      Get.snackbar('Error', 'Konfirmasi password tidak cocok');
      return;
    }

    isLoading.value = true;

    try {
      // =====================
      // UPLOAD FOTO JIKA ADA
      // =====================
      String? uploadedImageUrl;
      if (selectedProfileImage != null) {
        uploadedImageUrl =
            await _uploadProfileImage(selectedProfileImage!);
      }

      // =====================
      // UPDATE FIRESTORE
      // =====================
      await _db.collection('users').doc(id).update({
        'name': editNameC.text,
        'phone': editPhoneC.text,
        if (uploadedImageUrl != null) 'profile_img': uploadedImageUrl,
        'updated_at': FieldValue.serverTimestamp(),
      });

      // =====================
      // UPDATE PASSWORD (OPTIONAL)
      // =====================
      if (editNewPasswordC.text.isNotEmpty) {
        await _auth.currentUser!.updatePassword(editNewPasswordC.text);
      }

      // =====================
      // UPDATE STATE & SESSION
      // =====================
      name.value = editNameC.text;
      phone.value = editPhoneC.text;
      AppSession.name = name.value;
      AppSession.phone = phone.value;

      if (uploadedImageUrl != null) {
        profileImg.value = uploadedImageUrl;
        AppSession.profileImg = uploadedImageUrl;
      }

      Get.snackbar('Berhasil', 'Profil berhasil diperbarui');

      // 🔥 KEMBALI KE PROFILE
      Get.offNamed('/owner-profile');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // ============================================================
  // 🔒 PRIVATE UPLOAD FOTO (REUSE LOGIC LAMA)
  // ============================================================
  Future<String> _uploadProfileImage(PlatformFile file) async {
    final id = userDocId!;
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$_baseUrl/upload/profile'),
    )
      ..fields['userId'] = id
      ..fields['role'] = 'owner';

    if (kIsWeb) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          file.bytes!,
          filename: file.name,
        ),
      );
    } else {
      request.files.add(
        await http.MultipartFile.fromPath('image', file.path!),
      );
    }

    final response = await request.send();
    final body = await response.stream.bytesToString();

    if (response.statusCode != 200) {
      throw Exception(body);
    }

    final json = jsonDecode(body);
    return json['url'];
  }

  // =====================
  // LOGOUT (TIDAK DIUBAH)
  // =====================
  Future<void> logout() async {
    await _auth.signOut();
    await AppSession.clear();
    Get.offAllNamed('/login');
  }
}
