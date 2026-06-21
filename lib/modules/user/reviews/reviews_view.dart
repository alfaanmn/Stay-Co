import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ReviewsView extends StatelessWidget {
  final String villaId;

  const ReviewsView({
    super.key,
    required this.villaId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Ulasan Pengguna'),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('villa_reviews')
            .where('villa_id', isEqualTo: villaId)
            // ❌ JANGAN orderBy created_at (biang bug)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                'Belum ada ulasan',
                style: theme.textTheme.bodyMedium,
              ),
            );
          }

          // ===========================
          // 🔥 SORT MANUAL (AMAN)
          // ===========================
          final reviews = snapshot.data!.docs.toList()
            ..sort((a, b) {
              final aTime =
                  (a['created_at'] as Timestamp?)?.toDate() ??
                      DateTime.fromMillisecondsSinceEpoch(0);
              final bTime =
                  (b['created_at'] as Timestamp?)?.toDate() ??
                      DateTime.fromMillisecondsSinceEpoch(0);
              return bTime.compareTo(aTime);
            });

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: reviews.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final data =
                  reviews[index].data() as Map<String, dynamic>;

              final userId = data['user_id'] as String;
              final rating = (data['rating'] ?? 0) as int;
              final comment = data['comment'] ?? '';
              final createdAt =
                  (data['created_at'] as Timestamp?)?.toDate();

              return _ReviewCard(
                userId: userId,
                rating: rating,
                comment: comment,
                createdAt: createdAt,
              );
            },
          );
        },
      ),
    );
  }
}

/// ===========================
/// REVIEW CARD
/// ===========================
class _ReviewCard extends StatelessWidget {
  final String userId;
  final int rating;
  final String comment;
  final DateTime? createdAt;

  const _ReviewCard({
    required this.userId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FutureBuilder<DocumentSnapshot>(
      future:
          FirebaseFirestore.instance.collection('users').doc(userId).get(),
      builder: (context, snapshot) {
        String userName = 'Pengguna';
        String? photoUrl;

        if (snapshot.hasData && snapshot.data!.exists) {
          final user =
              snapshot.data!.data() as Map<String, dynamic>;
          userName = user['name'] ?? 'Pengguna';
          photoUrl = user['profile_img'];
        }

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: theme.shadowColor.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== AVATAR =====
              CircleAvatar(
                radius: 22,
                backgroundColor:
                    theme.colorScheme.primary.withOpacity(0.2),
                backgroundImage:
                    photoUrl != null && photoUrl.isNotEmpty
                        ? NetworkImage(photoUrl)
                        : null,
                child: photoUrl == null || photoUrl.isEmpty
                    ? Text(
                        userName.isNotEmpty
                            ? userName[0].toUpperCase()
                            : 'U',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      )
                    : null,
              ),

              const SizedBox(width: 12),

              // ===== CONTENT =====
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // NAME + DATE
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          userName,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (createdAt != null)
                          Text(
                            '${createdAt!.day}/${createdAt!.month}/${createdAt!.year}',
                            style: theme.textTheme.bodySmall,
                          ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // RATING
                    Row(
                      children: List.generate(
                        5,
                        (index) => Icon(
                          index < rating
                              ? Icons.star
                              : Icons.star_border,
                          size: 16,
                          color: Colors.amber,
                        ),
                      ),
                    ),

                    const SizedBox(height: 6),

                    // COMMENT
                    if (comment.isNotEmpty)
                      Text(
                        comment,
                        style: theme.textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
