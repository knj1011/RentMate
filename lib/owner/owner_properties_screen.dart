import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'owner_data.dart';
import 'owner_home_screen.dart';
import 'owner_booking_screen.dart';
import 'owner_profile.dart';
import 'add_property_screen.dart';

class OwnerPropertiesScreen extends StatefulWidget {
  const OwnerPropertiesScreen({super.key});

  @override
  State<OwnerPropertiesScreen> createState() => _OwnerPropertiesScreenState();
}

class _OwnerPropertiesScreenState extends State<OwnerPropertiesScreen> {
  String selectedFilter = 'All';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? get ownerId => FirebaseAuth.instance.currentUser?.uid;

  Stream<QuerySnapshot<Map<String, dynamic>>> getOwnerProperties() {
    final uid = ownerId;

    if (uid == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('properties')
        .where('ownerId', isEqualTo: uid)
        .snapshots();
  }

  // Bottom navigation
  void navigate(int index) {
    if (index == 0) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OwnerHomeScreen()),
      );
    } else if (index == 1) {
      return;
    } else if (index == 2) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OwnerBookingScreen()),
      );
    } else if (index == 3) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OwnerProfileScreen()),
      );
    }
  }

  // Delete property from Firebase
  Future<void> deleteProperty(String propertyId, String propertyName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Property'),
        content: Text('Delete "$propertyName"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _firestore.collection('properties').doc(propertyId).delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Property deleted successfully')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    }
  }

  // Update property availability in Firebase
  Future<void> updatePropertyStatus(
    String propertyId,
    bool currentlyAvailable,
  ) async {
    final newStatus = currentlyAvailable ? 'Booked' : 'Available';

    try {
      await _firestore.collection('properties').doc(propertyId).update({
        'availability': newStatus,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus == 'Available'
                ? 'Property marked as available'
                : 'Property marked as booked',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Status update failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = ownerId;

    return Scaffold(
      backgroundColor: OwnerColors.background,
      appBar: AppBar(
        title: const Text(
          'My Properties',
          style: TextStyle(
            color: OwnerColors.dark,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: OwnerColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: OwnerColors.dark),
      ),
      body: uid == null
          ? const Center(child: Text('Please login to view your properties.'))
          : Column(
              children: [
                // Filter buttons
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      _filterButton('All'),
                      const SizedBox(width: 8),
                      _filterButton('Available'),
                      const SizedBox(width: 8),
                      _filterButton('Booked'),
                    ],
                  ),
                ),

                // Firebase property list
                Expanded(
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: getOwnerProperties(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'Error loading properties:\n${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                        );
                      }

                      final documents = snapshot.data?.docs ?? [];

                      final properties = documents.where((doc) {
                        final data = doc.data();
                        final availability =
                            (data['availability'] ?? 'Available')
                                .toString()
                                .toLowerCase();

                        if (selectedFilter == 'Available') {
                          return availability == 'available';
                        }

                        if (selectedFilter == 'Booked') {
                          return availability == 'booked';
                        }

                        return true;
                      }).toList();

                      if (properties.isEmpty) {
                        return const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.home_work_outlined,
                                size: 65,
                                color: OwnerColors.grey,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'No properties found',
                                style: TextStyle(
                                  color: OwnerColors.dark,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: properties.length,
                        itemBuilder: (context, index) {
                          final doc = properties[index];
                          final data = doc.data();

                          final title = (data['title'] ?? 'Property')
                              .toString();
                          final type = (data['category'] ?? 'Property')
                              .toString();
                          final location = (data['location'] ?? '').toString();
                          final description = (data['description'] ?? '')
                              .toString();
                          final price = data['price'] ?? 0;

                          final availability =
                              (data['availability'] ?? 'Available').toString();

                          final isAvailable =
                              availability.toLowerCase() == 'available';

                          final bedrooms =
                              (data['bedrooms'] as num?)?.toInt() ?? 1;

                          final furnished = data['furnished'] == true;

                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 14),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        height: 65,
                                        width: 65,
                                        decoration: BoxDecoration(
                                          color: OwnerColors.lightGreen,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.apartment,
                                          size: 35,
                                          color: OwnerColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              title,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: OwnerColors.dark,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              type,
                                              style: const TextStyle(
                                                color: OwnerColors.grey,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '₹${price.toString()}/month',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: OwnerColors.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete property',
                                        onPressed: () {
                                          deleteProperty(doc.id, title);
                                        },
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(height: 24),

                                  // Location
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on_outlined,
                                        size: 18,
                                        color: OwnerColors.primary,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(child: Text(location)),
                                    ],
                                  ),

                                  const SizedBox(height: 8),

                                  // Description
                                  Text(
                                    description,
                                    style: const TextStyle(
                                      color: OwnerColors.grey,
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  // Property tags
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      _tag('$bedrooms Bedroom(s)'),
                                      _tag(
                                        furnished ? 'Furnished' : 'Unfurnished',
                                      ),
                                      _tag(
                                        isAvailable ? 'Available' : 'Booked',
                                        available: isAvailable,
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 12),

                                  // Update status
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton(
                                      onPressed: () {
                                        updatePropertyStatus(
                                          doc.id,
                                          isAvailable,
                                        );
                                      },
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: OwnerColors.primary,
                                        side: const BorderSide(
                                          color: OwnerColors.primary,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        isAvailable
                                            ? 'Mark as Booked'
                                            : 'Mark as Available',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),

      // Add property button
      floatingActionButton: FloatingActionButton(
        backgroundColor: OwnerColors.primary,
        foregroundColor: Colors.white,
        tooltip: 'Add Property',
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddPropertyScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),

      // Bottom navigation
      bottomNavigationBar: OwnerBottomNav(currentIndex: 1, onTap: navigate),
    );
  }

  Widget _filterButton(String label) {
    final bool selected = selectedFilter == label;

    return Expanded(
      child: ElevatedButton(
        onPressed: () {
          setState(() {
            selectedFilter = label;
          });
        },
        style: ElevatedButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          backgroundColor: selected ? OwnerColors.primary : Colors.white,
          foregroundColor: selected ? Colors.white : OwnerColors.dark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(label),
      ),
    );
  }

  Widget _tag(String label, {bool? available}) {
    final Color color = available == null
        ? OwnerColors.lightGreen
        : available
        ? Colors.green.shade100
        : Colors.orange.shade100;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}
