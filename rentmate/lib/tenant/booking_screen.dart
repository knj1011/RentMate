import 'package:flutter/material.dart';

class BookingScreen extends StatefulWidget {
  final String? propertyName;
  final String? location;
  final String? price;
  final String? image;

  const BookingScreen({
    super.key,
    this.propertyName,
    this.location,
    this.price,
    this.image,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  // ============================================================
  // COLORS
  // ============================================================

  final Color backgroundColor = const Color(0xFFF7F5E9);
  final Color cardColor = const Color(0xFFE8E2CC);
  final Color primaryGreen = const Color(0xFF638B3D);
  final Color darkGreen = const Color(0xFF467238);
  final Color iconColor = const Color(0xFF4F5A53);

  // ============================================================
  // CONTROLLERS
  // ============================================================

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController propertyController = TextEditingController();
  final TextEditingController membersController = TextEditingController(
    text: "1",
  );
  final TextEditingController messageController = TextEditingController();

  // ============================================================
  // VARIABLES
  // ============================================================

  String selectedProperty = "";
  String selectedDuration = "1 Month";

  DateTime? selectedDate;

  double members = 1;

  bool acceptedTerms = false;

  // ============================================================
  // PROPERTY LIST
  // ============================================================

  List<Map<String, String>> properties = [
    {
      "name": "Room for Boys",
      "location": "Rajkot",
      "price": "₹4,000/month",
      "image":
          "https://images.unsplash.com/photo-1560185008-b033106af5c3?auto=format&fit=crop&w=900&q=80",
    },
    {
      "name": "Modern PG Room",
      "location": "Rajkot",
      "price": "₹5,500/month",
      "image":
          "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=900&q=80",
    },
    {
      "name": "Premium Flat",
      "location": "Rajkot",
      "price": "₹8,000/month",
      "image":
          "https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=900&q=80",
    },
  ];

  // ============================================================
  // INIT STATE
  // ============================================================

  @override
  void initState() {
    super.initState();

    // If a property is passed from Room Detail page,
    // automatically fill the property name.
    if (widget.propertyName != null && widget.propertyName!.trim().isNotEmpty) {
      selectedProperty = widget.propertyName!.trim();

      bool exists = properties.any(
        (property) => property["name"] == selectedProperty,
      );

      // If property doesn't exist in the predefined list,
      // add it temporarily.
      if (!exists) {
        properties.insert(0, {
          "name": selectedProperty,
          "location": widget.location ?? "Rajkot",
          "price": widget.price ?? "₹5,000/month",
          "image":
              widget.image ??
              "https://images.unsplash.com/photo-1560185008-b033106af5c3?auto=format&fit=crop&w=900&q=80",
        });
      }

      propertyController.text = selectedProperty;
    } else {
      // If opened directly from Booking menu,
      // keep property field empty so user can type.
      selectedProperty = "";
      propertyController.clear();
    }

    // Keep selected property synchronized with the text field.
    propertyController.addListener(() {
      if (selectedProperty != propertyController.text) {
        setState(() {
          selectedProperty = propertyController.text;
        });
      }
    });
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    propertyController.dispose();
    membersController.dispose();
    messageController.dispose();

    super.dispose();
  }

  // ============================================================
  // GET SELECTED PROPERTY
  // ============================================================

  Map<String, String>? get selectedPropertyData {
    try {
      return properties.firstWhere(
        (property) =>
            property["name"]?.toLowerCase() ==
            selectedProperty.trim().toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  // ============================================================
  // MONTHLY RENT
  // ============================================================

  double get monthlyRent {
    final property = selectedPropertyData;

    if (property != null) {
      String priceText = property["price"] ?? "₹5000";

      String cleanPrice = priceText
          .replaceAll("₹", "")
          .replaceAll(",", "")
          .split("/")
          .first;

      return double.tryParse(cleanPrice) ?? 5000;
    }

    // Default rent for manually entered property
    return 5000;
  }

  // ============================================================
  // INPUT DECORATION
  // ============================================================

  InputDecoration inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primaryGreen),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: primaryGreen, width: 2),
      ),
    );
  }

  // ============================================================
  // DATE PICKER
  // ============================================================

  Future<void> selectDate() async {
    DateTime today = DateTime.now();

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today,
      lastDate: DateTime(today.year + 2),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryGreen,
              onPrimary: Colors.white,
              surface: backgroundColor,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  // ============================================================
  // FORMAT DATE
  // ============================================================

  String get formattedDate {
    if (selectedDate == null) {
      return "Select booking date";
    }

    return "${selectedDate!.day.toString().padLeft(2, '0')}/"
        "${selectedDate!.month.toString().padLeft(2, '0')}/"
        "${selectedDate!.year}";
  }

  // ============================================================
  // VALIDATE FORM
  // ============================================================

  bool validateForm() {
    if (nameController.text.trim().isEmpty) {
      showError("Please enter your name.");
      return false;
    }

    if (phoneController.text.trim().isEmpty) {
      showError("Please enter your phone number.");
      return false;
    }

    if (phoneController.text.trim().length < 10) {
      showError("Please enter a valid phone number.");
      return false;
    }

    if (emailController.text.trim().isEmpty) {
      showError("Please enter your email.");
      return false;
    }

    if (!emailController.text.contains("@")) {
      showError("Please enter a valid email address.");
      return false;
    }

    if (propertyController.text.trim().isEmpty) {
      showError("Please enter property name.");
      return false;
    }

    int? memberCount = int.tryParse(membersController.text.trim());

    if (memberCount == null || memberCount < 1) {
      showError("Please enter a valid number of members.");
      return false;
    }

    if (selectedDate == null) {
      showError("Please select booking date.");
      return false;
    }

    if (!acceptedTerms) {
      showError("Please accept the terms and conditions.");
      return false;
    }

    return true;
  }

  // ============================================================
  // ERROR MESSAGE
  // ============================================================

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ============================================================
  // CONFIRM BOOKING
  // ============================================================

  void confirmBooking() {
    if (!validateForm()) {
      return;
    }

    int memberCount = int.tryParse(membersController.text.trim()) ?? 1;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.check_circle_outline, color: primaryGreen, size: 30),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  "Confirm Booking",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bookingDetail("Name", nameController.text.trim()),
                bookingDetail("Phone", phoneController.text.trim()),
                bookingDetail("Property", propertyController.text.trim()),
                bookingDetail("Members", memberCount.toString()),
                bookingDetail("Duration", selectedDuration),
                bookingDetail("Booking Date", formattedDate),
                bookingDetail(
                  "Monthly Rent",
                  "₹${monthlyRent.toStringAsFixed(0)}",
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                "Cancel",
                style: TextStyle(color: Colors.grey.shade700),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                showSuccessBottomSheet(memberCount);
              },
              child: const Text("Confirm"),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // BOOKING DETAIL
  // ============================================================

  Widget bookingDetail(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  // ============================================================
  // SUCCESS BOTTOM SHEET
  // ============================================================

  void showSuccessBottomSheet(int memberCount) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SafeArea(
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.90,
            ),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(30),
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // =====================================================
                  // SUCCESS ICON
                  // =====================================================
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: primaryGreen,
                    child: const Icon(
                      Icons.check,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // =====================================================
                  // TITLE
                  // =====================================================
                  const Text(
                    "Booking Successful!",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  // =====================================================
                  // MESSAGE
                  // =====================================================
                  Text(
                    "Your booking request has been submitted successfully.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                  ),

                  const SizedBox(height: 18),

                  // =====================================================
                  // BOOKING DETAILS
                  // =====================================================
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        bookingDetail(
                          "Property",
                          propertyController.text.trim(),
                        ),

                        bookingDetail("Members", memberCount.toString()),

                        bookingDetail("Duration", selectedDuration),

                        bookingDetail("Date", formattedDate),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // =====================================================
                  // DONE BUTTON
                  // =====================================================
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      child: const Text(
                        "Done",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 5),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // PROPERTY PREVIEW
  // ============================================================

  Widget propertyPreview() {
    if (selectedProperty.trim().isEmpty) {
      return const SizedBox();
    }

    final property = selectedPropertyData;

    if (property == null) {
      return Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.home_outlined, color: primaryGreen),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "Property: ${propertyController.text}",
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              property["image"] ?? "",
              width: 65,
              height: 65,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 65,
                  height: 65,
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.home, size: 30),
                );
              },
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  property["name"] ?? "",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  property["location"] ?? "",
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 5),
                Text(
                  property["price"] ?? "",
                  style: TextStyle(
                    color: darkGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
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
    return Scaffold(
      backgroundColor: backgroundColor,

      // ========================================================
      // APP BAR
      // ========================================================
      appBar: AppBar(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Book Property",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      // ========================================================
      // BODY
      // ========================================================
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ==================================================
                      // HEADER
                      // ==================================================
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: primaryGreen,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Icon(
                                Icons.home_work_outlined,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),

                            const SizedBox(width: 15),

                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Book Your Stay",
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    "Fill in the details below to book your property.",
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ==================================================
                      // PERSONAL INFORMATION
                      // ==================================================
                      sectionTitle(
                        "Personal Information",
                        Icons.person_outline,
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: nameController,
                        keyboardType: TextInputType.name,
                        textCapitalization: TextCapitalization.words,
                        decoration: inputDecoration(
                          label: "Full Name",
                          icon: Icons.person_outline,
                        ),
                      ),

                      const SizedBox(height: 14),

                      TextField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        decoration: inputDecoration(
                          label: "Phone Number",
                          icon: Icons.phone_outlined,
                        ),
                      ),

                      const SizedBox(height: 14),

                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: inputDecoration(
                          label: "Email Address",
                          icon: Icons.email_outlined,
                        ),
                      ),

                      const SizedBox(height: 25),

                      // ==================================================
                      // PROPERTY INFORMATION
                      // ==================================================
                      sectionTitle("Property Information", Icons.home_outlined),

                      const SizedBox(height: 12),

                      // IMPORTANT:
                      // Property name is now EDITABLE.
                      TextField(
                        controller: propertyController,
                        keyboardType: TextInputType.text,
                        textCapitalization: TextCapitalization.words,
                        decoration: inputDecoration(
                          label: "Property Name",
                          icon: Icons.home_outlined,
                        ),
                        onChanged: (value) {
                          setState(() {
                            selectedProperty = value;
                          });
                        },
                      ),

                      propertyPreview(),

                      const SizedBox(height: 14),

                      // ==================================================
                      // MEMBERS
                      // ==================================================
                      TextField(
                        controller: membersController,
                        keyboardType: TextInputType.number,
                        decoration: inputDecoration(
                          label: "Number of Members",
                          icon: Icons.people_outline,
                        ),
                        onChanged: (value) {
                          double? number = double.tryParse(value);

                          if (number != null && number > 0) {
                            setState(() {
                              members = number;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 14),

                      // ==================================================
                      // DURATION
                      // ==================================================
                      DropdownButtonFormField<String>(
                        value: selectedDuration,
                        decoration: inputDecoration(
                          label: "Booking Duration",
                          icon: Icons.calendar_month_outlined,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: "1 Month",
                            child: Text("1 Month"),
                          ),
                          DropdownMenuItem(
                            value: "3 Months",
                            child: Text("3 Months"),
                          ),
                          DropdownMenuItem(
                            value: "6 Months",
                            child: Text("6 Months"),
                          ),
                          DropdownMenuItem(
                            value: "12 Months",
                            child: Text("12 Months"),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              selectedDuration = value;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 14),

                      // ==================================================
                      // BOOKING DATE
                      // ==================================================
                      InkWell(
                        onTap: selectDate,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 17,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.event_outlined, color: primaryGreen),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  formattedDate,
                                  style: TextStyle(
                                    color: selectedDate == null
                                        ? Colors.grey.shade600
                                        : Colors.black,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              Icon(Icons.arrow_drop_down, color: iconColor),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      // ==================================================
                      // MESSAGE
                      // ==================================================
                      sectionTitle(
                        "Additional Message",
                        Icons.message_outlined,
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: messageController,
                        maxLines: 4,
                        keyboardType: TextInputType.multiline,
                        decoration: inputDecoration(
                          label: "Message (Optional)",
                          icon: Icons.message_outlined,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ==================================================
                      // TERMS CHECKBOX
                      // ==================================================
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: CheckboxListTile(
                          value: acceptedTerms,
                          activeColor: primaryGreen,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text(
                            "I agree to the booking terms and conditions.",
                            style: TextStyle(fontSize: 14),
                          ),
                          onChanged: (value) {
                            setState(() {
                              acceptedTerms = value ?? false;
                            });
                          },
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ==================================================
                      // PRICE SUMMARY
                      // ==================================================
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: primaryGreen.withOpacity(0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Booking Summary",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 15),

                            summaryRow(
                              "Property",
                              propertyController.text.isEmpty
                                  ? "Not selected"
                                  : propertyController.text,
                            ),

                            summaryRow("Duration", selectedDuration),

                            summaryRow(
                              "Members",
                              membersController.text.isEmpty
                                  ? "1"
                                  : membersController.text,
                            ),

                            summaryRow(
                              "Monthly Rent",
                              "₹${monthlyRent.toStringAsFixed(0)}",
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      // ==================================================
                      // BOOK BUTTON
                      // ==================================================
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton.icon(
                          onPressed: confirmBooking,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryGreen,
                            foregroundColor: Colors.white,
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(Icons.book_online_outlined),
                          label: const Text(
                            "Confirm Booking",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),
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
  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: primaryGreen, size: 24),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  // ============================================================
  // SUMMARY ROW
  // ============================================================

  Widget summaryRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: TextStyle(color: Colors.grey.shade700)),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
