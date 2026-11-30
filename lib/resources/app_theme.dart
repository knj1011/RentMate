// import 'package:flutter/material.dart';
// import 'app_colors.dart';

// class AppTheme {
//   static ThemeData get lightTheme {
//     return ThemeData(
//       useMaterial3: true,
//       scaffoldBackgroundColor: AppColors.background,
//       primaryColor: AppColors.primary,

//       colorScheme: ColorScheme.fromSeed(
//         seedColor: AppColors.primary,
//         primary: AppColors.primary,
//         secondary: AppColors.darkGreen,
//         surface: AppColors.white,
//         error: AppColors.red,
//       ),

//       // AppBar
//       appBarTheme: const AppBarTheme(
//         backgroundColor: AppColors.white,
//         foregroundColor: AppColors.text,
//         elevation: 0,
//         centerTitle: false,
//         surfaceTintColor: Colors.transparent,
//         iconTheme: IconThemeData(color: AppColors.darkGreen),
//         titleTextStyle: TextStyle(
//           color: AppColors.darkGreen,
//           fontSize: 22,
//           fontWeight: FontWeight.bold,
//         ),
//       ),

//       // Text
//       textTheme: const TextTheme(
//         headlineLarge: TextStyle(
//           fontSize: 28,
//           fontWeight: FontWeight.bold,
//           color: AppColors.text,
//         ),
//         headlineMedium: TextStyle(
//           fontSize: 24,
//           fontWeight: FontWeight.bold,
//           color: AppColors.text,
//         ),
//         titleLarge: TextStyle(
//           fontSize: 20,
//           fontWeight: FontWeight.w600,
//           color: AppColors.text,
//         ),
//         titleMedium: TextStyle(
//           fontSize: 16,
//           fontWeight: FontWeight.w600,
//           color: AppColors.text,
//         ),
//         bodyLarge: TextStyle(fontSize: 16, color: AppColors.text),
//         bodyMedium: TextStyle(fontSize: 14, color: AppColors.text),
//         bodySmall: TextStyle(fontSize: 12, color: AppColors.grey),
//       ),

//       // Elevated buttons
//       elevatedButtonTheme: ElevatedButtonThemeData(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: AppColors.primary,
//           foregroundColor: AppColors.white,
//           elevation: 0,
//           minimumSize: const Size(double.infinity, 50),
//           padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//         ),
//       ),

//       // Outlined buttons
//       outlinedButtonTheme: OutlinedButtonThemeData(
//         style: OutlinedButton.styleFrom(
//           foregroundColor: AppColors.primary,
//           minimumSize: const Size(double.infinity, 48),
//           side: const BorderSide(color: AppColors.primary),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//         ),
//       ),

//       // Input fields
//       inputDecorationTheme: InputDecorationTheme(
//         filled: true,
//         fillColor: AppColors.white,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 16,
//           vertical: 16,
//         ),
//         hintStyle: const TextStyle(color: AppColors.grey, fontSize: 14),
//         labelStyle: const TextStyle(color: AppColors.grey),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: AppColors.border),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: AppColors.border),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
//         ),
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: AppColors.red),
//         ),
//         focusedErrorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: AppColors.red, width: 1.5),
//         ),
//       ),

//       // Cards
//       cardTheme: CardThemeData(
//         color: AppColors.card,
//         elevation: 1,
//         margin: const EdgeInsets.symmetric(vertical: 6),
//         surfaceTintColor: Colors.transparent,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(14),
//           side: const BorderSide(color: AppColors.border),
//         ),
//       ),

//       // Bottom navigation
//       navigationBarTheme: NavigationBarThemeData(
//         backgroundColor: AppColors.white,
//         indicatorColor: AppColors.lightGreen,
//         elevation: 2,
//         labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
//         iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
//           if (states.contains(WidgetState.selected)) {
//             return const IconThemeData(color: AppColors.primary);
//           }

//           return const IconThemeData(color: AppColors.grey);
//         }),
//         labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
//           return TextStyle(
//             fontSize: 12,
//             fontWeight: states.contains(WidgetState.selected)
//                 ? FontWeight.bold
//                 : FontWeight.normal,
//             color: states.contains(WidgetState.selected)
//                 ? AppColors.primary
//                 : AppColors.grey,
//           );
//         }),
//       ),
//       // Dividers
//       dividerTheme: const DividerThemeData(
//         color: AppColors.border, // Or Colors.grey.shade300
//         thickness: 1,
//       ),

//       // Checkboxes
//       checkboxTheme: CheckboxThemeData(
//         fillColor: WidgetStateProperty.resolveWith<Color>((states) {
//           return states.contains(WidgetState.selected)
//               ? AppColors.primary
//               : AppColors.white;
//         }),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
//       ),

//       // Floating action button
//       floatingActionButtonTheme: const FloatingActionButtonThemeData(
//         backgroundColor: AppColors.primary,
//         foregroundColor: AppColors.white,
//       ),

//       // Snackbars
//       snackBarTheme: SnackBarThemeData(
//         backgroundColor: AppColors.darkGreen,
//         contentTextStyle: const TextStyle(color: AppColors.white),
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//       ),
//     );
//   }
// }
