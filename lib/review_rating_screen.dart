import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/review_service.dart';

class ReviewRatingScreen extends StatefulWidget {
  const ReviewRatingScreen({super.key});

  @override
  State<ReviewRatingScreen> createState() => _ReviewRatingScreenState();
}

class _ReviewRatingScreenState extends State<ReviewRatingScreen> {
  final _formKey = GlobalKey<FormState>();

  final ReviewService reviewService = ReviewService();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController reviewController = TextEditingController();

  List<Map<String, dynamic>> reviews = [];

  StreamSubscription<List<Map<String, dynamic>>>? reviewSubscription;

  bool isLoading = true;
  bool isSubmitting = false;

  int selectedRating = 0;
  int experienceRating = 8;

  String selectedCategory = 'Room';
  String selectedExperience = 'Excellent';

  bool recommendRentMate = true;
  bool allowContact = false;

  DateTime selectedDate = DateTime.now();

  final Color primaryGreen = const Color(0xFF638B3D);
  final Color darkGreen = const Color(0xFF1B3A1F);
  final Color backgroundColor = const Color(0xFFF7F5E9);

  @override
  void initState() {
    super.initState();
    loadUserDetails();
    listenToReviews();
  }

  Future<void> loadUserDetails() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    emailController.text = user.email ?? '';

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final userData = userDoc.data();

      if (!mounted) return;

      nameController.text =
          (userData?['fullName'] ?? userData?['name'] ?? user.displayName ?? '')
              .toString();

      if (emailController.text.isEmpty) {
        emailController.text = (userData?['email'] ?? '').toString();
      }
    } catch (e) {
      debugPrint('User details error: $e');
    }
  }

  void listenToReviews() {
    reviewSubscription = reviewService.getReviews().listen(
      (data) {
        if (!mounted) return;

        setState(() {
          reviews = data;
          isLoading = false;
        });
      },
      onError: (error) {
        debugPrint('Review loading error: $error');

        if (!mounted) return;

        setState(() {
          isLoading = false;
        });

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Reviews load failed: $error')));
      },
    );
  }

  @override
  void dispose() {
    reviewSubscription?.cancel();
    nameController.dispose();
    emailController.dispose();
    reviewController.dispose();
    super.dispose();
  }

  int getRating(dynamic value) {
    final rating = int.tryParse(value.toString()) ?? 0;
    return rating.clamp(0, 5).toInt();
  }

  double get averageRating {
    if (reviews.isEmpty) return 0;

    double total = 0;

    for (final review in reviews) {
      total += getRating(review['rating']);
    }

    return total / reviews.length;
  }

  int getRatingCount(int rating) {
    return reviews
        .where((review) => getRating(review['rating']) == rating)
        .length;
  }

  DateTime getReviewDate(Map<String, dynamic> review) {
    final createdAt = review['createdAt'];

    if (createdAt is Timestamp) {
      return createdAt.toDate();
    }

    if (createdAt is DateTime) {
      return createdAt;
    }

    final date = review['date'];

    if (date != null) {
      final parsedDate = DateTime.tryParse(date.toString());

      if (parsedDate != null) {
        return parsedDate;
      }
    }

    return DateTime(2000);
  }

  String formatDate(dynamic value) {
    DateTime date;

    if (value is Timestamp) {
      date = value.toDate();
    } else if (value is DateTime) {
      date = value;
    } else {
      date = DateTime.tryParse(value?.toString() ?? '') ?? DateTime(2000);
    }

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> submitReview() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your rating')),
      );
      return;
    }

    if (FirebaseAuth.instance.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login before submitting a review'),
        ),
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      await reviewService.addReview(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        rating: selectedRating,
        review: reviewController.text.trim(),
        property: selectedCategory,
        category: selectedCategory,
        experience: selectedExperience,
        experienceRating: experienceRating,
        recommendRentMate: recommendRentMate,
        allowContact: allowContact,
        visitDate: selectedDate,
      );

      if (!mounted) return;

      reviewController.clear();

      setState(() {
        selectedRating = 0;
        selectedExperience = 'Excellent';
        experienceRating = 8;
        recommendRentMate = true;
        allowContact = false;
        selectedDate = DateTime.now();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Review submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Review submission failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  Future<void> selectVisitDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(
            context,
          ).copyWith(colorScheme: ColorScheme.light(primary: primaryGreen)),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Widget buildStars(int rating, {double size = 22}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star : Icons.star_border,
          color: Colors.amber,
          size: size,
        );
      }),
    );
  }

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: primaryGreen,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          const Icon(Icons.rate_review_rounded, color: Colors.white, size: 48),
          const SizedBox(height: 12),
          const Text(
            'Review & Rating',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Share your experience with RentMate',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: primaryGreen),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: darkGreen,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  InputDecoration inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primaryGreen),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primaryGreen, width: 2),
      ),
    );
  }

  Widget buildReviewForm() {
    return Card(
      elevation: 3,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildSectionTitle('Write Your Review', Icons.edit_note),

              const SizedBox(height: 20),

              TextFormField(
                controller: nameController,
                decoration: inputDecoration('Full Name', Icons.person),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 14),

              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: inputDecoration('Email Address', Icons.email),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter email';
                  }

                  if (!value.contains('@')) {
                    return 'Enter a valid email';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 18),

              const Text(
                'Select Property Category',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: inputDecoration(
                  'Property Category',
                  Icons.home_work,
                ),
                items: ['Room', 'PG', 'Flat', 'Apartment'].map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedCategory = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 20),

              const Text(
                'How would you rate RentMate?',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              Row(
                children: List.generate(5, (index) {
                  return IconButton(
                    onPressed: () {
                      setState(() {
                        selectedRating = index + 1;
                      });
                    },
                    icon: Icon(
                      index < selectedRating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 34,
                    ),
                  );
                }),
              ),

              Text(
                selectedRating == 0
                    ? 'Tap to give rating'
                    : '$selectedRating out of 5 stars',
                style: TextStyle(
                  color: primaryGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Your Experience',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                initialValue: selectedExperience,
                decoration: inputDecoration(
                  'Experience',
                  Icons.sentiment_satisfied_alt,
                ),
                items: ['Excellent', 'Very Good', 'Good', 'Average', 'Poor']
                    .map((experience) {
                      return DropdownMenuItem(
                        value: experience,
                        child: Text(experience),
                      );
                    })
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedExperience = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 20),

              const Text(
                'Rate your overall experience (1-10)',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              Slider(
                value: experienceRating.toDouble(),
                min: 1,
                max: 10,
                divisions: 9,
                activeColor: primaryGreen,
                label: experienceRating.toString(),
                onChanged: (value) {
                  setState(() {
                    experienceRating = value.round();
                  });
                },
              ),

              Text(
                'Experience: $experienceRating/10',
                style: TextStyle(
                  color: primaryGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'When did you visit?',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              InkWell(
                onTap: selectVisitDate,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_month, color: primaryGreen),
                      const SizedBox(width: 12),
                      Text(formatDate(selectedDate)),
                      const Spacer(),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: reviewController,
                maxLines: 4,
                decoration: inputDecoration(
                  'Write your review',
                  Icons.rate_review,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please write your review';
                  }

                  if (value.trim().length < 5) {
                    return 'Review must be at least 5 characters';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 18),

              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: primaryGreen,
                value: recommendRentMate,
                title: const Text('I would recommend RentMate to others'),
                onChanged: (value) {
                  setState(() {
                    recommendRentMate = value ?? false;
                  });
                },
              ),

              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: primaryGreen,
                value: allowContact,
                title: const Text('RentMate may contact me about this review'),
                onChanged: (value) {
                  setState(() {
                    allowContact = value ?? false;
                  });
                },
              ),

              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: isSubmitting ? null : submitReview,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send),
                  label: Text(
                    isSubmitting ? 'Submitting...' : 'Submit Review',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildRatingSummary() {
    return Card(
      elevation: 3,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildSectionTitle('Rating Summary', Icons.analytics),

            const SizedBox(height: 18),

            Row(
              children: [
                Column(
                  children: [
                    Text(
                      averageRating.toStringAsFixed(1),
                      style: TextStyle(
                        color: darkGreen,
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    buildStars(averageRating.round()),
                    const SizedBox(height: 5),
                    Text(
                      '${reviews.length} reviews',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),

                const SizedBox(width: 25),

                Expanded(
                  child: Column(
                    children: List.generate(5, (index) {
                      final rating = 5 - index;
                      final count = getRatingCount(rating);

                      final percentage = reviews.isEmpty
                          ? 0.0
                          : count / reviews.length;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Text('$rating'),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.star,
                              size: 15,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: LinearProgressIndicator(
                                value: percentage,
                                minHeight: 7,
                                backgroundColor: Colors.grey.shade200,
                                color: primaryGreen,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text('$count'),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildReviewCard(Map<String, dynamic> review) {
    final rating = getRating(review['rating']);

    final userName =
        (review['userName'] ??
                review['name'] ??
                review['fullName'] ??
                'Anonymous')
            .toString();

    final comment = (review['review'] ?? review['comment'] ?? '').toString();

    final property =
        (review['propertyName'] ?? review['property'] ?? 'Property').toString();

    final date = formatDate(review['createdAt'] ?? review['date']);

    final role = (review['role'] ?? 'tenant').toString();

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: primaryGreen.withValues(alpha: 0.15),
                  child: Icon(Icons.person, color: primaryGreen),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: TextStyle(
                          color: darkGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        '$role • $date',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                buildStars(rating, size: 17),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              property,
              style: TextStyle(
                color: primaryGreen,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            Text(comment, style: const TextStyle(fontSize: 14, height: 1.4)),

            if (review['recommendRentMate'] == true) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.thumb_up_alt, color: primaryGreen, size: 16),
                  const SizedBox(width: 6),
                  const Text(
                    'Recommends RentMate',
                    style: TextStyle(color: Colors.green, fontSize: 12),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget buildReviewsList() {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (reviews.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          children: [
            Icon(Icons.rate_review_outlined, size: 45, color: Colors.grey),
            SizedBox(height: 10),
            Text(
              'No reviews yet',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 5),
            Text(
              'Be the first person to share your experience.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return Column(children: reviews.map(buildReviewCard).toList());
  }

  Widget buildQuickRating() {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            buildSectionTitle('Quick Rating', Icons.star_rate),

            const SizedBox(height: 12),

            const Text(
              'How was your experience with RentMate?',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  onPressed: () {
                    setState(() {
                      selectedRating = index + 1;
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'You selected ${index + 1} stars. Complete the form to submit.',
                        ),
                      ),
                    );
                  },
                  icon: Icon(
                    index < selectedRating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 32,
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildFAQ() {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildSectionTitle('Frequently Asked Questions', Icons.help_outline),

            const SizedBox(height: 12),

            ExpansionTile(
              title: const Text(
                'Can I edit my review?',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              children: const [
                Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Contact the RentMate support team for assistance with editing your review.',
                  ),
                ),
              ],
            ),

            ExpansionTile(
              title: const Text(
                'Are reviews visible to everyone?',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              children: const [
                Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Reviews submitted through RentMate are displayed in the app to help users understand other people’s experiences.',
                  ),
                ),
              ],
            ),

            ExpansionTile(
              title: const Text(
                'Can I submit more than one review?',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              children: const [
                Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'You can submit a review whenever you want to share a genuine experience.',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Review & Rating',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            buildHeader(),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildReviewForm(),

                  const SizedBox(height: 20),

                  buildRatingSummary(),

                  const SizedBox(height: 20),

                  buildQuickRating(),

                  const SizedBox(height: 20),

                  buildSectionTitle(
                    'Recent Reviews (${reviews.length})',
                    Icons.reviews,
                  ),

                  const SizedBox(height: 12),

                  buildReviewsList(),

                  const SizedBox(height: 20),

                  buildFAQ(),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
