import 'package:flutter/material.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() =>
      _NotificationScreenState();
}

class _NotificationScreenState
    extends State<NotificationScreen> {

  // ============================================================
  // COLORS
  // ============================================================

  static const Color backgroundColor =
      Color(0xFFF7F5E9);

  static const Color cardColor =
      Color(0xFFFFFFFF);

  static const Color lightGreen =
      Color(0xFFE8EEDB);

  static const Color primaryGreen =
      Color(0xFF638B3D);

  static const Color darkGreen =
      Color(0xFF467238);

  static const Color textColor =
      Color(0xFF222222);

  static const Color greyColor =
      Color(0xFF777777);

  // ============================================================
  // NOTIFICATION DATA
  // ============================================================

  List<Map<String, dynamic>> notifications = [
    {
      "title": "New Booking Request",
      "message":
          "A tenant has requested to book Room for Boys.",
      "time": "5 min ago",
      "icon": Icons.calendar_month,
      "isRead": false,
    },
    {
      "title": "New Property Enquiry",
      "message":
          "Someone is interested in your PG for Girls.",
      "time": "30 min ago",
      "icon": Icons.question_answer_outlined,
      "isRead": false,
    },
    {
      "title": "Payment Received",
      "message":
          "₹4,000 rent payment has been received.",
      "time": "2 hours ago",
      "icon": Icons.currency_rupee,
      "isRead": true,
    },
    {
      "title": "Property Viewed",
      "message":
          "Your 1 BHK Flat was viewed by a tenant.",
      "time": "5 hours ago",
      "icon": Icons.visibility_outlined,
      "isRead": true,
    },
    {
      "title": "Property Status",
      "message":
          "Your Room for Boys is currently available.",
      "time": "Yesterday",
      "icon": Icons.home_work_outlined,
      "isRead": true,
    },
  ];

  // ============================================================
  // MARK ONE NOTIFICATION AS READ
  // ============================================================

  void markAsRead(int index) {
    setState(() {
      notifications[index]["isRead"] = true;
    });
  }

  // ============================================================
  // MARK ALL AS READ
  // ============================================================

  void markAllAsRead() {
    setState(() {
      for (var notification in notifications) {
        notification["isRead"] = true;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "All notifications marked as read",
        ),
      ),
    );
  }

  // ============================================================
  // DELETE NOTIFICATION
  // ============================================================

  void deleteNotification(int index) {
    final String title =
        notifications[index]["title"].toString();

    setState(() {
      notifications.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "$title deleted",
        ),
      ),
    );
  }

  // ============================================================
  // CLEAR ALL NOTIFICATIONS
  // ============================================================

  void clearAllNotifications() {
    if (notifications.isEmpty) {
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Clear Notifications",
          ),
          content: const Text(
            "Are you sure you want to clear all notifications?",
          ),
          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                "Cancel",
              ),
            ),

            ElevatedButton(
              onPressed: () {
                setState(() {
                  notifications.clear();
                });

                Navigator.pop(context);

                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                      "All notifications cleared",
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: darkGreen,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                "Clear",
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // NOTIFICATION CARD
  // ============================================================

  Widget notificationCard(
    Map<String, dynamic> notification,
    int index,
  ) {
    final bool isRead =
        notification["isRead"] == true;

    return Dismissible(
      key: ValueKey(
        notification["title"].toString() +
            index.toString(),
      ),

      direction:
          DismissDirection.endToStart,

      onDismissed: (direction) {
        deleteNotification(index);
      },

      background: Container(
        margin:
            const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius:
              BorderRadius.circular(15),
        ),
        alignment:
            Alignment.centerRight,
        padding:
            const EdgeInsets.only(right: 20),
        child: const Icon(
          Icons.delete_outline,
          color: Colors.white,
          size: 28,
        ),
      ),

      child: GestureDetector(
        onTap: () {
          markAsRead(index);
        },
        child: Container(
          margin:
              const EdgeInsets.only(bottom: 12),
          padding:
              const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isRead
                ? cardColor
                : lightGreen,
            borderRadius:
                BorderRadius.circular(15),
            border: Border.all(
              color: isRead
                  ? Colors.black
                      .withOpacity(0.07)
                  : primaryGreen
                      .withOpacity(0.35),
            ),
          ),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [

              // ==================================================
              // ICON
              // ==================================================

              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isRead
                      ? const Color(
                          0xFFF0F1E8,
                        )
                      : primaryGreen,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  notification["icon"]
                      as IconData,
                  color: isRead
                      ? darkGreen
                      : Colors.white,
                  size: 23,
                ),
              ),

              const SizedBox(width: 12),

              // ==================================================
              // TEXT
              // ==================================================

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [

                    Row(
                      children: [

                        Expanded(
                          child: Text(
                            notification[
                                    "title"]
                                .toString(),
                            style:
                                const TextStyle(
                              fontSize: 14,
                              fontWeight:
                                  FontWeight.bold,
                              color:
                                  textColor,
                            ),
                          ),
                        ),

                        if (!isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration:
                                const BoxDecoration(
                              color:
                                  primaryGreen,
                              shape:
                                  BoxShape.circle,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    Text(
                      notification[
                              "message"]
                          .toString(),
                      maxLines: 2,
                      overflow:
                          TextOverflow.ellipsis,
                      style:
                          const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color:
                            greyColor,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      notification["time"]
                          .toString(),
                      style:
                          const TextStyle(
                        fontSize: 10,
                        color:
                            greyColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY NOTIFICATION VIEW
  // ============================================================

  Widget emptyNotificationView() {
    return Center(
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [

          Container(
            width: 90,
            height: 90,
            decoration: const BoxDecoration(
              color: lightGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none,
              size: 48,
              color: darkGreen,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            "No Notifications",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            "You're all caught up!",
            style: TextStyle(
              fontSize: 13,
              color: greyColor,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {

    final int unreadCount =
        notifications
            .where(
              (notification) =>
                  notification["isRead"] == false,
            )
            .length;

    return Scaffold(
      backgroundColor:
          backgroundColor,

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        backgroundColor:
            backgroundColor,

        elevation: 0,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back,
            color: textColor,
          ),
        ),

        title: const Text(
          "Notifications",
          style: TextStyle(
            color: textColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [

          // =====================================================
          // CLEAR ALL
          // =====================================================

          if (notifications.isNotEmpty)
            IconButton(
              onPressed:
                  clearAllNotifications,
              tooltip: "Clear all",
              icon: const Icon(
                Icons.delete_sweep_outlined,
                color: darkGreen,
              ),
            ),
        ],
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: notifications.isEmpty
          ? emptyNotificationView()
          : Column(
              children: [

                // =================================================
                // NOTIFICATION SUMMARY
                // =================================================

                Padding(
                  padding:
                      const EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    12,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: lightGreen,
                      borderRadius:
                          BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [

                        const Icon(
                          Icons.notifications_active,
                          color: darkGreen,
                          size: 22,
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            unreadCount == 0
                                ? "You're all caught up"
                                : "$unreadCount unread notification${unreadCount == 1 ? '' : 's'}",
                            style:
                                const TextStyle(
                              fontSize: 13,
                              fontWeight:
                                  FontWeight.w600,
                              color:
                                  darkGreen,
                            ),
                          ),
                        ),

                        if (unreadCount > 0)
                          TextButton(
                            onPressed:
                                markAllAsRead,
                            child:
                                const Text(
                              "Mark all read",
                              style:
                                  TextStyle(
                                color:
                                    darkGreen,
                                fontSize: 11,
                                fontWeight:
                                    FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // =================================================
                // NOTIFICATION LIST
                // =================================================

                Expanded(
                  child: ListView.builder(
                    padding:
                        const EdgeInsets.fromLTRB(
                      16,
                      4,
                      16,
                      20,
                    ),
                    itemCount:
                        notifications.length,
                    itemBuilder:
                        (context, index) {
                      return notificationCard(
                        notifications[index],
                        index,
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}