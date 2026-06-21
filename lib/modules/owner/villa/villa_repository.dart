import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart'; // kIsWeb
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

class VillaRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ⚠️ sesuaikan jika backend beda
  static const String _baseUrl = 'http://localhost:3000/api/upload';

  // =====================================================
  // UPLOAD MULTI FOTO VILLA
  // =====================================================
  Future<Map<String, List<String>>> uploadVillaImages({
    required String ownerId,
    required String villaId,
    List<Uint8List>? webImages, // WEB
    List<File>? mobileImages,   // MOBILE
  }) async {
    final uri = Uri.parse('$_baseUrl/villa');

    final request = http.MultipartRequest('POST', uri)
      ..fields['ownerId'] = ownerId
      ..fields['villaId'] = villaId;

    // =========================
    // WEB
    // =========================
    if (kIsWeb) {
      if (webImages == null || webImages.isEmpty) {
        throw Exception('Image bytes kosong (web)');
      }

      for (int i = 0; i < webImages.length; i++) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'images', // 🔥 HARUS "images"
            webImages[i],
            filename: '$villaId-$i.jpg',
          ),
        );
      }
    }

    // =========================
    // MOBILE
    // =========================
    else {
      if (mobileImages == null || mobileImages.isEmpty) {
        throw Exception('File kosong (mobile)');
      }

      for (final file in mobileImages) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'images', // 🔥 HARUS "images"
            file.path,
          ),
        );
      }
    }

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode != 200) {
      throw Exception('Upload villa gagal: $responseBody');
    }

    final json = jsonDecode(responseBody);

    return {
      'images': List<String>.from(json['images'] ?? []),
      'paths': List<String>.from(json['paths'] ?? []),
    };
  }

  // =====================================================
  // DELETE 1 FOTO VILLA
  // =====================================================
  Future<void> deleteVillaImage({
    required String imagePath, // path internal atau publicUrl
  }) async {
    final uri = Uri.parse('$_baseUrl/villa/image');

    final response = await http.delete(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'imagePath': imagePath,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal hapus foto villa: ${response.body}');
    }
  }

  // =====================================================
  // CREATE VILLA (FIRESTORE)
  // =====================================================
  Future<void> createVilla({
    required String villaId,
    required String ownerId,
    required Map<String, dynamic> data,
  }) async {
    await _db.collection('villas').doc(villaId).set({
      ...data,
      'owner_id': ownerId,
      'created_at': FieldValue.serverTimestamp(),
    });
  }

  // =====================================================
  // UPDATE VILLA (FIRESTORE)
  // =====================================================
  Future<void> updateVilla({
    required String villaId,
    required Map<String, dynamic> data,
  }) async {
    await _db.collection('villas').doc(villaId).update({
      ...data,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  // =====================================================
  // DELETE VILLA (FIRESTORE)
  // =====================================================
  Future<void> deleteVilla(String villaId) async {
    await _db.collection('villas').doc(villaId).delete();
  }
}
