// import 'package:flutter/material.dart';
// import 'register_screen.dart';

// class FirstPage extends StatefulWidget {
//   const FirstPage({super.key});

//   @override
//   State<FirstPage> createState() => _FirstPageState();
// }

// class _FirstPageState extends State<FirstPage> {

//   @override
//   void initState() {
//     super.initState();

//     Future.delayed(const Duration(seconds: 3), () {
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(
//           builder: (context) => RegisterScreen(),
//         ),
//       );
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFDDD6C3),
//       body: SafeArea(
//         child: Column(
//           children: [
//             const Spacer(),

//             // Logo Container
//             Container(
//               height: 90,
//               width: 90,
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.25),
//                 borderRadius: BorderRadius.circular(22),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.08),
//                     blurRadius: 18,
//                     offset: const Offset(0, 8),
//                   ),
//                 ],
//               ),
//               child: const Icon(
//                 Icons.home_rounded,
//                 color: Colors.white,
//                 size: 48,
//               ),
//             ),

//             const SizedBox(height: 28),

//             const Text(
//               "RentMate",
//               style: TextStyle(
//                 fontSize: 42,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.white,
//               ),
//             ),

//             const SizedBox(height: 12),

//             const Text(
//               "Find Your Place. Feel at\nHome.",
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 20,
//                 color: Color(0xFF263238),
//                 height: 1.4,
//               ),
//             ),

//             const Spacer(),

//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: const [
//                 Dot(isActive: true),
//                 SizedBox(width: 8),
//                 Dot(isActive: false),
//                 SizedBox(width: 8),
//                 Dot(isActive: false),
//               ],
//             ),

//             const SizedBox(height: 25),

//             const Text(
//               "SECURE & RELIABLE",
//               style: TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 13,
//                 letterSpacing: 2,
//                 color: Color(0xFF1D2B36),
//               ),
//             ),

//             const SizedBox(height: 20),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class Dot extends StatelessWidget {
//   final bool isActive;

//   const Dot({
//     super.key,
//     required this.isActive,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: isActive ? 10 : 7,
//       height: isActive ? 10 : 7,
//       decoration: BoxDecoration(
//         color: isActive ? Colors.white : Colors.white70,
//         shape: BoxShape.circle,
//       ),
//     );
//   }
// }