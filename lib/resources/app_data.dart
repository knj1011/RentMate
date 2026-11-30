import '../models/user_model.dart';
import '../models/property_model.dart';
import '../models/booking_model.dart';
import '../models/message_model.dart';

class AppData {
  static const String appName = 'RentMate';

  // Sample Users
  static List<UserModel> users = [
    UserModel(
      uid: 'U101',
      fullName: 'Kinjal Solanki',
      email: 'kinjal@gmail.com',
      mobile: '9876543210',
      role: 'tenant',
    ),
    UserModel(
      uid: 'U102',
      fullName: 'Rahul Patel',
      email: 'rahul@gmail.com',
      mobile: '9876543211',
      role: 'property owner',
    ),
    UserModel(
      uid: 'U103',
      fullName: 'Neha Shah',
      email: 'neha@gmail.com',
      mobile: '9876543212',
      role: 'tenant',
    ),
  ];

  // Sample Properties
  static List<PropertyModel> properties = [
    PropertyModel(
      id: 'P101',
      ownerId: 'U102',
      title: 'Furnished Single Room',
      description: 'A comfortable furnished room for students.',
      location: 'Kalawad Road, Rajkot',
      category: 'Room',
      price: 4000,
      imageUrl: '',
      availability: 'Available',
    ),
    PropertyModel(
      id: 'P102',
      ownerId: 'U102',
      title: 'Boys Hostel Room',
      description: 'A clean PG room with basic facilities.',
      location: 'Kalawad Road, Rajkot',
      category: 'PG',
      price: 5000,
      imageUrl: '',
      availability: 'Available',
    ),
    PropertyModel(
      id: 'P103',
      ownerId: 'U102',
      title: '1 BHK Apartment',
      description: 'A spacious one-bedroom apartment.',
      location: '150 Feet Ring Road, Rajkot',
      category: 'Flat',
      price: 8500,
      imageUrl: '',
      availability: 'Booked',
    ),
  ];

  // Sample Bookings
  static List<BookingModel> bookings = [
    BookingModel(
      id: 'RM1024',
      tenantId: 'U101',
      ownerId: 'U102',
      propertyId: 'P101',
      bookingDate: DateTime(2026, 10, 6),
      status: 'Pending',
    ),
    BookingModel(
      id: 'RM1025',
      tenantId: 'U103',
      ownerId: 'U102',
      propertyId: 'P103',
      bookingDate: DateTime(2026, 10, 5),
      status: 'Approved',
    ),
  ];

  // Sample Messages
  static List<MessageModel> messages = [
    MessageModel(
      id: 'M1',
      senderId: 'U101',
      receiverId: 'U102',
      message: 'Is the room still available?',
      createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
    ),
  ];

  // Saved Properties
  static List<PropertyModel> savedProperties = [];
}
