// lib/resources/app_assets.dart

class AppAssets {
  // Base directory paths
  static const String _imagesPath = 'assets/images';
  static const String _iconsPath = 'assets/icons';

  // App Logo
  static const String logo = '$_imagesPath/logo.png';
  static const String logoIcon = '$_imagesPath/logo_icon.png';

  // Sample Property Images
  static const String room1 = '$_imagesPath/room1.jpg';
  static const String room2 = '$_imagesPath/room2.jpg';
  static const String room3 = '$_imagesPath/room3.jpg';

  // Placeholders & Network Fallbacks
  static const String propertyPlaceholder =
      '$_imagesPath/property_placeholder.png';
  static const String userPlaceholder = '$_imagesPath/user_placeholder.png';

  // Custom Category Icons (if using local SVG or PNG icons)
  static const String iconRoom = '$_iconsPath/ic_room.png';
  static const String iconPG = '$_iconsPath/ic_pg.png';
  static const String iconFlat = '$_iconsPath/ic_flat.png';
}
