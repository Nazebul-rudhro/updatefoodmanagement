
import 'package:flutter/material.dart';
import 'package:waste_food_management/features/auth/presentation/screens/forgot_password.dart';
import 'package:waste_food_management/features/auth/presentation/screens/generic_information_form_screen.dart';
import 'package:waste_food_management/features/auth/presentation/screens/login_screen.dart';
import 'package:waste_food_management/features/auth/presentation/screens/signup_screen.dart';
import 'package:waste_food_management/features/auth/presentation/screens/splash_screen.dart';
import 'package:waste_food_management/features/auth/presentation/screens/splash_screen2.dart';
import 'package:waste_food_management/features/auth/presentation/screens/select_role_screen.dart';
import 'package:waste_food_management/features/home/presentation/screens/donor/presentation/screens/donor_notification_screen.dart';
import 'package:waste_food_management/features/home/presentation/screens/donor/presentation/screens/get_information_details_screen.dart';
import 'package:waste_food_management/features/home/presentation/screens/receiver/presentation/screens/receiver_home_screen.dart';
import 'package:waste_food_management/features/home/presentation/screens/receiver/presentation/screens/receiver_screen.dart';
import 'package:waste_food_management/features/home/presentation/screens/receiver/presentation/screens/section/receiver_notification_screen.dart';
import 'package:waste_food_management/features/home/presentation/screens/volunteer/presentation/screens/volunteer_home_screen.dart';
import 'package:waste_food_management/features/home/presentation/screens/volunteer/presentation/screens/volunteer_screen.dart';
import 'package:waste_food_management/features/home/presentation/screens/volunteer/presentation/section/volunteer_notification_screen.dart';
import '../features/home/presentation/screens/donor/presentation/screens/donor_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/home/presentation/screens/generic_main_screen.dart';

class AppRoutes {
  /// =========================================
  /// Smooth PageRoute with slide + fade animation
  /// =========================================
  static Route smooth(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 500),
      reverseTransitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutQuart,
          reverseCurve: Curves.easeInQuart,
        );

        final slide = Tween<Offset>(
          begin: const Offset(0.15, 0.0), // subtle slide
          end: Offset.zero,
        ).animate(curved);

        final fade = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: animation,
            curve: const Interval(0.2, 1.0),
          ),
        );

        return SlideTransition(
          position: slide,
          child: FadeTransition(
            opacity: fade,
            child: child,
          ),
        );
      },
    );
  }

  /// =========================================
  /// Named routes (context-free widgets)
  /// =========================================
  static final Map<String, Widget Function()> routes = {
    // Splash Screens
    SplashScreenPage.routeName: () => const SplashScreenPage(),
    SplashScreenTwo.routeName: () => const SplashScreenTwo(),
    RoleSelectionScreen.routeName: () => const RoleSelectionScreen(),

    // Auth
    LoginScreen.routeName: () => const LoginScreen(),
    SignUpScreen.routeName: () => SignUpScreen(),
    ForgotPasswordScreen.routeName: () => ForgotPasswordScreen(),
    // OTPScreen.routeName: () => OTPScreen(),
    // OTPSuccess.routeName: () => OTPSuccess(),

    // Donor Screens
    DonorScreen.routeName: () => DonorScreen(),
    DonorNotificationScreen.routeName: () => DonorNotificationScreen(),

    // Person info
    GenericInformationFormScreen.routeName: () => GenericInformationFormScreen(),
    GetInformationDetails.routeName: () => GetInformationDetails(),

    // Home
    HomePageScreen.routeName: () => const HomePageScreen(),

    // Receiver Screens
    ReceiverScreen.routeName: () => ReceiverScreen(),
    ReceiverHomeScreen.routeName: () => ReceiverHomeScreen(),
    ReceiverNotificationScreen.routeName:() => ReceiverNotificationScreen(),

    // Volunteer Screens
    VolunteerScreen.routeName: () => VolunteerScreen(),
    VolunteerHomeScreen.routeName: () => VolunteerHomeScreen(),

// Routes map এর ভেতর যোগ করুন
    VolunteerNotificationScreen.routeName: () => const VolunteerNotificationScreen(),
    // VolunteerNotificationSection.routeName: () => VolunteerNotificationSection(),
  };

  /// =========================================
  /// onGenerateRoute for MaterialApp
  /// Named route + smooth animation support
  /// =========================================
  static Route<dynamic> onGenerate(RouteSettings settings) {
    final builder = routes[settings.name];

    if (builder != null) {
      // Return smooth animated route
      return smooth(builder());
    }

    // Fallback for unknown routes
    return MaterialPageRoute(
      builder: (_) => const Scaffold(
        body: Center(child: Text("Page Not Found")),
      ),
    );
  }

  /// =========================================
  /// Helper: pushReplacementNamed with smooth animation
  /// =========================================
  static void pushReplacementNamed(BuildContext context, String routeName) {
    final builder = routes[routeName];
    if (builder != null) {
      Navigator.pushReplacement(context, smooth(builder()));
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text("Page Not Found")),
          ),
        ),
      );
    }
  }

  /// =========================================
  /// Helper: pushNamed with smooth animation
  /// =========================================
  static void pushNamed(BuildContext context, String routeName) {
    final builder = routes[routeName];
    if (builder != null) {
      Navigator.push(context, smooth(builder()));
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text("Page Not Found")),
          ),
        ),
      );
    }
  }

  /// =========================================
  /// Helper: pushAndRemoveUntil with smooth animation
  /// =========================================
  static void pushAndRemoveUntil(BuildContext context, String routeName) {
    final builder = routes[routeName];
    if (builder != null) {
      Navigator.pushAndRemoveUntil(
        context,
        smooth(builder()),
            (route) => false,
      );
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text("Page Not Found")),
          ),
        ),
            (route) => false,
      );
    }
  }
}

