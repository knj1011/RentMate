import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/booking_model.dart';
import '../services/booking_service.dart';

class BookingScreen extends StatefulWidget {
  final String? propertyName;
  final String? location;
  final String? price;
  final String? image;
  final Map<String, dynamic> property;

  const BookingScreen({
    super.key,
    this.propertyName,
    this.location,
    this.price,
    this.image,
    required this.property,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final Color backgroundColor = const Color(0xFFF7F5E9);
  final Color cardColor = const Color(0xFFE8E2CC);
  final Color primaryGreen = const Color(0xFF638B3D);
  final Color darkGreen = const Color(0xFF467238);
  final Color iconColor = const Color(0xFF4F5A53);

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController propertyController = TextEditingController();
  final TextEditingController membersController = TextEditingController(
    text: '1',
  );
  final TextEditingController messageController = TextEditingController();

  final BookingService bookingService = BookingService();

  String selectedProperty = '';
  String selectedDuration = '1 Month';

  DateTime? selectedDate;

  bool acceptedTerms = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    selectedProperty =
        widget.propertyName ??
        widget.property['name']?.toString() ??
        widget.property['title']?.toString() ??
        '';

    propertyController.text = selectedProperty;

    if (widget.propertyName == null &&
        widget.property['name'] == null &&
        widget.property['title'] == null) {
      selectedProperty = '';
    }
  }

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

  String get propertyLocation {
    return widget.location ?? widget.property['location']?.toString() ?? '';
  }

  String get propertyImage {
    return widget.image ??
        widget.property['imageUrl']?.toString() ??
        widget.property['image']?.toString() ??
        '';
  }

  double get monthlyRent {
    final value = widget.property['price'] ?? widget.price;

    if (value is num) {
      return value.toDouble();
    }

    if (value != null) {
      final cleanPrice = value
          .toString()
          .replaceAll('₹', '')
          .replaceAll(',', '')
          .split('/')
          .first;

      return double.tryParse(cleanPrice) ?? 0;
    }

    return 0;
  }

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

    if (pickedDate != null && mounted) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  String get formattedDate {
    if (selectedDate == null) {
      return 'Select booking date';
    }

    return '${selectedDate!.day.toString().padLeft(2, '0')}/'
        '${selectedDate!.month.toString().padLeft(2, '0')}/'
        '${selectedDate!.year}';
  }

  bool validateForm() {
    if (nameController.text.trim().isEmpty) {
      showError('Please enter your name.');
      return false;
    }

    if (phoneController.text.trim().length != 10) {
      showError('Please enter a valid 10-digit phone number.');
      return false;
    }

    if (emailController.text.trim().isEmpty ||
        !emailController.text.trim().contains('@')) {
      showError('Please enter a valid email address.');
      return false;
    }

    if (propertyController.text.trim().isEmpty) {
      showError('Please enter property name.');
      return false;
    }

    if (monthlyRent <= 0) {
      showError('Property rent is not available.');
      return false;
    }

    final memberCount = int.tryParse(membersController.text.trim());

    if (memberCount == null || memberCount < 1) {
      showError('Please enter a valid number of members.');
      return false;
    }

    if (selectedDate == null) {
      showError('Please select booking date.');
      return false;
    }

    if (!acceptedTerms) {
      showError('Please accept the terms and conditions.');
      return false;
    }

    return true;
  }

  void showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void confirmBooking() {
    if (isLoading || !validateForm()) return;

    final memberCount = int.tryParse(membersController.text.trim()) ?? 1;

    showDialog(
      context: context,
      builder: (dialogContext) {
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
                  'Confirm Booking',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bookingDetail('Name', nameController.text.trim()),
                bookingDetail('Phone', phoneController.text.trim()),
                bookingDetail('Property', propertyController.text.trim()),
                bookingDetail('Members', memberCount.toString()),
                bookingDetail('Duration', selectedDuration),
                bookingDetail('Booking Date', formattedDate),
                bookingDetail(
                  'Monthly Rent',
                  '₹${monthlyRent.toStringAsFixed(0)}',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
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
                Navigator.pop(dialogContext);
                saveBooking(memberCount);
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }

  Future<void> saveBooking(int memberCount) async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      showError('Please login before booking.');
      return;
    }

    final propertyId = widget.property['id']?.toString() ?? '';
    final ownerId = widget.property['ownerId']?.toString() ?? '';

    if (propertyId.isEmpty || ownerId.isEmpty) {
      showError(
        'Property ID or owner ID is missing. Please open the property again.',
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    final booking = BookingModel(
      id: '',
      tenantId: currentUser.uid,
      propertyId: propertyId,
      ownerId: ownerId,
      status: 'Pending',
      bookingDate: selectedDate,
      createdAt: DateTime.now(),
      tenantName: nameController.text.trim(),
      tenantEmail: emailController.text.trim(),
      tenantPhone: phoneController.text.trim(),
      propertyName: propertyController.text.trim(),
      location: propertyLocation,
      price: monthlyRent.toInt(),
      members: memberCount,
      duration: selectedDuration,
      message: messageController.text.trim(),
    );

    final error = await bookingService.createBooking(booking);

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (error != null) {
      showError(error);
      return;
    }

    showSuccessBottomSheet(memberCount);
  }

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

  void showSuccessBottomSheet(int memberCount) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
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
                  const Text(
                    'Booking Successful!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your booking request has been submitted successfully.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                  ),
                  const SizedBox(height: 18),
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
                          'Property',
                          propertyController.text.trim(),
                        ),
                        bookingDetail('Members', memberCount.toString()),
                        bookingDetail('Duration', selectedDuration),
                        bookingDetail('Date', formattedDate),
                        bookingDetail('Status', 'Pending'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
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
                        Navigator.pop(sheetContext);
                        Navigator.pop(context);
                      },
                      child: const Text(
                        'Done',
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

  Widget propertyPreview() {
    if (selectedProperty.trim().isEmpty) {
      return const SizedBox();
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
            child: propertyImage.isNotEmpty
                ? Image.network(
                    propertyImage,
                    width: 65,
                    height: 65,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return propertyPlaceholder();
                    },
                  )
                : propertyPlaceholder(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedProperty,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  propertyLocation,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 5),
                Text(
                  '₹${monthlyRent.toStringAsFixed(0)}/month',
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

  Widget propertyPlaceholder() {
    return Container(
      width: 65,
      height: 65,
      color: Colors.grey.shade300,
      child: const Icon(Icons.home, size: 30),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Book Property',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                                'Book Your Stay',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Fill in the details below to book your property.',
                                style: TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  sectionTitle('Personal Information', Icons.person_outline),
                  const SizedBox(height: 12),

                  TextField(
                    controller: nameController,
                    keyboardType: TextInputType.name,
                    textCapitalization: TextCapitalization.words,
                    decoration: inputDecoration(
                      label: 'Full Name',
                      icon: Icons.person_outline,
                    ),
                  ),
                  const SizedBox(height: 14),

                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: inputDecoration(
                      label: 'Phone Number',
                      icon: Icons.phone_outlined,
                    ),
                  ),
                  const SizedBox(height: 14),

                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: inputDecoration(
                      label: 'Email Address',
                      icon: Icons.email_outlined,
                    ),
                  ),
                  const SizedBox(height: 25),

                  sectionTitle('Property Information', Icons.home_outlined),
                  const SizedBox(height: 12),

                  TextField(
                    controller: propertyController,
                    readOnly: true,
                    decoration: inputDecoration(
                      label: 'Property Name',
                      icon: Icons.home_outlined,
                    ),
                  ),

                  propertyPreview(),
                  const SizedBox(height: 14),

                  TextField(
                    controller: membersController,
                    keyboardType: TextInputType.number,
                    decoration: inputDecoration(
                      label: 'Number of Members',
                      icon: Icons.people_outline,
                    ),
                  ),
                  const SizedBox(height: 14),

                  DropdownButtonFormField<String>(
                    initialValue: selectedDuration,
                    decoration: inputDecoration(
                      label: 'Booking Duration',
                      icon: Icons.calendar_month_outlined,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: '1 Month',
                        child: Text('1 Month'),
                      ),
                      DropdownMenuItem(
                        value: '3 Months',
                        child: Text('3 Months'),
                      ),
                      DropdownMenuItem(
                        value: '6 Months',
                        child: Text('6 Months'),
                      ),
                      DropdownMenuItem(
                        value: '12 Months',
                        child: Text('12 Months'),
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

                  sectionTitle('Additional Message', Icons.message_outlined),
                  const SizedBox(height: 12),

                  TextField(
                    controller: messageController,
                    maxLines: 4,
                    keyboardType: TextInputType.multiline,
                    decoration: inputDecoration(
                      label: 'Message (Optional)',
                      icon: Icons.message_outlined,
                    ),
                  ),
                  const SizedBox(height: 20),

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
                        'I agree to the booking terms and conditions.',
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

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: primaryGreen.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Booking Summary',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 15),
                        summaryRow(
                          'Property',
                          propertyController.text.isEmpty
                              ? 'Not selected'
                              : propertyController.text,
                        ),
                        summaryRow('Duration', selectedDuration),
                        summaryRow(
                          'Members',
                          membersController.text.isEmpty
                              ? '1'
                              : membersController.text,
                        ),
                        summaryRow(
                          'Monthly Rent',
                          '₹${monthlyRent.toStringAsFixed(0)}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: isLoading ? null : confirmBooking,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey,
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.book_online_outlined),
                      label: Text(
                        isLoading ? 'Saving Booking...' : 'Confirm Booking',
                        style: const TextStyle(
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
        ),
      ),
    );
  }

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
