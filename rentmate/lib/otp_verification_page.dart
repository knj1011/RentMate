// import 'package:flutter/material.dart';

// class OtpVerificationPage extends StatefulWidget {
//   const OtpVerificationPage({super.key});

//   @override
//   State<OtpVerificationPage> createState() => _OtpVerificationPageState();
// }

// class _OtpVerificationPageState extends State<OtpVerificationPage> {
//   final List<TextEditingController> controllers =
//       List.generate(6, (index) => TextEditingController());

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFDDD6C3),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 18),
//           child: Column(
//             children: [
//               const SizedBox(height: 15),

//               // Header
//               Row(
//                 children: [
//                   IconButton(
//                     onPressed: () => Navigator.pop(context),
//                     icon: const Icon(Icons.arrow_back, size: 28),
//                   ),

//                   const SizedBox(width: 8),

//                   const Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           "RentMate",
//                           style: TextStyle(
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         Text(
//                           "Room & PG Finder",
//                           style: TextStyle(
//                             fontSize: 13,
//                             color: Colors.black54,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),

//                   const Icon(
//                     Icons.notifications_none,
//                     size: 34,
//                   ),
//                 ],
//               ),

//               Align(
//                 alignment: Alignment.centerRight,
//                 child: TextButton(
//                   onPressed: () {},
//                   child: const Text(
//                     "Skip",
//                     style: TextStyle(
//                       color: Colors.black,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ),

//               const SizedBox(height: 10),

//               // Logo
//               Container(
//                 height: 180,
//                 width: 180,
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(.15),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Icon(
//                   Icons.apartment,
//                   size: 100,
//                   color: Colors.green,
//                 ),
//               ),

//               const SizedBox(height: 35),

//               const Text(
//                 "OTP Verification",
//                 style: TextStyle(
//                   fontSize: 28,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),

//               const SizedBox(height: 8),

//               const Text(
//                 "Enter OTP received on 1234567894",
//                 style: TextStyle(
//                   fontSize: 15,
//                   color: Colors.black87,
//                 ),
//               ),

//               const SizedBox(height: 40),

//               // OTP Boxes
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: List.generate(
//                   6,
//                   (index) => SizedBox(
//                     width: 45,
//                     height: 45,
//                     child: TextField(
//                       controller: controllers[index],
//                       textAlign: TextAlign.center,
//                       keyboardType: TextInputType.number,
//                       maxLength: 1,
//                       decoration: InputDecoration(
//                         counterText: "",
//                         filled: true,
//                         fillColor: const Color(0xffB5AA8D),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide.none,
//                         ),
//                       ),
//                       onChanged: (value) {
//                         if (value.isNotEmpty && index < 5) {
//                           FocusScope.of(context).nextFocus();
//                         }
//                         if (value.isEmpty && index > 0) {
//                           FocusScope.of(context).previousFocus();
//                         }
//                       },
//                     ),
//                   ),
//                 ),
//               ),

//               const SizedBox(height: 25),

//               Align(
//                 alignment: Alignment.centerRight,
//                 child: TextButton(
//                   onPressed: () {},
//                   child: const Text(
//                     "Resend OTP in 30 Sec",
//                     style: TextStyle(color: Colors.black87),
//                   ),
//                 ),
//               ),

//               const Spacer(),

//               SizedBox(
//                 width: double.infinity,
//                 height: 55,
//                 child: ElevatedButton(
//                   onPressed: () {
//                     // Navigate to Home Page
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xff7C6A46),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(15),
//                     ),
//                   ),
//                   child: const Text(
//                     "Continue",
//                     style: TextStyle(
//                       fontSize: 18,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ),

//               const SizedBox(height: 18),

//               const Text(
//                 "By continuing..",
//                 style: TextStyle(
//                   fontSize: 13,
//                   color: Colors.black54,
//                 ),
//               ),

//               const SizedBox(height: 20),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }