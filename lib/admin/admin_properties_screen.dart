import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'admin_home_screen.dart';
import 'admin_users_screen.dart';
import 'admin_bookings_screen.dart';
import 'admin_profile_screen.dart';

class AdminPropertiesScreen extends StatefulWidget {
  const AdminPropertiesScreen({super.key});

  @override
  State<AdminPropertiesScreen> createState() => _AdminPropertiesScreenState();
}

class _AdminPropertiesScreenState extends State<AdminPropertiesScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _searchController = TextEditingController();

  String searchQuery = '';

  static const Color backgroundColor = Color(0xFFF7F5E9);
  static const Color primaryGreen = Color(0xFF638B3D);
  static const Color darkGreen = Color(0xFF1B3A1F);
  static const Color lightGreen = Color(0xFFE8F5E9);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String getField(
    Map<String, dynamic> data,
    List<String> possibleKeys,
    String defaultValue,
  ) {
    for (final key in possibleKeys) {
      if (data[key] != null) return data[key].toString();
    }
    return defaultValue;
  }

  String findField(
    Map<String, dynamic> data,
    List<String> possibleKeys,
    String defaultKey,
  ) {
    for (final key in possibleKeys) {
      if (data.containsKey(key)) return key;
    }
    return defaultKey;
  }

  // Bottom Navigation - Same as Admin Home Screen
  void _onBottomNavigationTap(int index) {
    if (index == 2) return;

    Widget destination;

    switch (index) {
      case 0:
        destination = const AdminHomeScreen();
        break;
      case 1:
        destination = const AdminUsersScreen();
        break;
      case 3:
        destination = const AdminBookingsScreen();
        break;
      case 4:
        destination = const AdminProfileScreen();
        break;
      default:
        return;
    }

    Navigator.push(context, MaterialPageRoute(builder: (_) => destination));
  }

  Future<void> _editProperty(
    String documentId,
    Map<String, dynamic> data,
  ) async {
    final nameController = TextEditingController(
      text: getField(data, ['name', 'title', 'propertyName'], ''),
    );

    final locationController = TextEditingController(
      text: getField(data, ['location', 'address', 'propertyAddress'], ''),
    );

    final priceController = TextEditingController(
      text: getField(data, [
        'price',
        'rent',
        'monthlyRent',
      ], '').replaceAll(RegExp(r'[^0-9.]'), ''),
    );

    final ownerController = TextEditingController(
      text: getField(data, ['owner', 'ownerName', 'nameOfOwner'], ''),
    );

    String selectedStatus = getField(data, ['status'], 'Available');

    if (!['Available', 'Booked', 'Pending'].contains(selectedStatus)) {
      selectedStatus = 'Available';
    }

    final formKey = GlobalKey<FormState>();
    final messenger = ScaffoldMessenger.of(context);

    bool isSaving = false;

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (dialogBuilderContext, setDialogState) {
              return AlertDialog(
                title: const Text(
                  'Edit Property',
                  style: TextStyle(
                    color: darkGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Property Name',
                            prefixIcon: Icon(Icons.home),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Enter property name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: locationController,
                          decoration: const InputDecoration(
                            labelText: 'Location',
                            prefixIcon: Icon(Icons.location_on),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Enter location';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: priceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Monthly Price (₹)',
                            prefixIcon: Icon(Icons.currency_rupee),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final price = double.tryParse(value?.trim() ?? '');

                            if (price == null || price <= 0) {
                              return 'Enter a valid price';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: ownerController,
                          decoration: const InputDecoration(
                            labelText: 'Owner Name',
                            prefixIcon: Icon(Icons.person),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Enter owner name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: selectedStatus,
                          decoration: const InputDecoration(
                            labelText: 'Property Status',
                            prefixIcon: Icon(Icons.info_outline),
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Available',
                              child: Text('Available'),
                            ),
                            DropdownMenuItem(
                              value: 'Booked',
                              child: Text('Booked'),
                            ),
                            DropdownMenuItem(
                              value: 'Pending',
                              child: Text('Pending'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                selectedStatus = value;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: isSaving
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: isSaving
                        ? null
                        : () async {
                            if (!formKey.currentState!.validate()) return;

                            setDialogState(() => isSaving = true);

                            try {
                              final updateData = <String, dynamic>{
                                findField(data, [
                                  'name',
                                  'title',
                                  'propertyName',
                                ], 'name'): nameController.text
                                    .trim(),

                                findField(data, [
                                  'location',
                                  'address',
                                  'propertyAddress',
                                ], 'location'): locationController.text
                                    .trim(),

                                findField(data, [
                                  'price',
                                  'rent',
                                  'monthlyRent',
                                ], 'price'): double.parse(
                                  priceController.text.trim(),
                                ),

                                findField(data, [
                                  'owner',
                                  'ownerName',
                                  'nameOfOwner',
                                ], 'owner'): ownerController.text
                                    .trim(),

                                'status': selectedStatus,
                                'updatedAt': FieldValue.serverTimestamp(),
                              };

                              await _firestore
                                  .collection('properties')
                                  .doc(documentId)
                                  .update(updateData);

                              if (!dialogContext.mounted) return;

                              Navigator.pop(dialogContext);

                              if (messenger.mounted) {
                                messenger.showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Property updated successfully!',
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            } catch (e) {
                              if (!dialogContext.mounted) return;

                              setDialogState(() => isSaving = false);

                              if (messenger.mounted) {
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text('Update failed: $e'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                    child: isSaving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Save Changes'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
      locationController.dispose();
      priceController.dispose();
      ownerController.dispose();
    }
  }

  Future<void> _deleteProperty(String documentId, String propertyName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Delete Property',
            style: TextStyle(fontWeight: FontWeight.bold, color: darkGreen),
          ),
          content: Text('Are you sure you want to delete "$propertyName"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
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
        );
      },
    );

    if (confirm != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    try {
      await _firestore.collection('properties').doc(documentId).delete();

      if (!messenger.mounted) return;

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Property deleted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!messenger.mounted) return;

      messenger.showSnackBar(
        SnackBar(
          content: Text('Delete failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildPropertyCard(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final property = document.data();

    final propertyName = getField(property, [
      'name',
      'title',
      'propertyName',
    ], 'Unknown Property');

    final location = getField(property, [
      'location',
      'address',
      'propertyAddress',
    ], 'Location not available');

    final price = getField(property, ['price', 'rent', 'monthlyRent'], '0');

    final owner = getField(property, [
      'owner',
      'ownerName',
      'nameOfOwner',
    ], 'Unknown');

    final status = getField(property, ['status'], 'Available');

    final isAvailable = status.toLowerCase() == 'available';

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: lightGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.home, color: primaryGreen),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    propertyName,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _editProperty(document.id, property);
                    } else if (value == 'delete') {
                      _deleteProperty(document.id, propertyName);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, color: primaryGreen),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 19,
                  color: Colors.grey,
                ),
                const SizedBox(width: 7),
                Expanded(child: Text(location)),
              ],
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                const Icon(Icons.currency_rupee, size: 18, color: primaryGreen),
                const SizedBox(width: 7),
                Text(
                  '₹$price/month',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: primaryGreen,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                const Icon(Icons.person_outline, size: 19, color: Colors.grey),
                const SizedBox(width: 7),
                Expanded(child: Text('Owner: $owner')),
              ],
            ),
            const SizedBox(height: 12),
            Chip(
              avatar: Icon(
                isAvailable ? Icons.check_circle : Icons.event_busy,
                size: 18,
                color: isAvailable ? Colors.green : Colors.orange,
              ),
              label: Text(
                status,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isAvailable ? Colors.green : Colors.orange,
                ),
              ),
              backgroundColor: isAvailable
                  ? Colors.green.withValues(alpha: 0.10)
                  : Colors.orange.withValues(alpha: 0.10),
              side: BorderSide.none,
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
          'Manage Properties',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Notifications',
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase().trim();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search properties...',
                prefixIcon: const Icon(Icons.search, color: primaryGreen),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _firestore.collection('properties').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Error loading properties:\n${snapshot.error}',
                        textAlign: TextAlign.center,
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

                final filteredProperties = documents.where((document) {
                  final data = document.data();

                  final name = getField(data, [
                    'name',
                    'title',
                    'propertyName',
                  ], '').toLowerCase();

                  final location = getField(data, [
                    'location',
                    'address',
                    'propertyAddress',
                  ], '').toLowerCase();

                  return name.contains(searchQuery) ||
                      location.contains(searchQuery);
                }).toList();

                if (filteredProperties.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.home_work_outlined,
                          size: 70,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 15),
                        Text(
                          'No properties available',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredProperties.length,
                  itemBuilder: (context, index) {
                    return _buildPropertyCard(filteredProperties[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),

      // Same five-item navigation bar as AdminHomeScreen.
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: primaryGreen,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        elevation: 10,
        onTap: _onBottomNavigationTap,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: 'Users',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home_work_outlined),
            activeIcon: Icon(Icons.home_work),
            label: 'Properties',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_today),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
