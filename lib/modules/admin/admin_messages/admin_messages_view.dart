import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:utp_flutter/app/routes/app_routes.dart';
import 'package:utp_flutter/modules/admin/dashboard/admin_dashboard_viewmodel.dart';

class AdminMessagesView extends StatelessWidget {
  AdminMessagesView({super.key});

  final dashboardC = Get.find<AdminDashboardViewModel>();

  @override
  Widget build(BuildContext context) {
    // 🔥 AUTO SELECT SIDEBAR KE PESAN
    WidgetsBinding.instance.addPostFrameCallback((_) {
      dashboardC.setActiveMenu(4); // index Pesan
    });
    Get.find<AdminDashboardViewModel>().syncSidebar(4);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          'Pesan User',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('admin_chats')
            .orderBy('updatedAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada pesan',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          final chats = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final data = chats[index].data() as Map<String, dynamic>;

              final userId = data['userId'];
              final userName = data['userName'] ?? 'User';
              final lastMessage = data['lastMessage'] ?? '';

              return _ChatUserCard(
                userName: userName,
                lastMessage: lastMessage,
                onTap: () {
                  // 🔥 LOGIC TETAP (TIDAK DIUBAH)
                  Get.toNamed(
                    Routes.adminChat,
                    arguments: {'userId': userId, 'userName': userName},
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

// ==========================
// CHAT USER CARD (TETAP)
// ==========================
class _ChatUserCard extends StatelessWidget {
  final String userName;
  final String lastMessage;
  final VoidCallback onTap;

  const _ChatUserCard({
    required this.userName,
    required this.lastMessage,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFF4F46E5).withOpacity(0.15),
              child: const Icon(Icons.person, color: Color(0xFF4F46E5)),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
