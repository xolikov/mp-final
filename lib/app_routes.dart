import 'package:flutter/material.dart';
import 'models/booking.dart';
import 'screens/ai_advisor_screen.dart';
import 'screens/barber_detail_screen.dart';
import 'screens/booking_detail_screen.dart';
import 'screens/booking_success_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/directory_screen.dart';
import 'screens/login_screen.dart';
import 'screens/my_bookings_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/slots_screen.dart';
import 'screens/splash_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const directory = '/directory';
  static const barberDetail = '/barber';
  static const slots = '/slots';
  static const checkout = '/checkout';
  static const bookingSuccess = '/booking-success';
  static const myBookings = '/bookings';
  static const bookingDetail = '/booking-detail';
  static const profile = '/profile';
  static const aiAdvisor = '/ai-advisor';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case directory:
        return MaterialPageRoute(builder: (_) => const DirectoryScreen());
      case barberDetail:
        final barberId = settings.arguments as int;
        return MaterialPageRoute(
          builder: (_) => BarberDetailScreen(barberId: barberId),
        );
      case slots:
        final draft = settings.arguments as BookingDraft;
        return MaterialPageRoute(
          builder: (_) => SlotsScreen(draft: draft),
        );
      case checkout:
        final draft = settings.arguments as BookingDraft;
        return MaterialPageRoute(
          builder: (_) => CheckoutScreen(draft: draft),
        );
      case bookingSuccess:
        final booking = settings.arguments as Booking;
        return MaterialPageRoute(
          builder: (_) => BookingSuccessScreen(booking: booking),
        );
      case myBookings:
        return MaterialPageRoute(builder: (_) => const MyBookingsScreen());
      case bookingDetail:
        final booking = settings.arguments as Booking;
        return MaterialPageRoute(
          builder: (_) => BookingDetailScreen(booking: booking),
        );
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case aiAdvisor:
        return MaterialPageRoute(builder: (_) => const AiAdvisorScreen());
      default:
        return MaterialPageRoute(builder: (_) => const DirectoryScreen());
    }
  }
}
