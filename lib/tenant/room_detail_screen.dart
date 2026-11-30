import 'package:flutter/material.dart';

import '../services/saved_service.dart';

import 'key_info_screen.dart';
import 'booking_screen.dart';
import 'chat_screen.dart';

class RoomDetailScreen extends StatefulWidget {
  final Map<String, dynamic> property;

  const RoomDetailScreen({super.key, required this.property});

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  static const Color green = Color(0xFF638B3D);
  static const Color background = Color(0xFFF7F5E9);
  static const Color darkGreen = Color(0xFF1B3A1F);

  final SavedService savedService = SavedService();

  bool isSaving = false;

  String get propertyId => widget.property['id']?.toString() ?? '';

  // SAVE OR REMOVE PROPERTY IN FIREBASE
  Future<void> toggleSaved() async {
    if (isSaving) return;

    if (propertyId.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Property ID is missing.')));
      return;
    }

    setState(() => isSaving = true);

    try {
      final saved = await savedService.isPropertySaved(propertyId).first;

      if (saved) {
        await savedService.removeSavedProperty(propertyId);
      } else {
        await savedService.saveProperty(widget.property);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            saved
                ? 'Removed from saved properties'
                : 'Property saved successfully',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to update saved property: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  // OPEN FIREBASE CHAT WITH PROPERTY OWNER
  void messageOwner() {
    final ownerId = widget.property['ownerId']?.toString() ?? '';

    if (ownerId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Owner information is not available.')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          propertyName: widget.property['name']?.toString() ?? 'Property',
          ownerName:
              widget.property['ownerName']?.toString() ?? 'Property Owner',
          ownerId: ownerId,
        ),
      ),
    );
  }

  // SHOW OWNER CONTACT DETAILS
  void callOwner() {
    final String ownerName = (widget.property['ownerName'] ?? 'Property Owner')
        .toString();

    final String ownerPhone = (widget.property['ownerPhone'] ?? 'Not available')
        .toString();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Owner Contact Details',
            style: TextStyle(
              color: darkGreen,
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.person_outline, color: green, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      ownerName,
                      style: const TextStyle(
                        color: darkGreen,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(Icons.phone_outlined, color: green, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      ownerPhone,
                      style: const TextStyle(
                        color: darkGreen,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Close',
                style: TextStyle(color: green, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final property = widget.property;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Property Details'),
        backgroundColor: background,
        foregroundColor: green,
        elevation: 0,
        actions: [
          StreamBuilder<bool>(
            stream: propertyId.isEmpty
                ? Stream<bool>.value(false)
                : savedService.isPropertySaved(propertyId),
            builder: (context, snapshot) {
              final isSaved = snapshot.data ?? false;

              return IconButton(
                onPressed: isSaving ? null : toggleSaved,
                icon: isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: green,
                        ),
                      )
                    : Icon(
                        isSaved ? Icons.favorite : Icons.favorite_border,
                        color: green,
                      ),
              );
            },
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F0DF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              property['icon'] is IconData
                  ? property['icon'] as IconData
                  : Icons.home_outlined,
              size: 100,
              color: green,
            ),
          ),

          const SizedBox(height: 20),

          Text(
            property['name'].toString(),
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(Icons.location_on, color: green),
              const SizedBox(width: 5),
              Expanded(child: Text(property['location'].toString())),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            '₹${property['price']}/month',
            style: const TextStyle(
              fontSize: 23,
              color: green,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(Icons.star, color: Colors.orange),
              const SizedBox(width: 5),
              Text('${property['rating']} Rating'),
              const SizedBox(width: 15),
              Chip(label: Text(property['type'].toString())),
            ],
          ),

          const SizedBox(height: 20),

          const Text(
            'About this property',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'A comfortable and affordable property suitable for students '
            'and working professionals. Visit the property and check '
            'the facilities before confirming your booking.',
            style: TextStyle(fontSize: 15, height: 1.5),
          ),

          const SizedBox(height: 20),

          const Text(
            'Facilities',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),

          const SizedBox(height: 12),

          const Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              Chip(avatar: Icon(Icons.wifi), label: Text('Wi-Fi')),
              Chip(avatar: Icon(Icons.bathtub), label: Text('Bathroom')),
              Chip(avatar: Icon(Icons.bed), label: Text('Bed')),
              Chip(avatar: Icon(Icons.water_drop), label: Text('Water')),
              Chip(avatar: Icon(Icons.security), label: Text('Security')),
            ],
          ),

          const SizedBox(height: 20),

          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: green,
              side: const BorderSide(color: green),
              padding: const EdgeInsets.all(15),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => KeyInfoScreen(property: property),
                ),
              );
            },
            child: const Text('All About This Room'),
          ),

          const SizedBox(height: 10),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(15),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BookingScreen(property: property),
                ),
              );
            },
            child: const Text('Book Now'),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: messageOwner,
                  icon: const Icon(Icons.message_outlined, size: 20),
                  label: const Text(
                    'Message Owner',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: green,
                    side: const BorderSide(color: green),
                    padding: const EdgeInsets.symmetric(
                      vertical: 15,
                      horizontal: 4,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: ElevatedButton.icon(
                  onPressed: callOwner,
                  icon: const Icon(Icons.call_outlined, size: 20),
                  label: const Text(
                    'Call Owner',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 15,
                      horizontal: 4,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
