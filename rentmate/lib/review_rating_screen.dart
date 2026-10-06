import 'package:flutter/material.dart';

class ReviewRatingScreen extends StatefulWidget {
  const ReviewRatingScreen({super.key});

  @override
  State<ReviewRatingScreen> createState() =>
      _ReviewRatingScreenState();
}

class _ReviewRatingScreenState
    extends State<ReviewRatingScreen>
    with SingleTickerProviderStateMixin {
  // ============================================================
  // COLORS
  // ============================================================

  final Color backgroundColor =
      const Color(0xFFF8FAF8);

  final Color primaryGreen =
      const Color(0xFF2E7D32);

  final Color darkGreen =
      const Color(0xFF1B3A1F);

  final Color lightGreen =
      const Color(0xFFE8F5E9);

  final Color greyText =
      const Color(0xFF626862);

  // ============================================================
  // CONTROLLERS
  // ============================================================

  final TextEditingController reviewController =
      TextEditingController();

  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController emailController =
      TextEditingController();

  // ============================================================
  // VARIABLES / DATA TYPES
  // ============================================================

  int selectedRating = 0;

  double experienceRating = 5;

  bool recommendRentMate = true;

  bool allowContact = false;

  bool showReviewForm = false;

  bool showFaq = false;

  int expandedIndex = -1;

  DateTime selectedDate = DateTime.now();

  String selectedCategory = "Room";

  String selectedExperience = "Very Good";

  String selectedProperty =
      "Sunrise Residency";

  // ============================================================
  // DATA COLLECTIONS
  // ============================================================

  final List<String> propertyTypes = [
    "Room",
    "PG",
    "Flat",
    "Apartment",
  ];

  final List<String> experienceOptions = [
    "Excellent",
    "Very Good",
    "Good",
    "Average",
    "Poor",
  ];

  final List<Map<String, dynamic>> reviews = [
    {
      "name": "Rahul Patel",
      "rating": 5,
      "review":
          "Very easy to find a good room. The property details were clear and helpful.",
      "date": "20 Sep 2026",
      "property": "Green View PG",
    },
    {
      "name": "Priya Shah",
      "rating": 4,
      "review":
          "Good experience with RentMate. The booking process was simple.",
      "date": "18 Sep 2026",
      "property": "Sunrise Residency",
    },
    {
      "name": "Amit Joshi",
      "rating": 5,
      "review":
          "I found a suitable flat quickly. The application is very useful.",
      "date": "15 Sep 2026",
      "property": "Royal Heights",
    },
  ];

  // ============================================================
  // ANIMATION
  // ============================================================

  late AnimationController animationController;

  late Animation<double> fadeAnimation;

  late Animation<double> scaleAnimation;

  @override
  void initState() {
    super.initState();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    fadeAnimation = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeIn,
    );

    scaleAnimation = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: animationController,
        curve: Curves.easeOutBack,
      ),
    );

    animationController.forward();
  }

  @override
  void dispose() {
    animationController.dispose();
    reviewController.dispose();
    nameController.dispose();
    emailController.dispose();

    super.dispose();
  }

  // ============================================================
  // USER DEFINED FUNCTION
  // ============================================================

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: darkGreen,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ============================================================
  // CALCULATE AVERAGE RATING
  // ============================================================

  double calculateAverageRating() {
    if (reviews.isEmpty) {
      return 0;
    }

    int total = reviews.fold(
      0,
      (sum, review) =>
          sum + (review["rating"] as int),
    );

    return total / reviews.length;
  }

  // ============================================================
  // DATE PICKER
  // ============================================================

  Future<void> selectDate() async {
    final DateTime? pickedDate =
        await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  // ============================================================
  // REVIEW SUBMISSION
  // ============================================================

  void submitReview() {
    if (nameController.text.trim().isEmpty) {
      showMessage("Please enter your name");
      return;
    }

    if (emailController.text.trim().isEmpty) {
      showMessage("Please enter your email");
      return;
    }

    if (selectedRating == 0) {
      showMessage("Please select a star rating");
      return;
    }

    if (reviewController.text.trim().isEmpty) {
      showMessage("Please write your review");
      return;
    }

    setState(() {
      reviews.insert(
        0,
        {
          "name": nameController.text.trim(),
          "rating": selectedRating,
          "review":
              reviewController.text.trim(),
          "date":
              "${selectedDate.day} ${_monthName(selectedDate.month)} ${selectedDate.year}",
          "property": selectedProperty,
        },
      );

      nameController.clear();
      emailController.clear();
      reviewController.clear();

      selectedRating = 0;
      experienceRating = 5;
      showReviewForm = false;
    });

    showSuccessDialog();
  }

  // ============================================================
  // STRING OPERATION
  // ============================================================

  String _monthName(int month) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];

    return months[month - 1];
  }

  // ============================================================
  // SUCCESS ALERT DIALOG
  // ============================================================

  void showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Row(
            children: [
              CircleAvatar(
                backgroundColor: lightGreen,
                child: Icon(
                  Icons.check,
                  color: primaryGreen,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  "Thank You!",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            "Your review has been submitted successfully. Your feedback helps us improve RentMate.",
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text("Done"),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // BOTTOM SHEET
  // ============================================================

  void showRatingBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 45,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius:
                      BorderRadius.circular(10),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "Rate Your Experience",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              Text(
                "${experienceRating.toInt()} / 10",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen,
                ),
              ),

              Slider(
                value: experienceRating,
                min: 1,
                max: 10,
                divisions: 9,
                activeColor: primaryGreen,
                label:
                    experienceRating.toInt().toString(),
                onChanged: (value) {
                  setState(() {
                    experienceRating = value;
                  });
                },
              ),

              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  showMessage(
                    "Experience rating saved",
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  foregroundColor: Colors.white,
                  minimumSize:
                      const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(14),
                  ),
                ),
                child:
                    const Text("Save Rating"),
              ),

              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // FAQ DATA
  // ============================================================

  final List<Map<String, String>> faqList = [
    {
      "question":
          "Can I edit my review later?",
      "answer":
          "Currently, reviews can be updated through the support team.",
    },
    {
      "question":
          "Can I review a property?",
      "answer":
          "Yes. You can select the property you visited while submitting your review.",
    },
    {
      "question":
          "How does the rating work?",
      "answer":
          "You can give a rating from 1 to 5 stars based on your RentMate experience.",
    },
  ];

  // ============================================================
  // FAQ EXPANSION PANEL
  // ============================================================

  Widget buildFAQ() {
    return ExpansionPanelList(
      elevation: 0,
      expandedHeaderPadding: EdgeInsets.zero,
      expansionCallback: (index, isExpanded) {
        setState(() {
          expandedIndex =
              isExpanded ? -1 : index;
        });
      },
      children: List.generate(
        faqList.length,
        (index) {
          final faq = faqList[index];

          return ExpansionPanel(
            backgroundColor: Colors.white,
            isExpanded:
                expandedIndex == index,
            canTapOnHeader: true,
            headerBuilder: (context, isExpanded) {
              return ListTile(
                title: Text(
                  faq["question"]!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            },
            body: Padding(
              padding: const EdgeInsets.fromLTRB(
                16,
                0,
                16,
                18,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  faq["answer"]!,
                  style: TextStyle(
                    color: greyText,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // STAR WIDGET
  // ============================================================

  Widget buildStars(int rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (index) {
          return Icon(
            index < rating
                ? Icons.star
                : Icons.star_border,
            size: 19,
            color: Colors.orange,
          );
        },
      ),
    );
  }

  // ============================================================
  // REVIEW CARD
  // ============================================================

  Widget reviewCard(
      Map<String, dynamic> review) {
    final int rating =
        review["rating"] as int;

    return Container(
      margin: const EdgeInsets.only(
        bottom: 14,
      ),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: lightGreen,
            child: Text(
              review["name"]
                  .toString()
                  .substring(0, 1)
                  .toUpperCase(),
              style: TextStyle(
                color: primaryGreen,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        review["name"],
                        style:
                            const TextStyle(
                          fontWeight:
                              FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Text(
                      review["date"],
                      style: TextStyle(
                        fontSize: 11,
                        color: greyText,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 5),

                buildStars(rating),

                const SizedBox(height: 7),

                Text(
                  review["property"],
                  style: TextStyle(
                    color: primaryGreen,
                    fontWeight:
                        FontWeight.w600,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  review["review"],
                  style: TextStyle(
                    color: greyText,
                    height: 1.4,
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
  // REVIEW FORM
  // ============================================================

  Widget buildReviewForm() {
    return AnimatedContainer(
      duration:
          const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(22),
        border: Border.all(
          color: lightGreen,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            "Share Your Experience",
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            "Your feedback helps other users and improves RentMate.",
            style: TextStyle(
              color: greyText,
            ),
          ),

          const SizedBox(height: 20),

          // NAME
          TextField(
            controller: nameController,
            textInputAction:
                TextInputAction.next,
            decoration: InputDecoration(
              labelText: "Your Name",
              prefixIcon:
                  const Icon(Icons.person_outline),
              filled: true,
              fillColor: backgroundColor,
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 14),

          // EMAIL
          TextField(
            controller: emailController,
            keyboardType:
                TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: "Email Address",
              prefixIcon:
                  const Icon(Icons.email_outlined),
              filled: true,
              fillColor: backgroundColor,
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 14),

          // PROPERTY DROPDOWN
          DropdownButtonFormField<String>(
            value: selectedProperty,
            decoration: InputDecoration(
              labelText: "Property",
              prefixIcon:
                  const Icon(Icons.home_work_outlined),
              filled: true,
              fillColor: backgroundColor,
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            items: [
              "Sunrise Residency",
              "Green View PG",
              "Royal Heights",
              "City Homes",
            ].map(
              (property) {
                return DropdownMenuItem(
                  value: property,
                  child: Text(property),
                );
              },
            ).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  selectedProperty = value;
                });
              }
            },
          ),

          const SizedBox(height: 18),

          // CATEGORY
          DropdownButtonFormField<String>(
            value: selectedCategory,
            decoration: InputDecoration(
              labelText: "Property Type",
              prefixIcon:
                  const Icon(Icons.apartment_outlined),
              filled: true,
              fillColor: backgroundColor,
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            items: propertyTypes.map(
              (type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type),
                );
              },
            ).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  selectedCategory = value;
                });
              }
            },
          ),

          const SizedBox(height: 20),

          // STAR RATING
          const Text(
            "Your Rating",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 8),

          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children:
                  List.generate(
                5,
                (index) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedRating =
                            index + 1;
                      });
                    },
                    child: AnimatedScale(
                      scale:
                          selectedRating ==
                                  index + 1
                              ? 1.2
                              : 1.0,
                      duration:
                          const Duration(
                        milliseconds: 200,
                      ),
                      child: Padding(
                        padding:
                            const EdgeInsets
                                .symmetric(
                          horizontal: 3,
                        ),
                        child: Icon(
                          index <
                                  selectedRating
                              ? Icons.star
                              : Icons.star_border,
                          size: 40,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 18),

          // EXPERIENCE RADIO
          const Text(
            "How was your experience?",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          Column(
            children:
                experienceOptions.map(
              (option) {
                return RadioListTile<String>(
                  title: Text(option),
                  value: option,
                  groupValue:
                      selectedExperience,
                  activeColor: primaryGreen,
                  contentPadding:
                      EdgeInsets.zero,
                  onChanged: (value) {
                    setState(() {
                      selectedExperience =
                          value!;
                    });
                  },
                );
              },
            ).toList(),
          ),

          const SizedBox(height: 10),

          // DATE
          InkWell(
            onTap: selectDate,
            borderRadius:
                BorderRadius.circular(14),
            child: Container(
              padding:
                  const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius:
                    BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    color: primaryGreen,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Visit Date: "
                      "${selectedDate.day}/"
                      "${selectedDate.month}/"
                      "${selectedDate.year}",
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 15,
                    color: greyText,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          // REVIEW
          TextField(
            controller: reviewController,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: "Write your review",
              hintText:
                  "Tell us about your experience...",
              alignLabelWithHint: true,
              filled: true,
              fillColor: backgroundColor,
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 10),

          // SLIDER
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: experienceRating,
                  min: 1,
                  max: 10,
                  divisions: 9,
                  activeColor: primaryGreen,
                  label:
                      experienceRating
                          .toInt()
                          .toString(),
                  onChanged: (value) {
                    setState(() {
                      experienceRating =
                          value;
                    });
                  },
                ),
              ),
              Text(
                "${experienceRating.toInt()}/10",
                style: TextStyle(
                  color: primaryGreen,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ],
          ),

          // CHECKBOX
          CheckboxListTile(
            contentPadding:
                EdgeInsets.zero,
            value: recommendRentMate,
            activeColor: primaryGreen,
            title: const Text(
              "I would recommend RentMate",
            ),
            onChanged: (value) {
              setState(() {
                recommendRentMate =
                    value ?? false;
              });
            },
          ),

          CheckboxListTile(
            contentPadding:
                EdgeInsets.zero,
            value: allowContact,
            activeColor: primaryGreen,
            title: const Text(
              "Allow RentMate to contact me",
            ),
            onChanged: (value) {
              setState(() {
                allowContact =
                    value ?? false;
              });
            },
          ),

          const SizedBox(height: 10),

          // SUBMIT
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: submitReview,
              icon: const Icon(
                Icons.send_outlined,
              ),
              label: const Text(
                "Submit Review",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    primaryGreen,
                foregroundColor:
                    Colors.white,
                elevation: 0,
                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // RATING SUMMARY
  // ============================================================

  Widget buildRatingSummary() {
    final double average =
        calculateAverageRating();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primaryGreen,
            darkGreen,
          ],
        ),
        borderRadius:
            BorderRadius.circular(22),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 430) {
            return Column(
              children: [
                ratingNumber(average),
                const SizedBox(height: 20),
                ratingBars(),
              ],
            );
          }

          return Row(
            children: [
              Expanded(
                flex: 2,
                child: ratingNumber(average),
              ),
              Expanded(
                flex: 3,
                child: ratingBars(),
              ),
            ],
          );
        },
      ),
    );
  }

  // ============================================================
  // RATING NUMBER
  // ============================================================

  Widget ratingNumber(double average) {
    return Column(
      children: [
        Text(
          average.toStringAsFixed(1),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 45,
            fontWeight: FontWeight.bold,
          ),
        ),

        Row(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: List.generate(
            5,
            (index) {
              return const Icon(
                Icons.star,
                color: Colors.orange,
                size: 20,
              );
            },
          ),
        ),

        const SizedBox(height: 5),

        Text(
          "${reviews.length} Reviews",
          style: const TextStyle(
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // RATING BARS
  // ============================================================

  Widget ratingBars() {
    return Column(
      children: List.generate(
        5,
        (index) {
          final int star = 5 - index;

          final int count =
              reviews.where(
            (review) =>
                review["rating"] == star,
          ).length;

          final double percentage =
              reviews.isEmpty
                  ? 0
                  : count / reviews.length;

          return Padding(
            padding:
                const EdgeInsets.symmetric(
              vertical: 4,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 25,
                  child: Text(
                    "$star",
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ),

                const Icon(
                  Icons.star,
                  color: Colors.orange,
                  size: 16,
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: ClipRRect(
                    borderRadius:
                        BorderRadius.circular(
                      10,
                    ),
                    child:
                        LinearProgressIndicator(
                      value: percentage,
                      minHeight: 7,
                      backgroundColor:
                          Colors.white24,
                      valueColor:
                          const AlwaysStoppedAnimation<
                              Color>(
                        Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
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
        centerTitle: true,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: Text(
          "Reviews & Ratings",
          style: TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: FadeTransition(
        opacity: fadeAnimation,
        child: CustomScrollView(
          slivers: [
            // ==================================================
            // HERO SECTION
            // ==================================================

            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.all(20),
                child: ScaleTransition(
                  scale: scaleAnimation,
                  child: Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: lightGreen,
                      borderRadius:
                          BorderRadius.circular(
                        25,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 55,
                                  height: 55,
                                  decoration:
                                      BoxDecoration(
                                    color:
                                        Colors.white,
                                    shape:
                                        BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.rate_review_outlined,
                                    color:
                                        primaryGreen,
                                    size: 30,
                                  ),
                                ),

                                const SizedBox(
                                  width: 14,
                                ),

                                Expanded(
                                  child: Text(
                                    "Your Voice Matters",
                                    style:
                                        TextStyle(
                                      color:
                                          darkGreen,
                                      fontSize: 23,
                                      fontWeight:
                                          FontWeight
                                              .bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(
                              height: 15,
                            ),

                            Text(
                              "Share your experience with RentMate and help other users find their perfect place.",
                              style: TextStyle(
                                color: greyText,
                                height: 1.5,
                              ),
                            ),

                            const SizedBox(
                              height: 18,
                            ),

                            SizedBox(
                              height: 48,
                              child:
                                  ElevatedButton.icon(
                                onPressed: () {
                                  setState(() {
                                    showReviewForm =
                                        !showReviewForm;
                                  });
                                },
                                icon: Icon(
                                  showReviewForm
                                      ? Icons.close
                                      : Icons
                                          .edit_outlined,
                                ),
                                label: Text(
                                  showReviewForm
                                      ? "Close Form"
                                      : "Write a Review",
                                ),
                                style:
                                    ElevatedButton
                                        .styleFrom(
                                  backgroundColor:
                                      primaryGreen,
                                  foregroundColor:
                                      Colors.white,
                                  shape:
                                      RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius
                                            .circular(
                                      13,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ==================================================
            // REVIEW FORM
            // ==================================================

            if (showReviewForm)
              SliverToBoxAdapter(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 20,
                  ),
                  child: buildReviewForm(),
                ),
              ),

            // ==================================================
            // RATING SUMMARY
            // ==================================================

            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.all(20),
                child: buildRatingSummary(),
              ),
            ),

            // ==================================================
            // QUICK ACTION
            // ==================================================

            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 20,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed:
                            showRatingBottomSheet,
                        icon: Icon(
                          Icons.tune,
                          color: primaryGreen,
                        ),
                        label: const Text(
                          "Quick Rating",
                        ),
                        style:
                            OutlinedButton.styleFrom(
                          foregroundColor:
                              primaryGreen,
                          side: BorderSide(
                            color: primaryGreen,
                          ),
                          padding:
                              const EdgeInsets
                                  .symmetric(
                            vertical: 14,
                          ),
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(
                              13,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            showFaq = !showFaq;
                          });
                        },
                        icon: const Icon(
                          Icons.help_outline,
                        ),
                        label: const Text(
                          "FAQ",
                        ),
                        style:
                            ElevatedButton.styleFrom(
                          backgroundColor:
                              darkGreen,
                          foregroundColor:
                              Colors.white,
                          padding:
                              const EdgeInsets
                                  .symmetric(
                            vertical: 14,
                          ),
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(
                              13,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ==================================================
            // FAQ
            // ==================================================

            if (showFaq)
              SliverToBoxAdapter(
                child: Padding(
                  padding:
                      const EdgeInsets.all(20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(
                        18,
                      ),
                    ),
                    child: buildFAQ(),
                  ),
                ),
              ),

            // ==================================================
            // REVIEWS TITLE
            // ==================================================

            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.fromLTRB(
                  20,
                  10,
                  20,
                  15,
                ),
                child: Row(
                  children: [
                    Text(
                      "User Reviews",
                      style: TextStyle(
                        color: darkGreen,
                        fontSize: 21,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const Spacer(),

                    Text(
                      "${reviews.length} reviews",
                      style: TextStyle(
                        color: greyText,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ==================================================
            // REVIEW LIST
            // ==================================================

            SliverPadding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 20,
              ),
              sliver: SliverList(
                delegate:
                    SliverChildBuilderDelegate(
                  (context, index) {
                    return reviewCard(
                      reviews[index],
                    );
                  },
                  childCount: reviews.length,
                ),
              ),
            ),

            // ==================================================
            // FOOTER
            // ==================================================

            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.all(25),
                child: Column(
                  children: [
                    Icon(
                      Icons.favorite_outline,
                      color: primaryGreen,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Thank you for choosing RentMate",
                      style: TextStyle(
                        color: darkGreen,
                        fontWeight:
                            FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "Find your perfect place with confidence.",
                      style: TextStyle(
                        color: greyText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // ========================================================
      // FLOATING ACTION BUTTON
      // ========================================================

      floatingActionButton:
          FloatingActionButton(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        onPressed: () {
          setState(() {
            showReviewForm = true;
          });
        },
        child: const Icon(
          Icons.rate_review_outlined,
        ),
      ),
    );
  }
}
