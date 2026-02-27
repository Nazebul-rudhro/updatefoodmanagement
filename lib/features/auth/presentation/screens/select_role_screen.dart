// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:waste_food_management/app/app_routes.dart'; // আপনার রুট পাথ অনুযায়ী চেক করুন
// import 'package:waste_food_management/core/constants/app_colors.dart';
// import 'package:waste_food_management/features/auth/presentation/sections/show_aleart.dart';
// import 'package:waste_food_management/features/auth/provider/generic_auth_provider.dart';
// import 'package:waste_food_management/features/auth/presentation/screens/generic_information_form_screen.dart';
// import '../sections/custom_title_select_profile.dart';
// import '../sections/role_option.dart';
//
// class RoleSelectionScreen extends StatefulWidget {
//   const RoleSelectionScreen({super.key});
//
//   static const String routeName = '/selected_role';
//
//   @override
//   State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
// }
//
// class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
//   String? selectedRole;
//   bool isLoading = false;
//
//   /// ===============================
//   /// Logic: On Continue Action
//   /// ===============================
//   Future<void> onContinue() async {
//     // ১. ভ্যালিডেশন: রোল সিলেক্ট না করলে এরর দেখাবে
//     if (selectedRole == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please select a role to continue"),
//           backgroundColor: Colors.redAccent,
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//       return;
//     }
//
//     setState(() => isLoading = true);
//
//     try {
//       // ২. GenericAuthProvider এর রেফারেন্স নেওয়া
//       final authProvider = Provider.of<GenericAuthProvider>(context, listen: false);
//
//       // ৩. ডাটাবেসে রোল সেভ করা
//       // এটি আপনার প্রোভাইডারের saveUserRole মেথড কল করবে যা users কালেকশন আপডেট করে
//       await authProvider.saveUserRole(selectedRole!.toLowerCase());
//
//       if (!mounted) return;
//
//       // ৪. পরবর্তী পেজে নেভিগেশন (সাদা স্ক্রিন এড়াতে AppRoutes হেল্পার ব্যবহার করা হয়েছে)
//       // pushAndRemoveUntil ব্যবহার করা হয়েছে যাতে ইউজার ব্যাক করে আবার রোল সিলেকশনে না আসতে পারে
//       AppRoutes.pushAndRemoveUntil(
//           context,
//           GenericInformationFormScreen.routeName
//       );
//
//     } catch (e) {
//       if (!mounted) return;
//       ShowAlertMessage(
//           context: context,
//           title: 'Error',
//           boldText: 'Update Failed',
//           message: 'Could not update role. Please check internet connection.',
//           isSuccess: false
//       );
//     } finally {
//       if (mounted) {
//         setState(() => isLoading = false);
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final size = MediaQuery.of(context).size;
//
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           physics: const BouncingScrollPhysics(),
//           padding: EdgeInsets.symmetric(
//             horizontal: size.width * 0.06,
//             vertical: 20.0,
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               SizedBox(height: size.height * 0.05),
//               const CustomTitleSelectProfile(
//                 title: "Choose Your Role",
//                 description: "Select one role to continue",
//               ),
//               const SizedBox(height: 40),
//
//               // Donor Option
//               _buildRoleItem("Donor", "Donate food to the needful"),
//               const SizedBox(height: 16),
//
//               // Receiver Option
//               _buildRoleItem("Receiver", "Receive food and deliver to the needful"),
//               const SizedBox(height: 16),
//
//               // Volunteer Option
//               _buildRoleItem("Volunteer", "Help in delivery of food"),
//
//               SizedBox(height: size.height * 0.1),
//
//               // Continue Button
//               ElevatedButton(
//                 onPressed: isLoading ? null : onContinue,
//                 style: ElevatedButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   backgroundColor: AppColor.green,
//                   disabledBackgroundColor: AppColor.green.withOpacity(0.6),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   elevation: 0,
//                 ),
//                 child: isLoading
//                     ? const SizedBox(
//                   height: 24,
//                   width: 24,
//                   child: CircularProgressIndicator(
//                     color: Colors.white,
//                     strokeWidth: 2.5,
//                   ),
//                 )
//                     : const Text(
//                   "Continue",
//                   style: TextStyle(
//                     fontSize: 18,
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 20),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildRoleItem(String title, String desc) {
//     return RoleOption(
//       title: title,
//       description: desc,
//       selected: selectedRole == title,
//       onTap: isLoading ? null : () => setState(() => selectedRole = title),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:waste_food_management/app/app_routes.dart';
import 'package:waste_food_management/core/constants/app_colors.dart';
import 'package:waste_food_management/features/auth/presentation/sections/show_aleart.dart';
import 'package:waste_food_management/features/auth/provider/generic_auth_provider.dart';
import 'package:waste_food_management/features/auth/presentation/screens/generic_information_form_screen.dart';
import '../sections/custom_title_select_profile.dart';
import '../sections/role_option.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});
  static const String routeName = '/selected_role';

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  String? selectedRole;
  bool isLoading = false;

  Future<void> onContinue() async {
    if (selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a role to continue")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final authProvider = Provider.of<GenericAuthProvider>(context, listen: false);

      // ডাটাবেসে রোল সেভ করা
      await authProvider.saveUserRole(selectedRole!.toLowerCase());

      if (!mounted) return;

      // ✅ সরাসরি AppRoutes এর হেল্পার ব্যবহার করে নেভিগেশন
      AppRoutes.pushAndRemoveUntil(
          context,
          GenericInformationFormScreen.routeName
      );

    } catch (e) {
      if (!mounted) return;
      ShowAlertMessage(
          context: context,
          title: 'Error',
          boldText: 'Update Failed',
          message: e.toString(),
          isSuccess: false
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: size.width * 0.06, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CustomTitleSelectProfile(
                title: "Choose Your Role",
                description: "Select one role to continue",
              ),
              const SizedBox(height: 40),
              _buildRoleItem("Donor", "Donate food to the needful"),
              const SizedBox(height: 16),
              _buildRoleItem("Receiver", "Receive food and deliver to the needful"),
              const SizedBox(height: 16),
              _buildRoleItem("Volunteer", "Help in delivery of food"),
              SizedBox(height: size.height * 0.1),
              ElevatedButton(
                onPressed: isLoading ? null : onContinue,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppColor.green,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isLoading
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white))
                    : const Text("Continue", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleItem(String title, String desc) {
    return RoleOption(
      title: title,
      description: desc,
      selected: selectedRole == title,
      onTap: isLoading ? null : () => setState(() => selectedRole = title),
    );
  }
}