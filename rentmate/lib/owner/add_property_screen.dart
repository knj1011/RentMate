import 'package:flutter/material.dart';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {

  // ============================================================
  // RENTMATE GREEN + WHITE THEME
  // ============================================================

  final Color backgroundColor = const Color(0xFFF8FAF8);

  // Primary Green #2E7D32
  final Color primaryColor = const Color(0xFF2E7D32);

  // Dark Green / Charcoal
  final Color darkGreen = const Color(0xFF1B3A1F);

  // Light Green #E8F5E9
  final Color lightGreen = const Color(0xFFE8F5E9);

  // White Cards / Inputs
  final Color cardColor = Colors.white;

  // Secondary text
  final Color greyText = const Color(0xFF626862);


  // ============================================================
  // FORM CONTROLLERS
  // ============================================================

  final TextEditingController titleController =
      TextEditingController();

  final TextEditingController locationController =
      TextEditingController();

  final TextEditingController rentController =
      TextEditingController();

  final TextEditingController depositController =
      TextEditingController();

  final TextEditingController descriptionController =
      TextEditingController();


  // ============================================================
  // FORM STATE
  // ============================================================

  String selectedRoomType = "Single Room";

  String selectedFurnishing = "Furnished";

  double roomSizeSqFt = 120.0;

  bool acceptsStudents = true;

  bool acceptsWorkingProfessionals = true;

  bool termsAccepted = false;


  // ============================================================
  // FACILITIES
  // ============================================================

  final Map<String, bool> facilities = {
    'WiFi': true,
    'AC': false,
    'Attached Bath': false,
    '24*7 Water': true,
    'Study Table': false,
  };


  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    titleController.dispose();
    locationController.dispose();
    rentController.dispose();
    depositController.dispose();
    descriptionController.dispose();

    super.dispose();
  }


  // ============================================================
  // INPUT DECORATION
  // ============================================================

  InputDecoration _inputDecoration(
    String labelText,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: labelText,

      labelStyle: TextStyle(
        color: greyText,
        fontSize: 14,
      ),

      prefixIcon: Icon(
        icon,
        color: primaryColor,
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
          color: Colors.grey.shade200,
        ),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: primaryColor,
          width: 1.5,
        ),
      ),
    );
  }


  // ============================================================
  // SNACKBAR
  // ============================================================

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),

        backgroundColor: darkGreen,

        behavior: SnackBarBehavior.floating,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),

        margin: const EdgeInsets.all(16),

        duration: const Duration(seconds: 2),
      ),
    );
  }


  // ============================================================
  // SUBMIT PROPERTY
  // ============================================================

  void _submitProperty() {

    if (titleController.text.trim().isEmpty) {
      _showSnackBar(
        "Please enter a property title.",
      );
      return;
    }

    if (locationController.text.trim().isEmpty) {
      _showSnackBar(
        "Please enter a valid location.",
      );
      return;
    }

    if (rentController.text.trim().isEmpty) {
      _showSnackBar(
        "Please specify monthly rent.",
      );
      return;
    }

    if (!termsAccepted) {
      _showSnackBar(
        "Please confirm the property details.",
      );
      return;
    }


    // Selected facilities
    List<String> selectedFacilities =
        facilities.entries
            .where((entry) => entry.value)
            .map((entry) => entry.key)
            .toList();


    // Property data
    Map<String, dynamic> propertyPayload = {
      "title": titleController.text.trim(),
      "location": locationController.text.trim(),
      "rent": "₹${rentController.text.trim()}/Month",
      "deposit": "₹${depositController.text.trim()}",
      "roomType": selectedRoomType,
      "furnishing": selectedFurnishing,
      "roomSize": "${roomSizeSqFt.toInt()} sq.ft",
      "facilities": selectedFacilities,
      "description": descriptionController.text.trim(),
    };


    // ============================================================
    // CONFIRMATION DIALOG
    // ============================================================

    showDialog(
      context: context,

      builder: (BuildContext dialogContext) {

        return AlertDialog(
          backgroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),

          title: Row(
            children: [

              Container(
                padding: const EdgeInsets.all(9),

                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius:
                      BorderRadius.circular(10),
                ),

                child: Icon(
                  Icons.home_work_outlined,
                  color: primaryColor,
                ),
              ),

              const SizedBox(width: 12),

              Text(
                "Confirm Property",

                style: TextStyle(
                  color: darkGreen,
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                ),
              ),
            ],
          ),


          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              mainAxisSize: MainAxisSize.min,

              children: [

                const SizedBox(height: 10),

                _dialogInfo(
                  "Title",
                  propertyPayload['title'],
                ),

                _dialogInfo(
                  "Type",
                  "${propertyPayload['roomType']} (${propertyPayload['furnishing']})",
                ),

                _dialogInfo(
                  "Rent",
                  propertyPayload['rent'],
                ),

                _dialogInfo(
                  "Location",
                  propertyPayload['location'],
                ),

                _dialogInfo(
                  "Facilities",
                  selectedFacilities.join(', '),
                ),
              ],
            ),
          ),


          actionsPadding:
              const EdgeInsets.fromLTRB(
            16,
            0,
            16,
            16,
          ),


          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },

              child: Text(
                "Edit",

                style: TextStyle(
                  color: greyText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),


            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,

                foregroundColor: Colors.white,

                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),

                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                ),
              ),

              onPressed: () {

                Navigator.pop(dialogContext);

                _showSnackBar(
                  "Property Successfully Listed!",
                );

                titleController.clear();
                locationController.clear();
                rentController.clear();
                depositController.clear();
                descriptionController.clear();

                setState(() {
                  termsAccepted = false;
                });
              },

              child: const Text(
                "Confirm & Post",

                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }


  // ============================================================
  // DIALOG INFO
  // ============================================================

  Widget _dialogInfo(
    String title,
    String value,
  ) {

    return Padding(
      padding:
          const EdgeInsets.only(bottom: 10),

      child: RichText(
        text: TextSpan(
          children: [

            TextSpan(
              text: "$title: ",

              style: TextStyle(
                color: darkGreen,
                fontWeight: FontWeight.bold,
              ),
            ),

            TextSpan(
              text: value,

              style: TextStyle(
                color: greyText,
              ),
            ),
          ],
        ),
      ),
    );
  }


  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget _sectionTitle(
    String title,
    IconData icon,
  ) {

    return Row(
      children: [

        Container(
          padding: const EdgeInsets.all(7),

          decoration: BoxDecoration(
            color: lightGreen,

            borderRadius:
                BorderRadius.circular(9),
          ),

          child: Icon(
            icon,

            size: 19,

            color: primaryColor,
          ),
        ),

        const SizedBox(width: 10),

        Text(
          title,

          style: TextStyle(
            fontSize: 18,

            fontWeight: FontWeight.bold,

            color: darkGreen,
          ),
        ),
      ],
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
        elevation: 0,

        backgroundColor: Colors.white,

        surfaceTintColor:
            Colors.transparent,

        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,

            color: darkGreen,

            size: 20,
          ),

          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: Text(
          "Add New Room",

          style: TextStyle(
            color: darkGreen,

            fontWeight: FontWeight.bold,

            fontSize: 21,
          ),
        ),

        actions: [

          IconButton(
            icon: Icon(
              Icons.notifications_none_rounded,

              color: darkGreen,
            ),

            onPressed: () {},
          ),
        ],
      ),


      // ========================================================
      // BODY
      // ========================================================

      body: SafeArea(

        child: SingleChildScrollView(

          padding: const EdgeInsets.all(16),

          child: Center(

            child: ConstrainedBox(

              constraints:
                  const BoxConstraints(
                maxWidth: 650,
              ),

              child: Column(

                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  // ==================================================
                  // INTRO CARD
                  // ==================================================

                  Container(
                    width: double.infinity,

                    padding:
                        const EdgeInsets.all(18),

                    decoration: BoxDecoration(

                      gradient: LinearGradient(

                        colors: [
                          primaryColor,
                          const Color(0xFF43A047),
                        ],

                        begin:
                            Alignment.topLeft,

                        end:
                            Alignment.bottomRight,
                      ),

                      borderRadius:
                          BorderRadius.circular(20),

                      boxShadow: [

                        BoxShadow(
                          color:
                              primaryColor
                                  .withOpacity(0.20),

                          blurRadius: 15,

                          offset:
                              const Offset(0, 7),
                        ),
                      ],
                    ),

                    child: Row(
                      children: [

                        Container(

                          padding:
                              const EdgeInsets.all(12),

                          decoration:
                              BoxDecoration(

                            color: Colors.white
                                .withOpacity(0.18),

                            borderRadius:
                                BorderRadius
                                    .circular(14),
                          ),

                          child: const Icon(
                            Icons
                                .home_work_outlined,

                            size: 34,

                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(width: 14),

                        Expanded(

                          child: Column(

                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [

                              const Text(
                                "List Your Property",

                                style: TextStyle(
                                  color:
                                      Colors.white,

                                  fontSize: 18,

                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                "Add your room details and find the right tenant through RentMate.",

                                style: TextStyle(
                                  color: Colors.white
                                      .withOpacity(0.9),

                                  fontSize: 13,

                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),


                  const SizedBox(height: 25),


                  // ==================================================
                  // ROOM DETAILS
                  // ==================================================

                  _sectionTitle(
                    "Room Details",
                    Icons.home_outlined,
                  ),

                  const SizedBox(height: 12),


                  TextField(
                    controller:
                        titleController,

                    decoration:
                        _inputDecoration(
                      "Title (e.g. Furnished Single Room)",
                      Icons.title,
                    ),
                  ),


                  const SizedBox(height: 12),


                  TextField(
                    controller:
                        locationController,

                    decoration:
                        _inputDecoration(
                      "Location (e.g. Mavdi, Rajkot)",
                      Icons.location_on_outlined,
                    ),
                  ),


                  const SizedBox(height: 12),


                  // ==================================================
                  // RENT + DEPOSIT
                  // ==================================================

                  Row(
                    children: [

                      Expanded(

                        child: TextField(
                          controller:
                              rentController,

                          keyboardType:
                              TextInputType.number,

                          decoration:
                              _inputDecoration(
                            "Rent (₹/Month)",
                            Icons.currency_rupee,
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(

                        child: TextField(
                          controller:
                              depositController,

                          keyboardType:
                              TextInputType.number,

                          decoration:
                              _inputDecoration(
                            "Deposit (₹)",
                            Icons
                                .account_balance_wallet_outlined,
                          ),
                        ),
                      ),
                    ],
                  ),


                  const SizedBox(height: 12),


                  // ==================================================
                  // ROOM TYPE
                  // ==================================================

                  DropdownButtonFormField<String>(
                    value:
                        selectedRoomType,

                    decoration:
                        _inputDecoration(
                      "Room Type",
                      Icons.meeting_room_outlined,
                    ),

                    dropdownColor:
                        Colors.white,

                    items: const [

                      DropdownMenuItem(
                        value:
                            "Single Room",

                        child:
                            Text("Single Room"),
                      ),

                      DropdownMenuItem(
                        value:
                            "Shared Flat",

                        child:
                            Text("Shared Flat"),
                      ),

                      DropdownMenuItem(
                        value:
                            "Full Apartment",

                        child:
                            Text("Full Apartment"),
                      ),
                    ],

                    onChanged: (value) {

                      if (value != null) {

                        setState(() {

                          selectedRoomType =
                              value;
                        });
                      }
                    },
                  ),


                  const SizedBox(height: 25),


                  // ==================================================
                  // SPECIFICATIONS
                  // ==================================================

                  _sectionTitle(
                    "Specifications",
                    Icons.tune_rounded,
                  ),

                  const SizedBox(height: 12),


                  // ROOM SIZE

                  Container(

                    padding:
                        const EdgeInsets.all(16),

                    decoration:
                        BoxDecoration(

                      color: cardColor,

                      borderRadius:
                          BorderRadius.circular(16),

                      border: Border.all(
                        color:
                            Colors.grey.shade200,
                      ),
                    ),

                    child: Column(
                      children: [

                        Row(

                          mainAxisAlignment:
                              MainAxisAlignment
                                  .spaceBetween,

                          children: [

                            Text(
                              "Room Size",

                              style: TextStyle(
                                fontWeight:
                                    FontWeight.w600,

                                color:
                                    darkGreen,
                              ),
                            ),


                            Container(

                              padding:
                                  const EdgeInsets
                                      .symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),

                              decoration:
                                  BoxDecoration(

                                color:
                                    lightGreen,

                                borderRadius:
                                    BorderRadius
                                        .circular(8),
                              ),

                              child: Text(

                                "${roomSizeSqFt.toInt()} sq.ft",

                                style: TextStyle(
                                  fontWeight:
                                      FontWeight.bold,

                                  color:
                                      primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),


                        Slider(

                          value:
                              roomSizeSqFt,

                          min: 50,

                          max: 500,

                          divisions: 45,

                          activeColor:
                              primaryColor,

                          inactiveColor:
                              lightGreen,

                          onChanged: (value) {

                            setState(() {

                              roomSizeSqFt =
                                  value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),


                  const SizedBox(height: 12),


                  // ==================================================
                  // FURNISHING
                  // ==================================================

                  Container(

                    decoration:
                        BoxDecoration(

                      color:
                          cardColor,

                      borderRadius:
                          BorderRadius.circular(16),

                      border: Border.all(
                        color:
                            Colors.grey.shade200,
                      ),
                    ),

                    child: Column(
                      children: [

                        Padding(

                          padding:
                              const EdgeInsets
                                  .fromLTRB(
                            16,
                            14,
                            16,
                            4,
                          ),

                          child: Row(
                            children: [

                              Icon(
                                Icons.chair_outlined,

                                color:
                                    primaryColor,
                              ),

                              const SizedBox(
                                width: 8,
                              ),

                              Text(
                                "Furnishing Status",

                                style: TextStyle(
                                  fontWeight:
                                      FontWeight.w600,

                                  color:
                                      darkGreen,
                                ),
                              ),
                            ],
                          ),
                        ),


                        RadioListTile<String>(

                          title:
                              const Text(
                            "Furnished",
                          ),

                          value:
                              "Furnished",

                          groupValue:
                              selectedFurnishing,

                          activeColor:
                              primaryColor,

                          onChanged: (value) {

                            setState(() {

                              selectedFurnishing =
                                  value!;
                            });
                          },
                        ),


                        RadioListTile<String>(

                          title:
                              const Text(
                            "Semi-Furnished",
                          ),

                          value:
                              "Semi-Furnished",

                          groupValue:
                              selectedFurnishing,

                          activeColor:
                              primaryColor,

                          onChanged: (value) {

                            setState(() {

                              selectedFurnishing =
                                  value!;
                            });
                          },
                        ),
                      ],
                    ),
                  ),


                  const SizedBox(height: 25),


                  // ==================================================
                  // FACILITIES
                  // ==================================================

                  _sectionTitle(
                    "Facilities",

                    Icons
                        .miscellaneous_services_outlined,
                  ),

                  const SizedBox(height: 12),


                  Container(

                    width: double.infinity,

                    padding:
                        const EdgeInsets.all(14),

                    decoration:
                        BoxDecoration(

                      color:
                          cardColor,

                      borderRadius:
                          BorderRadius.circular(16),

                      border: Border.all(
                        color:
                            Colors.grey.shade200,
                      ),
                    ),

                    child: Wrap(

                      spacing: 8,

                      runSpacing: 8,

                      children:
                          facilities.keys.map(
                        (facility) {

                          final isSelected =
                              facilities[
                                      facility] ??
                                  false;

                          return FilterChip(

                            label:
                                Text(facility),

                            selected:
                                isSelected,

                            selectedColor:
                                lightGreen,

                            backgroundColor:
                                Colors.grey
                                    .shade100,

                            checkmarkColor:
                                primaryColor,

                            labelStyle:
                                TextStyle(

                              color:
                                  isSelected
                                      ? primaryColor
                                      : greyText,

                              fontWeight:
                                  isSelected
                                      ? FontWeight
                                          .w600
                                      : FontWeight
                                          .normal,
                            ),

                            side:
                                BorderSide(

                              color:
                                  isSelected
                                      ? primaryColor
                                      : Colors
                                          .grey
                                          .shade300,
                            ),

                            onSelected:
                                (selected) {

                              setState(() {

                                facilities[
                                        facility] =
                                    selected;
                              });
                            },
                          );
                        },
                      ).toList(),
                    ),
                  ),


                  const SizedBox(height: 25),


                  // ==================================================
                  // DESCRIPTION
                  // ==================================================

                  _sectionTitle(
                    "About Room & Rules",

                    Icons
                        .description_outlined,
                  ),

                  const SizedBox(height: 12),


                  TextField(

                    controller:
                        descriptionController,

                    maxLines: 4,

                    decoration:
                        _inputDecoration(
                      "Description (e.g. Near Bhakti Nagar...)",
                      Icons.description_outlined,
                    ),
                  ),


                  const SizedBox(height: 12),


                  // ==================================================
                  // CONFIRMATION
                  // ==================================================

                  Container(

                    decoration:
                        BoxDecoration(

                      color:
                          lightGreen,

                      borderRadius:
                          BorderRadius.circular(14),
                    ),

                    child:
                        CheckboxListTile(

                      value:
                          termsAccepted,

                      activeColor:
                          primaryColor,

                      contentPadding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 8,
                      ),

                      title: Text(

                        "I confirm that the room details and rules are accurate.",

                        style: TextStyle(

                          fontSize: 13,

                          color:
                              darkGreen,

                          height: 1.3,
                        ),
                      ),

                      controlAffinity:
                          ListTileControlAffinity
                              .leading,

                      onChanged: (value) {

                        setState(() {

                          termsAccepted =
                              value ?? false;
                        });
                      },
                    ),
                  ),


                  const SizedBox(height: 22),


                  // ==================================================
                  // POST PROPERTY BUTTON
                  // ==================================================

                  SizedBox(

                    width:
                        double.infinity,

                    height: 56,

                    child:
                        ElevatedButton.icon(

                      onPressed:
                          _submitProperty,

                      icon: const Icon(

                        Icons
                            .add_home_outlined,

                        color:
                            Colors.white,
                      ),

                      label: const Text(

                        "Post Property",

                        style: TextStyle(

                          fontSize: 17,

                          fontWeight:
                              FontWeight.bold,

                          color:
                              Colors.white,
                        ),
                      ),

                      style:
                          ElevatedButton.styleFrom(

                        backgroundColor:
                            primaryColor,

                        foregroundColor:
                            Colors.white,

                        elevation: 3,

                        shadowColor:
                            primaryColor
                                .withOpacity(0.3),

                        shape:
                            RoundedRectangleBorder(

                          borderRadius:
                              BorderRadius.circular(
                            16,
                          ),
                        ),
                      ),
                    ),
                  ),


                  const SizedBox(height: 25),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
