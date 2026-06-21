import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:utp_flutter/modules/user/reviews/reviews_view.dart';
import 'detail_viewmodel.dart';

// Chat Room
import 'package:utp_flutter/modules/user/chat_room/chat_room_view.dart';
import 'package:utp_flutter/modules/user/chat_room/chat_room_binding.dart';

class DetailView extends StatelessWidget {
  final String villaId;
  final Map<String, dynamic> villaData;

  const DetailView({
    super.key,
    required this.villaId,
    required this.villaData,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    // ⚠️ TETAP SEPERTI PUNYA KAMU (tidak diubah)
    final controller = Get.put(
      DetailViewModel(villaId, villaData),
      tag: villaId,
    );

    final String name = villaData['name'] ?? 'Tanpa Nama';
    final String location = villaData['location'] ?? '-';
    final int weekdayPrice =
        controller.parsePrice(villaData['weekday_price']);
    final int weekendPrice =
        controller.parsePrice(villaData['weekend_price']);
    final String description = villaData['description'] ?? '';
    final String mapsLink = villaData['maps_link'] ?? '';
    final String ownerId = villaData['owner_id'] ?? 'UNKNOWN_OWNER';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      // ================= APP BAR =================
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        title: Text(
          name,
          style: theme.textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () {
              Get.to(
                () => const ChatRoomView(),
                binding: ChatRoomBinding(),
                arguments: {
                  'villaId': villaId,
                  'ownerId': ownerId,
                  'userId': controller.uid,
                },
              );
            },
          ),
          StreamBuilder<bool>(
            stream: controller.favoriteStream(),
            builder: (context, snapshot) {
              final isFav = snapshot.data ?? false;
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.red : colors.onSurfaceVariant,
                ),
                onPressed: () => controller.toggleFavorite(context),
              );
            },
          ),
        ],
      ),

      // ================= BOTTOM BUTTON =================
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Obx(
            () => SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: colors.primary,
                ),
                onPressed: controller.loadingBooking.value
                    ? null
                    : () => controller.createBooking(context),
                child: Text(
                  controller.loadingBooking.value
                      ? 'Memproses...'
                      : 'Pesan',
                  style: TextStyle(
                    color: colors.onPrimary,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),

      // ================= BODY =================
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= FOTO =================
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: controller.images.isEmpty
                    ? Container(color: colors.surfaceVariant)
                    : PageView.builder(
                        controller: controller.imagePageController,
                        itemCount: controller.images.length,
                        onPageChanged:
                            controller.onImagePageChanged,
                        itemBuilder: (context, index) {
                          return Image.network(
                            controller.images[index],
                            fit: BoxFit.cover,
                          );
                        },
                      ),
              ),
            ),

            // ================= CONTENT =================
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(location),

                    const SizedBox(height: 8),

                    // ================= RATING DISPLAY =================
                    Row(
                      children: [
                        const Icon(Icons.star,
                            color: Colors.amber, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          controller.ratingAvg.value
                              .toStringAsFixed(1),
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(${controller.ratingCount.value})',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    GestureDetector(
                      onTap: () {
                        Get.to(
                          () => ReviewsView(villaId: villaId),
                        );
                      },
                      child: Text(
                        'Lihat ulasan',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text("Weekday: Rp $weekdayPrice"),
                    Text("Weekend: Rp $weekendPrice"),

                    const SizedBox(height: 24),
                    Text("Deskripsi",
                        style: theme.textTheme.titleMedium),
                    Text(
                      description.isEmpty
                          ? "Belum ada deskripsi."
                          : description,
                    ),

                    if (mapsLink.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        icon:
                            const Icon(Icons.location_on_outlined),
                        label:
                            const Text("Lihat di Google Maps"),
                        onPressed: () =>
                            controller.openMaps(context, mapsLink),
                      ),
                    ],

                    const SizedBox(height: 32),

                    // ================= INPUT RATING (DIMODIFIKASI) =================
                    Obx(() {
                      if (controller.checkingCanRate.value) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      if (!controller.canRate.value) {
                        return const Text(
                          'Rating hanya dapat diberikan setelah menginap',
                          style: TextStyle(color: Colors.grey),
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Beri Rating",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),

                          Row(
                            children: List.generate(5, (index) {
                              return Obx(
                                () => IconButton(
                                  icon: Icon(
                                    index <
                                            controller.selectedRating
                                                .value
                                        ? Icons.star
                                        : Icons.star_border,
                                    color: Colors.amber,
                                  ),
                                  onPressed: () =>
                                      controller.selectedRating.value =
                                          index + 1,
                                ),
                              );
                            }),
                          ),

                          TextField(
                            controller:
                                controller.ratingComment,
                            decoration: const InputDecoration(
                              hintText:
                                  'Tulis ulasan (opsional)',
                            ),
                          ),

                          const SizedBox(height: 12),

                          Obx(
                            () => ElevatedButton(
                              onPressed: controller
                                      .submittingRating.value
                                  ? null
                                  : () => controller
                                      .submitRating(context),
                              child: controller
                                      .submittingRating.value
                                  ? const CircularProgressIndicator()
                                  : const Text(
                                      'Kirim Ulasan'),
                            ),
                          ),
                        ],
                      );
                    }),

                    const SizedBox(height: 32),

                    // ================= CALENDAR =================
                    const Text(
                      "Tanggal Menginap",
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),

                    if (controller.loadingCalendar.value)
                      const Center(
                          child: CircularProgressIndicator())
                    else
                      TableCalendar(
                        firstDay: controller.firstDay,
                        lastDay: controller.lastDay,
                        focusedDay:
                            controller.focusedDay.value,
                        headerStyle: const HeaderStyle(
                          formatButtonVisible: false,
                          titleCentered: true,
                        ),
                        calendarFormat:
                            CalendarFormat.month,
                        selectedDayPredicate:
                            controller.isSelected,
                        onDaySelected:
                            (selectedDay, focusedDay) {
                          controller.focusedDay.value =
                              focusedDay;
                          controller.onSelectDay(
                              selectedDay, context);
                        },
                        calendarBuilders:
                            CalendarBuilders(
                          defaultBuilder: (c, d, f) =>
                              _buildDayCell(
                                  c, d, controller),
                          todayBuilder: (c, d, f) =>
                              _buildDayCell(
                                  c, d, controller),
                        ),
                      ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= DAY CELL =================
  Widget _buildDayCell(
    BuildContext context,
    DateTime day,
    DetailViewModel controller,
  ) {
    final d = DateTime(day.year, day.month, day.day);
    final isPast = d.isBefore(controller.todayNorm);
    final isBooked = controller.isBooked(d);
    final isSelected = controller.isSelected(d);
    final inRange = controller.isInSelectedRange(d);

    Color bg = Colors.transparent;
    Color textColor = Colors.black;

    if (isBooked) {
      bg = Colors.red;
      textColor = Colors.white;
    } else if (isSelected || inRange) {
      bg = Colors.black;
      textColor = Colors.white;
    } else if (isPast) {
      textColor = Colors.grey;
    }

    return Center(
      child: Container(
        width: 32,
        height: 32,
        decoration:
            BoxDecoration(color: bg, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Text(
          '${day.day}',
          style:
              TextStyle(color: textColor, fontSize: 13),
        ),
      ),
    );
  }
}
