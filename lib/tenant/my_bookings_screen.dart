// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';

// import '../models/booking_model.dart';
// import '../services/booking_service.dart';

// class MyBookingsScreen extends StatefulWidget {
//   const MyBookingsScreen({super.key});

//   @override
//   State<MyBookingsScreen> createState() => _MyBookingsScreenState();
// }

// class _MyBookingsScreenState extends State<MyBookingsScreen> {
//   static const Color backgroundColor = Color(0xFFF7F5E9);
//   static const Color cardColor = Color(0xFFE8E2CC);
//   static const Color primaryGreen = Color(0xFF638B3D);
//   static const Color darkGreen = Color(0xFF467238);

//   final BookingService bookingService = BookingService();

//   final FirebaseAuth auth = FirebaseAuth.instance;

//   Color getStatusColor(String status) {
//     switch (status) {
//       case 'Pending':
//         return Colors.orange;
//       case 'Confirmed':
//         return Colors.green;
//       case 'Rejected':
//         return Colors.red;
//       case 'Completed':
//         return Colors.blue;
//       default:
//         return Colors.grey;
//     }
//   }

//   Color getStatusBackground(String status) {
//     switch (status) {
//       case 'Pending':
//         return Colors.orange.shade50;
//       case 'Confirmed':
//         return Colors.green.shade50;
//       case 'Rejected':
//         return Colors.red.shade50;
//       case 'Completed':
//         return Colors.blue.shade50;
//       default:
//         return Colors.grey.shade100;
//     }
//   }

//   IconData getStatusIcon(String status) {
//     switch (status) {
//       case 'Pending':
//         return Icons.pending_actions;
//       case 'Confirmed':
//         return Icons.check_circle_outline;
//       case 'Rejected':
//         return Icons.cancel_outlined;
//       case 'Completed':
//         return Icons.verified_outlined;
//       default:
//         return Icons.info_outline;
//     }
//   }

//   String formatDate(DateTime? date) {
//     if (date == null) return 'Not available';

//     const months = [
//       'Jan',
//       'Feb',
//       'Mar',
//       'Apr',
//       'May',
//       'Jun',
//       'Jul',
//       'Aug',
//       'Sep',
//       'Oct',
//       'Nov',
//       'Dec',
//     ];

//     return '${date.day} ${months[date.month - 1]} ${date.year}';
//   }

//   @override
//   Widget build(BuildContext context) {
//     final currentUser = auth.currentUser;

//     return Scaffold(
//       backgroundColor: backgroundColor,

//       appBar: AppBar(
//         backgroundColor: primaryGreen,
//         foregroundColor: Colors.white,
//         elevation: 0,
//         centerTitle: true,
//         title: const Text(
//           'My Bookings',
//           style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
//         ),
//       ),

//       body: currentUser == null
//           ? const Center(child: Text('Please login to view your bookings.'))
//           : StreamBuilder<List<BookingModel>>(
//               stream: bookingService.getTenantBookings(currentUser.uid),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(
//                     child: CircularProgressIndicator(color: primaryGreen),
//                   );
//                 }

//                 if (snapshot.hasError) {
//                   return Center(
//                     child: Padding(
//                       padding: const EdgeInsets.all(20),
//                       child: Text(
//                         'Unable to load bookings.\n${snapshot.error}',
//                         textAlign: TextAlign.center,
//                         style: const TextStyle(color: Colors.red),
//                       ),
//                     ),
//                   );
//                 }

//                 final bookings = snapshot.data ?? [];

//                 if (bookings.isEmpty) {
//                   return _emptyBookings();
//                 }

//                 final pending = bookings
//                     .where((booking) => booking.status == 'Pending')
//                     .length;

//                 final confirmed = bookings
//                     .where((booking) => booking.status == 'Confirmed')
//                     .length;

//                 return Column(
//                   children: [
//                     // Booking summary
//                     Padding(
//                       padding: const EdgeInsets.all(16),
//                       child: Row(
//                         children: [
//                           Expanded(
//                             child: _summaryCard(
//                               'Total',
//                               bookings.length.toString(),
//                               Icons.receipt_long_outlined,
//                               primaryGreen,
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           Expanded(
//                             child: _summaryCard(
//                               'Pending',
//                               pending.toString(),
//                               Icons.pending_actions,
//                               Colors.orange,
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           Expanded(
//                             child: _summaryCard(
//                               'Confirmed',
//                               confirmed.toString(),
//                               Icons.check_circle_outline,
//                               Colors.green,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),

//                     // Booking cards
//                     Expanded(
//                       child: ListView.builder(
//                         padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
//                         itemCount: bookings.length,
//                         itemBuilder: (context, index) {
//                           return _bookingCard(bookings[index]);
//                         },
//                       ),
//                     ),
//                   ],
//                 );
//               },
//             ),
//     );
//   }

//   Widget _bookingCard(BookingModel booking) {
//     final statusColor = getStatusColor(booking.status);

//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withValues(alpha: 0.06),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Property and status
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: cardColor,
//                   borderRadius: BorderRadius.circular(14),
//                 ),
//                 child: const Icon(
//                   Icons.home_work_outlined,
//                   color: primaryGreen,
//                   size: 28,
//                 ),
//               ),

//               const SizedBox(width: 12),

//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       booking.propertyName.isEmpty
//                           ? 'Property'
//                           : booking.propertyName,
//                       style: const TextStyle(
//                         color: darkGreen,
//                         fontWeight: FontWeight.bold,
//                         fontSize: 16,
//                       ),
//                     ),
//                     const SizedBox(height: 5),
//                     Text(
//                       booking.location.isEmpty
//                           ? 'Location not available'
//                           : booking.location,
//                       style: const TextStyle(color: Colors.grey, fontSize: 13),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),

//           const SizedBox(height: 15),
//           const Divider(),
//           const SizedBox(height: 12),

//           // Booking status
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: getStatusBackground(booking.status),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Row(
//               children: [
//                 Icon(getStatusIcon(booking.status), color: statusColor),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'Booking Status',
//                         style: TextStyle(fontSize: 12, color: Colors.grey),
//                       ),
//                       const SizedBox(height: 3),
//                       Text(
//                         booking.status,
//                         style: TextStyle(
//                           color: statusColor,
//                           fontWeight: FontWeight.bold,
//                           fontSize: 15,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           const SizedBox(height: 16),

//           _detailRow(
//             Icons.calendar_today_outlined,
//             'Booking Date',
//             formatDate(booking.bookingDate),
//           ),

//           const SizedBox(height: 12),

//           _detailRow(Icons.currency_rupee, 'Monthly Rent', '₹${booking.price}'),

//           const SizedBox(height: 12),

//           _detailRow(Icons.access_time, 'Duration', booking.duration),

//           const SizedBox(height: 12),

//           _detailRow(
//             Icons.people_outline,
//             'Members',
//             booking.members.toString(),
//           ),

//           if (booking.message.isNotEmpty) ...[
//             const SizedBox(height: 12),
//             _detailRow(Icons.message_outlined, 'Your Message', booking.message),
//           ],

//           const SizedBox(height: 14),

//           if (booking.status == 'Pending')
//             _statusMessage(
//               'Your booking request is waiting for owner approval.',
//               Colors.orange,
//             )
//           else if (booking.status == 'Confirmed')
//             _statusMessage(
//               'Your booking has been accepted by the owner!',
//               Colors.green,
//             )
//           else if (booking.status == 'Rejected')
//             _statusMessage(
//               'Your booking request was rejected by the owner.',
//               Colors.red,
//             )
//           else if (booking.status == 'Completed')
//             _statusMessage('Your booking has been completed.', Colors.blue),
//         ],
//       ),
//     );
//   }

//   Widget _detailRow(IconData icon, String title, String value) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Icon(icon, color: primaryGreen, size: 20),
//         const SizedBox(width: 10),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 title,
//                 style: const TextStyle(color: Colors.grey, fontSize: 12),
//               ),
//               const SizedBox(height: 3),
//               Text(
//                 value,
//                 style: const TextStyle(
//                   color: darkGreen,
//                   fontWeight: FontWeight.w600,
//                   fontSize: 14,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _statusMessage(String message, Color color) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(11),
//       decoration: BoxDecoration(
//         color: color.withValues(alpha: 0.08),
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Text(
//         message,
//         style: TextStyle(
//           color: color,
//           fontSize: 12,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     );
//   }

//   Widget _summaryCard(String title, String value, IconData icon, Color color) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(15),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withValues(alpha: 0.05),
//             blurRadius: 8,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           Icon(icon, color: color, size: 25),
//           const SizedBox(height: 7),
//           Text(
//             value,
//             style: TextStyle(
//               color: color,
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 3),
//           Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
//         ],
//       ),
//     );
//   }

//   Widget _emptyBookings() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(25),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.calendar_month_outlined,
//               size: 75,
//               color: Colors.grey.shade400,
//             ),
//             const SizedBox(height: 15),
//             const Text(
//               'No Bookings Yet!',
//               style: TextStyle(
//                 color: darkGreen,
//                 fontSize: 21,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'Your property booking requests will appear here.',
//               textAlign: TextAlign.center,
//               style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
