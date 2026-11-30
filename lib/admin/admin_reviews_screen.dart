import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminReviewsScreen extends StatefulWidget {
  const AdminReviewsScreen({super.key});

  @override
  State<AdminReviewsScreen> createState() => _AdminReviewsScreenState();
}

class _AdminReviewsScreenState extends State<AdminReviewsScreen> {
  static const Color backgroundColor = Color(0xFFF7F5E9);
  static const Color primaryGreen = Color(0xFF638B3D);
  static const Color darkGreen = Color(0xFF1B3A1F);
  static const Color lightGreen = Color(0xFFE8F5E9);

  final CollectionReference<Map<String, dynamic>> reviewCollection =
      FirebaseFirestore.instance.collection('reviews');

  String selectedRating = 'All';
  String searchText = '';
  bool showSearch = false;

  // Get user name from Firestore document.
  String getUserName(Map<String, dynamic> data) {
    return (data['userName'] ??
            data['fullName'] ??
            data['name'] ??
            'Unknown User')
        .toString();
  }

  // Get property name from Firestore document.
  String getPropertyName(Map<String, dynamic> data) {
    return (data['propertyName'] ??
            data['propertyTitle'] ??
            data['property'] ??
            'Unknown Property')
        .toString();
  }

  // Get rating safely.
  double getRating(Map<String, dynamic> data) {
    final value = data['rating'];

    if (value is num) {
      return value.toDouble().clamp(0.0, 5.0);
    }

    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  // Get review comment.
  String getComment(Map<String, dynamic> data) {
    return (data['comment'] ??
            data['review'] ??
            data['feedback'] ??
            'No comment available')
        .toString();
  }

  // Get review date.
  DateTime? getReviewDate(Map<String, dynamic> data) {
    final value = data['createdAt'] ?? data['date'];

    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    if (value is String) {
      return DateTime.tryParse(value);
    }

    return null;
  }

  String getDateText(Map<String, dynamic> data) {
    final date = getReviewDate(data);

    if (date == null) {
      return 'Date not available';
    }

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  // Filter reviews.
  List<QueryDocumentSnapshot<Map<String, dynamic>>> getFilteredReviews(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
  ) {
    return documents.where((document) {
      final data = document.data();

      final rating = getRating(data);

      final matchesRating =
          selectedRating == 'All' ||
          rating.toInt().toString() == selectedRating;

      final userName = getUserName(data).toLowerCase();
      final propertyName = getPropertyName(data).toLowerCase();

      final search = searchText.toLowerCase();

      final matchesSearch =
          userName.contains(search) || propertyName.contains(search);

      return matchesRating && matchesSearch;
    }).toList();
  }

  // Calculate average rating.
  double getAverageRating(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
  ) {
    if (documents.isEmpty) return 0;

    double total = 0;

    for (final document in documents) {
      total += getRating(document.data());
    }

    return total / documents.length;
  }

  // Count reviews according to rating.
  int getRatingCount(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
    int rating,
  ) {
    return documents.where((document) {
      return getRating(document.data()).round() == rating;
    }).length;
  }

  // Show snackbar.
  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  // Delete review from Firestore.
  Future<void> deleteReview(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    try {
      await reviewCollection.doc(document.id).delete();
      showMessage('Review deleted successfully');
    } catch (e) {
      showMessage('Unable to delete review: $e');
    }
  }

  // Delete confirmation dialog.
  void showDeleteConfirmation(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Review'),
          content: const Text('Are you sure you want to delete this review?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                deleteReview(document);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  // Star rating widget.
  Widget _buildStarRating(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating.round() ? Icons.star : Icons.star_border,
          color: Colors.amber,
          size: 21,
        );
      }),
    );
  }

  // Review details dialog.
  void showReviewDetails(QueryDocumentSnapshot<Map<String, dynamic>> document) {
    final review = document.data();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Review Details',
            style: TextStyle(fontWeight: FontWeight.bold, color: darkGreen),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                getUserName(review),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                getPropertyName(review),
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 15),
              _buildStarRating(getRating(review)),
              const SizedBox(height: 15),
              Text(
                getComment(review),
                style: const TextStyle(fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 12),
              Text(
                'Date: ${getDateText(review)}',
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close', style: TextStyle(color: primaryGreen)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                showDeleteConfirmation(document);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  // Filter bottom sheet.
  void showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filter Reviews',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Select Rating',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  DropdownButton<String>(
                    value: selectedRating,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(
                        value: 'All',
                        child: Text('All Ratings'),
                      ),
                      DropdownMenuItem(value: '5', child: Text('5 Stars')),
                      DropdownMenuItem(value: '4', child: Text('4 Stars')),
                      DropdownMenuItem(value: '3', child: Text('3 Stars')),
                      DropdownMenuItem(value: '2', child: Text('2 Stars')),
                      DropdownMenuItem(value: '1', child: Text('1 Star')),
                    ],
                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        selectedRating = value;
                      });

                      setSheetState(() {});
                      Navigator.pop(sheetContext);
                    },
                  ),
                  const SizedBox(height: 15),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Rating summary.
  Widget _buildRatingSummary(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
  ) {
    final average = getAverageRating(documents);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Text(
                  average.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: darkGreen,
                  ),
                ),
                _buildStarRating(average),
                const SizedBox(height: 5),
                Text(
                  '${documents.length} Reviews',
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ),
          Container(height: 90, width: 1, color: Colors.grey.shade300),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              children: [
                _buildRatingRow(documents, 5),
                _buildRatingRow(documents, 4),
                _buildRatingRow(documents, 3),
                _buildRatingRow(documents, 2),
                _buildRatingRow(documents, 1),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Rating statistics row.
  Widget _buildRatingRow(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
    int rating,
  ) {
    final count = getRatingCount(documents, rating);

    final percentage = documents.isEmpty ? 0.0 : count / documents.length;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(
            '$rating',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.star, color: Colors.amber, size: 14),
          const SizedBox(width: 5),
          Expanded(
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 6,
              borderRadius: BorderRadius.circular(10),
              backgroundColor: Colors.grey.shade200,
              color: primaryGreen,
            ),
          ),
          const SizedBox(width: 5),
          SizedBox(
            width: 15,
            child: Text('$count', style: const TextStyle(fontSize: 11)),
          ),
        ],
      ),
    );
  }

  // Review card.
  Widget _buildReviewCard(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final review = document.data();
    final rating = getRating(review);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE3E7DF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: const BoxDecoration(
                  color: lightGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, color: primaryGreen),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      getUserName(review),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: darkGreen,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      getPropertyName(review),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'view') {
                    showReviewDetails(document);
                  } else if (value == 'delete') {
                    showDeleteConfirmation(document);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'view', child: Text('View Details')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStarRating(rating),
              const SizedBox(width: 8),
              Text(
                rating.toStringAsFixed(1),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                getDateText(review),
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              getComment(review),
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => showReviewDetails(document),
              child: const Text(
                'View Details',
                style: TextStyle(
                  color: primaryGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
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
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reviews & Ratings',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            Text(
              'Manage user feedback',
              style: TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                showSearch = !showSearch;

                if (!showSearch) {
                  searchText = '';
                }
              });
            },
            icon: const Icon(Icons.search),
          ),
          IconButton(
            onPressed: showFilterBottomSheet,
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),

      // Real-time Firestore data.
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: reviewCollection.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Error loading reviews:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryGreen),
            );
          }

          final documents = snapshot.data?.docs ?? [];

          // Sort newest reviews first.
          documents.sort((a, b) {
            final aDate = getReviewDate(a.data());
            final bDate = getReviewDate(b.data());

            if (aDate == null && bDate == null) return 0;
            if (aDate == null) return 1;
            if (bDate == null) return -1;

            return bDate.compareTo(aDate);
          });

          final filteredReviews = getFilteredReviews(documents);

          return SafeArea(
            child: Column(
              children: [
                if (showSearch)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 15, 18, 5),
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          searchText = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Search user or property...',
                        prefixIcon: const Icon(
                          Icons.search,
                          color: primaryGreen,
                        ),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              searchText = '';
                            });
                          },
                          icon: const Icon(Icons.clear),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      // Rating Summary
                      _buildRatingSummary(documents),

                      const SizedBox(height: 25),

                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'All Reviews',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: darkGreen,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: lightGreen,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${filteredReviews.length} Reviews',
                              style: const TextStyle(
                                color: primaryGreen,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      // Selected filter information
                      if (selectedRating != 'All')
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: lightGreen,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.filter_alt,
                                size: 18,
                                color: primaryGreen,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Showing $selectedRating star reviews',
                                style: const TextStyle(
                                  color: darkGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedRating = 'All';
                                  });
                                },
                                child: const Icon(
                                  Icons.close,
                                  size: 18,
                                  color: primaryGreen,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Review list
                      if (filteredReviews.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(40),
                          child: const Column(
                            children: [
                              Icon(
                                Icons.rate_review_outlined,
                                size: 60,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 15),
                              Text(
                                'No reviews found',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Try changing your search or filter.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.black54),
                              ),
                            ],
                          ),
                        )
                      else
                        ...filteredReviews.map(
                          (document) => _buildReviewCard(document),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
