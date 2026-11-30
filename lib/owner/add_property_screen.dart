import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'owner_data.dart';
import '../services/property_service.dart';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  final _formKey = GlobalKey<FormState>();

  final ownerNameController = TextEditingController();
  final titleController = TextEditingController();
  final locationController = TextEditingController();
  final rentController = TextEditingController();
  final bedroomsController = TextEditingController();
  final descriptionController = TextEditingController();

  final PropertyService propertyService = PropertyService();

  String propertyType = 'Room';
  bool furnished = false;
  bool facilitiesChecked = false;
  bool isLoading = false;

  @override
  void dispose() {
    ownerNameController.dispose();
    titleController.dispose();
    locationController.dispose();
    rentController.dispose();
    bedroomsController.dispose();
    descriptionController.dispose();

    super.dispose();
  }

  // ================= SAVE PROPERTY TO FIRESTORE =================

  Future<void> saveProperty() async {
    if (!_formKey.currentState!.validate()) return;

    if (!facilitiesChecked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please confirm the property information.'),
        ),
      );
      return;
    }

    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login before adding a property.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final propertyId = 'P${DateTime.now().millisecondsSinceEpoch}';

      final property = OwnerProperty(
        id: propertyId,
        title: titleController.text.trim(),
        location: locationController.text.trim(),
        type: propertyType,
        description: descriptionController.text.trim(),
        rent: double.parse(rentController.text.trim()),
        bedrooms: int.parse(bedroomsController.text.trim()),
        furnished: furnished,
      );

      // Save property in Firestore
      final error = await propertyService.addPropertyData({
        'ownerName': ownerNameController.text.trim(),
        'title': titleController.text.trim(),
        'description': descriptionController.text.trim(),
        'location': locationController.text.trim(),
        'price': double.parse(rentController.text.trim()),
        'category': propertyType,
        'ownerId': currentUser.uid,
        'imageUrl': '',
        'availability': 'Available',
        'bedrooms': int.parse(bedroomsController.text.trim()),
        'furnished': furnished,
      });

      if (!mounted) return;

      if (error != null) {
        setState(() {
          isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );

        return;
      }

      // Update local property list
      OwnerData.properties.insert(0, property);

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Property added successfully!'),
          backgroundColor: OwnerColors.primary,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add property: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OwnerColors.background,

      appBar: AppBar(
        title: const Text(
          'Add Property',
          style: TextStyle(
            color: OwnerColors.dark,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: OwnerColors.background,
        iconTheme: const IconThemeData(color: OwnerColors.dark),
        elevation: 0,
      ),

      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Property Information',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: OwnerColors.dark,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Enter the details of your rental property.',
              style: TextStyle(color: OwnerColors.grey),
            ),

            const SizedBox(height: 22),

            // PROPERTY OWNER NAME
            _label('Property Owner Name'),

            _textField(
              controller: ownerNameController,
              hint: 'Enter property owner name',
              icon: Icons.person_outline,
            ),

            const SizedBox(height: 16),

            // PROPERTY NAME
            _label('Property Name'),

            _textField(
              controller: titleController,
              hint: 'e.g. Furnished Single Room',
              icon: Icons.home_outlined,
            ),

            const SizedBox(height: 16),

            // PROPERTY TYPE
            _label('Property Type'),

            DropdownButtonFormField<String>(
              initialValue: propertyType,
              decoration: _decoration(
                hint: 'Select property type',
                icon: Icons.apartment,
              ),
              items: const [
                DropdownMenuItem(value: 'Room', child: Text('Room')),
                DropdownMenuItem(value: 'PG', child: Text('PG')),
                DropdownMenuItem(value: 'Flat', child: Text('Flat')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    propertyType = value;
                  });
                }
              },
            ),

            const SizedBox(height: 16),

            // LOCATION
            _label('Location'),

            _textField(
              controller: locationController,
              hint: 'Area, city, state',
              icon: Icons.location_on_outlined,
            ),

            const SizedBox(height: 16),

            // MONTHLY RENT
            _label('Monthly Rent (₹)'),

            _textField(
              controller: rentController,
              hint: 'Enter monthly rent',
              icon: Icons.currency_rupee,
              number: true,
            ),

            const SizedBox(height: 16),

            // BEDROOMS
            _label('Number of Bedrooms'),

            _textField(
              controller: bedroomsController,
              hint: 'Enter number of bedrooms',
              icon: Icons.bed_outlined,
              number: true,
              integer: true,
            ),

            const SizedBox(height: 16),

            // DESCRIPTION
            _label('Description'),

            TextFormField(
              controller: descriptionController,
              maxLines: 4,
              decoration: _decoration(
                hint: 'Describe the property and facilities',
                icon: Icons.description_outlined,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a description';
                }
                return null;
              },
            ),

            const SizedBox(height: 12),

            // FURNISHED
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: OwnerColors.primary,
              value: furnished,
              title: const Text('Furnished property'),
              onChanged: (value) {
                setState(() {
                  furnished = value ?? false;
                });
              },
            ),

            // CONFIRMATION
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: OwnerColors.primary,
              value: facilitiesChecked,
              title: const Text('I confirm that the details are correct'),
              onChanged: (value) {
                setState(() {
                  facilitiesChecked = value ?? false;
                });
              },
            ),

            const SizedBox(height: 20),

            // ADD PROPERTY BUTTON
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : saveProperty,

                icon: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.add_home_work),

                label: Text(
                  isLoading ? 'Saving Property...' : 'Add Property',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                style: ElevatedButton.styleFrom(
                  backgroundColor: OwnerColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= LABEL =================

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: OwnerColors.dark,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ================= INPUT DECORATION =================

  InputDecoration _decoration({required String hint, required IconData icon}) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: OwnerColors.primary),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
    );
  }

  // ================= TEXT FIELD =================

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool number = false,
    bool integer = false,
  }) {
    return TextFormField(
      controller: controller,

      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,

      decoration: _decoration(hint: hint, icon: icon),

      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'This field is required';
        }

        if (number) {
          final parsed = integer
              ? int.tryParse(value.trim())
              : double.tryParse(value.trim());

          if (parsed == null || parsed <= 0) {
            return 'Enter a valid positive number';
          }
        }

        return null;
      },
    );
  }
}
