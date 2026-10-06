class SavedProperty {
  final String name;
  final String location;
  final String price;
  final String rating;
  final String image;
  final String type;

  SavedProperty({
    required this.name,
    required this.location,
    required this.price,
    required this.rating,
    required this.image,
    required this.type,
  });
}

class SavedProperties {
  // Stores all saved properties while the app is running.
  static final List<SavedProperty> items = [];

  // ============================================================
  // ADD PROPERTY
  // ============================================================

  static void add(SavedProperty property) {
    final alreadyExists = items.any(
      (item) =>
          item.name == property.name &&
          item.location == property.location,
    );

    if (!alreadyExists) {
      items.add(property);
    }
  }

  // ============================================================
  // REMOVE PROPERTY
  // ============================================================

  static void remove(SavedProperty property) {
    items.removeWhere(
      (item) =>
          item.name == property.name &&
          item.location == property.location,
    );
  }

  // ============================================================
  // CHECK PROPERTY
  // ============================================================

  static bool contains(SavedProperty property) {
    return items.any(
      (item) =>
          item.name == property.name &&
          item.location == property.location,
    );
  }
}