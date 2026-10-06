import 'package:flutter/material.dart';

class KeyInfoScreen extends StatelessWidget {
  const KeyInfoScreen({
    super.key,
    this.roomName = "Furnished Single Room",
    this.location = "Rajkot",
    this.price = "₹5,000/M",
    this.rating = "4.7",
  });

  final String roomName;
  final String location;
  final String price;
  final String rating;

  // ============================================================
  // COLORS
  // ============================================================

  static const Color backgroundColor =
      Color(0xFFF7F5E9);

  static const Color cardColor =
      Color(0xFFE8E2CC);

  static const Color darkGreen =
      Color(0xFF467238);

  static const Color primaryGreen =
      Color(0xFF638B3D);

  // ============================================================
  // INFORMATION ROW
  // ============================================================

  Widget infoRow(
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CARD TITLE
  // ============================================================

  Widget sectionTitle(String title) {
    return Center(
      child: Text(
        title,
        style: TextStyle(
          color: darkGreen,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
            size: 22,
          ),
        ),

        title: const Text(
          "Key Info",
          style: TextStyle(
            color: Colors.black,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context)
                  .showSnackBar(
                const SnackBar(
                  content: Text(
                    "No new notifications",
                  ),
                  behavior:
                      SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(
              Icons.notifications_none,
              color: Colors.black,
              size: 27,
            ),
          ),
        ],
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: SafeArea(
        child: LayoutBuilder(
          builder:
              (context, constraints) {
            return SingleChildScrollView(
              padding:
                  const EdgeInsets.fromLTRB(
                8,
                5,
                8,
                20,
              ),

              child: Center(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(
                    maxWidth: 700,
                  ),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      // ==================================================
                      // ROOM OVERVIEW CARD
                      // ==================================================

                      Container(
                        width: double.infinity,

                        padding:
                            const EdgeInsets.all(
                          8,
                        ),

                        decoration:
                            BoxDecoration(
                          color: cardColor,

                          borderRadius:
                              BorderRadius.circular(
                            9,
                          ),

                          border: Border.all(
                            color:
                                const Color(
                              0xFF99937F,
                            ),
                            width: 1,
                          ),
                        ),

                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            sectionTitle(
                              "Room Overview",
                            ),

                            const SizedBox(
                              height: 4,
                            ),

                            infoRow(
                              "Room Type",
                              "Single Room",
                            ),

                            infoRow(
                              "Room Size",
                              "120 sq.ft",
                            ),

                            infoRow(
                              "Rent",
                              price,
                            ),

                            infoRow(
                              "Deposit",
                              "₹10,000",
                            ),

                            infoRow(
                              "Available From",
                              "15 May 2026",
                            ),

                            infoRow(
                              "Preferred Tenant",
                              "Student/Working Professional",
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 14,
                      ),

                      // ==================================================
                      // ABOUT ROOM
                      // ==================================================

                      Container(
                        width: double.infinity,

                        padding:
                            const EdgeInsets
                                .fromLTRB(
                          10,
                          8,
                          10,
                          10,
                        ),

                        decoration:
                            BoxDecoration(
                          color: cardColor,

                          borderRadius:
                              BorderRadius.circular(
                            9,
                          ),

                          border: Border.all(
                            color:
                                const Color(
                              0xFF99937F,
                            ),
                          ),
                        ),

                        child: Column(
                          children: [
                            sectionTitle(
                              "About Room",
                            ),

                            const SizedBox(
                              height: 7,
                            ),

                            const Text(
                              "Comfortable furnished single room with "
                              "modern amenities, perfect for students "
                              "and working professionals seeking a "
                              "convenient stay in Rajkot.",

                              textAlign:
                                  TextAlign.center,

                              style: TextStyle(
                                fontSize: 10,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 14,
                      ),

                      // ==================================================
                      // RULES
                      // ==================================================

                      Container(
                        width: double.infinity,

                        padding:
                            const EdgeInsets
                                .fromLTRB(
                          10,
                          8,
                          10,
                          12,
                        ),

                        decoration:
                            BoxDecoration(
                          color: cardColor,

                          borderRadius:
                              BorderRadius.circular(
                            9,
                          ),

                          border: Border.all(
                            color:
                                const Color(
                              0xFF99937F,
                            ),
                          ),
                        ),

                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [
                            sectionTitle(
                              "Rules",
                            ),

                            const SizedBox(
                              height: 8,
                            ),

                            const Text(
                              "🚫 No Smoking",
                              style:
                                  TextStyle(
                                fontSize: 12,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            const SizedBox(
                              height: 5,
                            ),

                            const Text(
                              "🚫 No Alcohol",
                              style:
                                  TextStyle(
                                fontSize: 12,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 18,
                      ),

                      // ==================================================
                      // BACK BUTTON
                      // ==================================================

                      SizedBox(
                        width: double.infinity,

                        child:
                            ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(
                              context,
                            );
                          },

                          icon: const Icon(
                            Icons.arrow_back,
                            size: 18,
                          ),

                          label: const Text(
                            "Back to Room Details",
                          ),

                          style:
                              ElevatedButton
                                  .styleFrom(
                            backgroundColor:
                                primaryGreen,

                            foregroundColor:
                                Colors.white,

                            padding:
                                const EdgeInsets
                                    .symmetric(
                              vertical: 12,
                            ),

                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                10,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}