import 'package:flutter/material.dart';

const Color editBackgroundColor = Color(0xFFF8FAF8);
const Color editPrimaryGreen = Color(0xFF2E7D32);
const Color editDarkGreen = Color(0xFF1B3A1F);
const Color editLightGreen = Color(0xFFE8F5E9);
const Color editGreyText = Color(0xFF626862);

class EditProfileScreen extends StatefulWidget {
  final String name;
  final String email;
  final String phone;
  final String city;

  const EditProfileScreen({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
  });

  @override
  State<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // ------------------------------------------------------------
  // CONTROLLERS
  // ------------------------------------------------------------

  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController cityController;

  // ------------------------------------------------------------
  // FORM KEY
  // ------------------------------------------------------------

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.name,
    );

    emailController = TextEditingController(
      text: widget.email,
    );

    phoneController = TextEditingController(
      text: widget.phone,
    );

    cityController = TextEditingController(
      text: widget.city,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    cityController.dispose();

    super.dispose();
  }

  // ------------------------------------------------------------
  // INPUT DECORATION
  // ------------------------------------------------------------

  InputDecoration inputDecoration({
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,

      labelStyle: const TextStyle(
        color: editGreyText,
      ),

      hintStyle: const TextStyle(
        color: Colors.grey,
      ),

      prefixIcon: Icon(
        icon,
        color: editPrimaryGreen,
      ),

      filled: true,
      fillColor: Colors.white,

      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: editPrimaryGreen,
          width: 2,
        ),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 2,
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // SAVE PROFILE
  // ------------------------------------------------------------

  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    // Small delay to show saving state.
    await Future.delayed(
      const Duration(milliseconds: 500),
    );

    if (!mounted) return;

    Navigator.pop(
      context,
      {
        "name": nameController.text.trim(),
        "email": emailController.text.trim(),
        "phone": phoneController.text.trim(),
        "city": cityController.text.trim(),
      },
    );
  }

  // ------------------------------------------------------------
  // CANCEL DIALOG
  // ------------------------------------------------------------

  void showCancelDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Discard Changes?",
            style: TextStyle(
              color: editDarkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),

          content: const Text(
            "Are you sure you want to discard your changes?",
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text(
                "Continue Editing",
                style: TextStyle(
                  color: editPrimaryGreen,
                ),
              ),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: editPrimaryGreen,
                foregroundColor: Colors.white,
              ),

              child: const Text(
                "Discard",
              ),
            ),
          ],
        );
      },
    );
  }

  // ------------------------------------------------------------
  // VALIDATE NAME
  // ------------------------------------------------------------

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter your name";
    }

    if (value.trim().length < 3) {
      return "Name must contain at least 3 characters";
    }

    return null;
  }

  // ------------------------------------------------------------
  // VALIDATE EMAIL
  // ------------------------------------------------------------

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter your email";
    }

    final emailRegex = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    );

    if (!emailRegex.hasMatch(value.trim())) {
      return "Please enter a valid email";
    }

    return null;
  }

  // ------------------------------------------------------------
  // VALIDATE PHONE
  // ------------------------------------------------------------

  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter your phone number";
    }

    final cleanedPhone = value.replaceAll(
      RegExp(r'\s+'),
      '',
    );

    if (cleanedPhone.length < 10) {
      return "Please enter a valid phone number";
    }

    return null;
  }

  // ------------------------------------------------------------
  // VALIDATE CITY
  // ------------------------------------------------------------

  String? validateCity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter your city";
    }

    return null;
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: editBackgroundColor,

      appBar: AppBar(
        backgroundColor: editBackgroundColor,
        elevation: 0,

        leading: IconButton(
          onPressed: () {
            showCancelDialog();
          },

          icon: const Icon(
            Icons.arrow_back,
            color: editDarkGreen,
          ),
        ),

        centerTitle: true,

        title: const Text(
          "Edit Profile",
          style: TextStyle(
            color: editDarkGreen,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: Form(
          key: _formKey,

          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              20,
              10,
              20,
              30,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ------------------------------------------------
                // PROFILE IMAGE
                // ------------------------------------------------

                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 105,
                        height: 105,

                        decoration: BoxDecoration(
                          color: editLightGreen,
                          shape: BoxShape.circle,

                          border: Border.all(
                            color: editPrimaryGreen,
                            width: 3,
                          ),
                        ),

                        child: const Icon(
                          Icons.person,
                          size: 58,
                          color: editPrimaryGreen,
                        ),
                      ),

                      Positioned(
                        right: 0,
                        bottom: 0,

                        child: Container(
                          width: 34,
                          height: 34,

                          decoration: BoxDecoration(
                            color: editPrimaryGreen,
                            shape: BoxShape.circle,

                            border: Border.all(
                              color: Colors.white,
                              width: 3,
                            ),
                          ),

                          child: const Icon(
                            Icons.camera_alt_outlined,
                            size: 17,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                const Center(
                  child: Text(
                    "Update your profile information",
                    style: TextStyle(
                      color: editGreyText,
                      fontSize: 13,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // ------------------------------------------------
                // PERSONAL INFORMATION TITLE
                // ------------------------------------------------

                const Text(
                  "Personal Information",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: editDarkGreen,
                  ),
                ),

                const SizedBox(height: 15),

                // ------------------------------------------------
                // NAME
                // ------------------------------------------------

                TextFormField(
                  controller: nameController,

                  keyboardType: TextInputType.name,

                  textCapitalization:
                      TextCapitalization.words,

                  validator: validateName,

                  decoration: inputDecoration(
                    label: "Full Name",
                    icon: Icons.person_outline,
                    hint: "Enter your full name",
                  ),
                ),

                const SizedBox(height: 16),

                // ------------------------------------------------
                // EMAIL
                // ------------------------------------------------

                TextFormField(
                  controller: emailController,

                  keyboardType:
                      TextInputType.emailAddress,

                  validator: validateEmail,

                  decoration: inputDecoration(
                    label: "Email Address",
                    icon: Icons.email_outlined,
                    hint: "Enter your email",
                  ),
                ),

                const SizedBox(height: 16),

                // ------------------------------------------------
                // PHONE
                // ------------------------------------------------

                TextFormField(
                  controller: phoneController,

                  keyboardType: TextInputType.phone,

                  validator: validatePhone,

                  decoration: inputDecoration(
                    label: "Phone Number",
                    icon: Icons.phone_outlined,
                    hint: "Enter your phone number",
                  ),
                ),

                const SizedBox(height: 16),

                // ------------------------------------------------
                // CITY
                // ------------------------------------------------

                TextFormField(
                  controller: cityController,

                  keyboardType: TextInputType.streetAddress,

                  textCapitalization:
                      TextCapitalization.words,

                  validator: validateCity,

                  decoration: inputDecoration(
                    label: "City",
                    icon: Icons.location_city_outlined,
                    hint: "Enter your city",
                  ),
                ),

                const SizedBox(height: 28),

                // ------------------------------------------------
                // ACCOUNT INFORMATION
                // ------------------------------------------------

                Container(
                  width: double.infinity,

                  padding: const EdgeInsets.all(16),

                  decoration: BoxDecoration(
                    color: editLightGreen,
                    borderRadius: BorderRadius.circular(16),
                  ),

                  child: const Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Icon(
                        Icons.info_outline,
                        color: editPrimaryGreen,
                      ),

                      SizedBox(width: 12),

                      Expanded(
                        child: Text(
                          "Keep your profile information updated so you can easily connect with property owners and find suitable rooms.",
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: editDarkGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // ------------------------------------------------
                // SAVE BUTTON
                // ------------------------------------------------

                SizedBox(
                  width: double.infinity,
                  height: 54,

                  child: ElevatedButton.icon(
                    onPressed:
                        isSaving ? null : saveProfile,

                    icon: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,

                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.check,
                            color: Colors.white,
                          ),

                    label: Text(
                      isSaving
                          ? "Saving..."
                          : "Save Changes",

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: editPrimaryGreen,
                      disabledBackgroundColor:
                          editPrimaryGreen.withOpacity(0.6),

                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(15),
                      ),

                      elevation: 2,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ------------------------------------------------
                // CANCEL BUTTON
                // ------------------------------------------------

                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: OutlinedButton(
                    onPressed: showCancelDialog,

                    style: OutlinedButton.styleFrom(
                      foregroundColor: editPrimaryGreen,

                      side: const BorderSide(
                        color: editPrimaryGreen,
                      ),

                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(15),
                      ),
                    ),

                    child: const Text(
                      "Cancel",
                      style: TextStyle(
                        color: editPrimaryGreen,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}