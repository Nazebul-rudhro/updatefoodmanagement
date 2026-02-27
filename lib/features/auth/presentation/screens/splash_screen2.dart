//
// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:waste_food_management/app/app_routes.dart';
// import 'package:waste_food_management/core/constants/app_colors.dart';
// import 'package:waste_food_management/core/constants/app_image.dart';
// import 'package:waste_food_management/features/auth/presentation/screens/generic_information_form_screen.dart';
// import 'package:waste_food_management/features/auth/presentation/screens/login_screen.dart';
// import 'package:waste_food_management/features/auth/presentation/screens/select_role_screen.dart';
// import 'package:waste_food_management/features/auth/provider/generic_auth_provider.dart';
// import 'package:waste_food_management/features/home/presentation/screens/donor/presentation/screens/donor_screen.dart';
// import 'package:waste_food_management/features/home/presentation/screens/receiver/presentation/screens/receiver_screen.dart';
// import 'package:waste_food_management/features/home/presentation/screens/volunteer/presentation/screens/volunteer_screen.dart';
// import '../../../home/presentation/sections/base_screen.dart';
//
// class SplashScreenTwo extends StatefulWidget {
//   const SplashScreenTwo({super.key});
//   static const String routeName = "/splash2";
//
//   @override
//   State<SplashScreenTwo> createState() => _SplashScreenTwoState();
// }
//
// class _SplashScreenTwoState extends State<SplashScreenTwo> {
//   bool _checkingAuth = false;
//
//   // প্রফেশনাল ফ্লো চেক করার ফাংশন
//   Future<void> _checkLoginAndRole() async {
//     if (_checkingAuth) return; // একাধিকবার ক্লিক রোধ করতে
//
//     setState(() => _checkingAuth = true);
//
//     final auth = Provider.of<GenericAuthProvider>(context, listen: false);
//
//     try {
//       // ১. ইউজার লগইন আছে কি না চেক
//       if (auth.user == null) {
//         _navigateAndRemove(LoginScreen.routeName);
//         return;
//       }
//
//       // ২. ইউজারের ডাটা এবং রোল লোড করা
//       await auth.fetchUserData();
//
//       final role = auth.selectedRole?.toLowerCase();
//
//       // ৩. প্রোফাইল কমপ্লিট কি না চেক
//       final profileCompleted = await auth.isProfileCompleted();
//
//       if (!mounted) return;
//
//       // ৪. নেভিগেশন লজিক
//       if (role == null || role.isEmpty) {
//         // রোল না থাকলে রোল সিলেকশন
//         _navigateAndRemove(RoleSelectionScreen.routeName);
//       } else if (!profileCompleted) {
//         // রোল আছে কিন্তু প্রোফাইল অসম্পূর্ণ
//         _navigateAndRemove(GenericInformationFormScreen.routeName);
//       } else {
//         // সব ঠিক থাকলে সরাসরি হোমে
//         _navigateToHome(role);
//       }
//     } catch (e) {
//       debugPrint("Auth Check Error: $e");
//       setState(() => _checkingAuth = false);
//       // কোনো এরর হলে লগইন স্ক্রিনে পাঠানো নিরাপদ
//       _navigateAndRemove(LoginScreen.routeName);
//     }
//   }
//
//   void _navigateToHome(String role) {
//     switch (role) {
//       case 'donor':
//         _navigateAndRemove(DonorScreen.routeName);
//         break;
//       case 'receiver':
//         _navigateAndRemove(ReceiverScreen.routeName);
//         break;
//       case 'volunteer':
//         _navigateAndRemove(VolunteerScreen.routeName);
//         break;
//       default:
//         _navigateAndRemove(RoleSelectionScreen.routeName);
//     }
//   }
//
//   void _navigateAndRemove(String routeName) {
//     if (!mounted) return;
//     AppRoutes.pushAndRemoveUntil(context, routeName);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final size = MediaQuery.of(context).size;
//     final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
//
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: BaseScreen(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 // 🔹 Top Section: UI
//                 Column(
//                   children: [
//                     SizedBox(height: isLandscape ? 10 : size.height * 0.05),
//                     Image.asset(
//                       AppImage.splashScreen1,
//                       height: isLandscape ? size.height * 0.35 : size.height * 0.38,
//                       fit: BoxFit.contain,
//                     ),
//                     SizedBox(height: size.height * 0.05),
//
//                     const Text(
//                       "Share Extra Food",
//                       style: TextStyle(
//                         fontSize: 28,
//                         fontWeight: FontWeight.w800,
//                         color: Color(0xFF1A1D1E),
//                         letterSpacing: 0.5,
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                     const SizedBox(height: 16),
//
//                     Text(
//                       "Don't waste food. Give it to someone who needs it today.",
//                       style: TextStyle(
//                         fontSize: 16,
//                         color: Colors.grey.shade600,
//                         height: 1.5,
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                   ],
//                 ),
//
//                 // 🔹 Bottom Section: Button & Loading Indicator
//                 Column(
//                   children: [
//                     if (_checkingAuth)
//                       const CircularProgressIndicator(color: AppColor.green)
//                     else
//                       ElevatedButton(
//                         onPressed: _checkLoginAndRole,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: AppColor.green,
//                           foregroundColor: Colors.white,
//                           minimumSize: const Size(double.infinity, 55),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(30),
//                           ),
//                           elevation: 3,
//                           shadowColor: AppColor.green.withOpacity(0.4),
//                         ),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: const [
//                             Text(
//                               "GET STARTED",
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold,
//                                 letterSpacing: 1.0,
//                               ),
//                             ),
//                             SizedBox(width: 10),
//                             Icon(Icons.arrow_forward, size: 20),
//                           ],
//                         ),
//                       ),
//                     SizedBox(height: size.height * 0.02),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }



import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:waste_food_management/app/app_routes.dart';
import 'package:waste_food_management/core/constants/app_colors.dart';
import 'package:waste_food_management/core/constants/app_image.dart';
import 'package:waste_food_management/features/auth/presentation/screens/generic_information_form_screen.dart';
import 'package:waste_food_management/features/auth/presentation/screens/login_screen.dart';
import 'package:waste_food_management/features/auth/presentation/screens/select_role_screen.dart';
import 'package:waste_food_management/features/auth/provider/generic_auth_provider.dart';
import 'package:waste_food_management/features/home/presentation/screens/donor/presentation/screens/donor_screen.dart';
import 'package:waste_food_management/features/home/presentation/screens/receiver/presentation/screens/receiver_screen.dart';
import 'package:waste_food_management/features/home/presentation/screens/volunteer/presentation/screens/volunteer_screen.dart';
import '../../../home/presentation/sections/base_screen.dart';

class SplashScreenTwo extends StatefulWidget {
  const SplashScreenTwo({super.key});
  static const String routeName = "/splash2";

  @override
  State<SplashScreenTwo> createState() => _SplashScreenTwoState();
}

class _SplashScreenTwoState extends State<SplashScreenTwo> {
  bool _isLoading = false;

  /// ==============================================================
  /// 🛡️ Auth Logic: Check if logged in, role selected, or profile done
  /// ==============================================================
  Future<void> _handleAuthRouting() async {
    if (_isLoading) return;

    HapticFeedback.mediumImpact(); // বাটন ক্লিকের প্রফেশনাল ভাইব্রেশন
    setState(() => _isLoading = true);

    final auth = Provider.of<GenericAuthProvider>(context, listen: false);

    try {
      // ১. যদি ইউজার লগইন না থাকে, তবে তাকে লগইন পেজে পাঠিয়ে দাও
      if (auth.user == null) {
        _navigate(LoginScreen.routeName);
        return;
      }

      // ২. যদি লগইন থাকে, তবে ডাটাবেস থেকে ইউজারের লেটেস্ট তথ্য নিয়ে আসো
      await auth.fetchUserData();

      final String? role = auth.selectedRole?.toLowerCase();
      final bool profileCompleted = await auth.isProfileCompleted();

      if (!mounted) return;

      // ৩. নেভিগেশন ডিসিশন (রোল এবং প্রোফাইল কমপ্লিশন অনুযায়ী)
      if (role == null || role.isEmpty) {
        // রোল নেই -> Role Selection Screen
        _navigate(RoleSelectionScreen.routeName);
      } else if (!profileCompleted) {
        // রোল আছে কিন্তু প্রোফাইল ফিলাপ করেনি -> Information Form
        _navigate(GenericInformationFormScreen.routeName);
      } else {
        // সব ঠিক থাকলে সরাসরি হোমে (রোল অনুযায়ী)
        _navigateToRoleHome(role);
      }
    } catch (e) {
      debugPrint("Routing Error: $e");
      // কোনো সমস্যা হলে সেফ সাইড হিসেবে লগইন পেজেই পাঠানো ভালো
      _navigate(LoginScreen.routeName);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _navigateToRoleHome(String role) {
    switch (role) {
      case 'donor':
        _navigate(DonorScreen.routeName);
        break;
      case 'receiver':
        _navigate(ReceiverScreen.routeName);
        break;
      case 'volunteer':
        _navigate(VolunteerScreen.routeName);
        break;
      default:
        _navigate(RoleSelectionScreen.routeName);
    }
  }

  void _navigate(String routeName) {
    if (!mounted) return;
    AppRoutes.pushAndRemoveUntil(context, routeName);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: BaseScreen(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 🔝 ইমেজ এবং টেক্সট সেকশন
              Column(
                children: [
                  SizedBox(height: size.height * 0.05),
                  Image.asset(
                    AppImage.splashScreen1,
                    height: size.height * 0.38,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(height: size.height * 0.04),
                  const Text(
                    "Share Extra Food",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1A1D1E),
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Don't waste food. Give it to someone\nwho needs it today.",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),

              // 🔘 গেট স্টার্টেড বাটন
              Column(
                children: [
                  _isLoading
                      ? const CircularProgressIndicator(color: AppColor.green)
                      : ElevatedButton(
                    onPressed: _handleAuthRouting,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 60),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 4,
                      shadowColor: AppColor.green.withOpacity(0.4),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "GET STARTED",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                        SizedBox(width: 10),
                        Icon(Icons.arrow_forward_rounded, size: 22),
                      ],
                    ),
                  ),
                  SizedBox(height: size.height * 0.02),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}