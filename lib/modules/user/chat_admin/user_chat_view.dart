import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:utp_flutter/app/routes/app_routes.dart';
import 'user_chat_viewmodel.dart';

class UserChatView extends GetView<UserChatViewModel> {
  const UserChatView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      // ================= APP BAR =================
      appBar: AppBar(
        // ✅ Web-safe back: jangan pop ke route root/splash
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // kalau bisa pop, pop. kalau tidak, balik ke home.
            if (Get.key.currentState?.canPop() ?? false) {
              Get.back();
            } else {
              Get.offAllNamed(Routes.home);
            }
          },
        ),

        title: const Text('Chat Admin'),
        centerTitle: true,

        // ✅ Theme aware (jangan pakai transparent / hardcode)
        backgroundColor: theme.appBarTheme.backgroundColor ?? colors.surface,
        foregroundColor: theme.appBarTheme.foregroundColor ?? colors.onSurface,
        elevation: theme.appBarTheme.elevation ?? 0,
      ),

      body: Column(
        children: [
          // ================= LIST PESAN =================
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('admin_chats')
                  .doc(controller.userId)
                  .collection('messages')
                  .orderBy('createdAt')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final messages = snapshot.data!.docs;

                if (messages.isEmpty) {
                  return Center(
                    child: Text(
                      'Belum ada pesan',
                      style: theme.textTheme.bodyMedium,
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final data =
                        messages[index].data() as Map<String, dynamic>;
                    final isUser = data['sender'] == 'user';

                    // ✅ bubble theme-aware
                    final bubbleColor = isUser
                        ? colors.primary
                        : (theme.brightness == Brightness.dark
                            ? colors.surfaceVariant
                            : Colors.grey.shade300);

                    final textColor =
                        isUser ? colors.onPrimary : colors.onSurface;

                    return Align(
                      alignment: isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: bubbleColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          data['text'] ?? '',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // ================= INPUT =================
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  top: BorderSide(
                    color: colors.outlineVariant,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.messageC,
                      style: theme.textTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText: 'Ketik pesan...',
                        hintStyle: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurface.withOpacity(0.6),
                        ),
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(
                      Icons.send,
                      color: colors.primary,
                    ),
                    onPressed: controller.sendUserMessage, // ✅
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
