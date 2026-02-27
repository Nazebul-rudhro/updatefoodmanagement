// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:waste_food_management/core/constants/app_colors.dart';
// import 'package:waste_food_management/features/auth/presentation/sections/show_aleart.dart';
// import 'package:waste_food_management/features/auth/provider/generic_auth_provider.dart';
// import 'package:waste_food_management/features/home/presentation/sections/base_screen.dart';
// import '../widgets/get_information_form.dart';
//
// class EasyInformationForm extends StatefulWidget {
//   const EasyInformationForm({super.key});
//
//   @override
//   State<EasyInformationForm> createState() => _EasyInformationFormState();
// }
//
// class _EasyInformationFormState extends State<EasyInformationForm> {
//   int selectedIndex = 0;
//   bool isLoading = false;
//   final _formKey = GlobalKey<FormState>();
//
//   final Map<String, TextEditingController> _controllers = {
//     'name': TextEditingController(),
//     'contact': TextEditingController(),
//     'phone': TextEditingController(),
//     'email': TextEditingController(),
//     'address': TextEditingController(),
//     'postCode': TextEditingController(),
//     'city': TextEditingController(),
//   };
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _controllers['email']!.text = context.read<GenericAuthProvider>().user?.email ?? '';
//     });
//   }
//
//   @override
//   void dispose() {
//     for (var c in _controllers.values) { c.dispose(); }
//     super.dispose();
//   }
//
//   List<Map<String, dynamic>> _getOptions(String role) {
//     if (role == 'receiver') {
//       return [{"title": "NGO", "icon": Icons.foundation}, {"title": "Orphanage", "icon": Icons.home_work}, {"title": "Individual", "icon": Icons.person}];
//     }
//     if (role == 'volunteer') {
//       return [{"title": "Bicycle", "icon": Icons.directions_bike}, {"title": "Motorbike", "icon": Icons.motorcycle}, {"title": "Mini Truck", "icon": Icons.local_shipping}];
//     }
//     return [{"title": "Restaurant", "icon": Icons.store}, {"title": "Bakery", "icon": Icons.cake}, {"title": "Individual", "icon": Icons.person}];
//   }
//
//   void _submit(GenericAuthProvider auth, List<Map<String, dynamic>> options) async {
//     if (!_formKey.currentState!.validate()) return;
//     setState(() => isLoading = true);
//
//     try {
//       String? token = await FirebaseMessaging.instance.getToken();
//
//       final profileData = {
//         "businessOrFullName": _controllers['name']!.text.trim(),
//         "phone": _controllers['phone']!.text.trim(),
//         "accountType": options[selectedIndex]["title"],
//         "contactPerson": _controllers['contact']!.text.trim(),
//         "address": _controllers['address']!.text.trim(),
//         "postCode": _controllers['postCode']!.text.trim(),
//         "city": _controllers['city']!.text.trim(),
//         "fcmToken": token ?? "",
//         "completed": true,
//       };
//
//       await auth.saveUserProfile(profileData);
//
//       if (!mounted) return;
//
//       String route = "/donor-home";
//       if (auth.selectedRole == 'receiver') route = "/receiver-home";
//       if (auth.selectedRole == 'volunteer') route = "/volunteer-home";
//
//       Navigator.pushNamedAndRemoveUntil(context, route, (r) => false);
//
//     } catch (e) {
//       if (!mounted) return;
//       setState(() => isLoading = false);
//       ShowAlertMessage(context: context, title: 'Error', message: 'Submission failed!', isSuccess: false, boldText: '');
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final auth = context.watch<GenericAuthProvider>();
//     final options = _getOptions(auth.selectedRole ?? 'donor');
//
//     // 🔹 Scaffold এর ভেতর Scaffold থাকায় সমস্যা হতে পারে, তাই শুধু কন্টেন্ট রিটার্ন করুন
//     return Stack(
//       children: [
//         SingleChildScrollView(
//           // কীবোর্ড ওপেন হলে যাতে স্ক্রল করা যায়
//           physics: const BouncingScrollPhysics(),
//           padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const SizedBox(height: 10),
//                 const Text("Complete Your Profile",
//                     style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
//                 const Text("Please fill in the details below",
//                     style: TextStyle(fontSize: 14, color: Colors.grey)),
//                 const SizedBox(height: 25),
//                 _buildTabs(options),
//                 const SizedBox(height: 30),
//                 GetInformationForm(
//                   consumerNameLabel: auth.selectedRole == 'volunteer' ? "Vehicle Details" : "Organization/Full Name",
//                   controllers: _controllers,
//                   onSubmit: () => _submit(auth, options),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         if (isLoading || auth.isLoading)
//           Container(
//             color: Colors.white.withOpacity(0.7),
//             child: const Center(child: CircularProgressIndicator(color: AppColor.green)),
//           ),
//       ],
//     );
//   }
//
//   Widget _buildTabs(List<Map<String, dynamic>> options) {
//     return Row(
//       children: List.generate(options.length, (i) => Expanded(
//         child: GestureDetector(
//           onTap: () => setState(() => selectedIndex = i),
//           child: AnimatedContainer(
//             duration: const Duration(milliseconds: 300),
//             margin: const EdgeInsets.symmetric(horizontal: 4),
//             padding: const EdgeInsets.symmetric(vertical: 12),
//             decoration: BoxDecoration(
//               color: selectedIndex == i ? AppColor.green : Colors.grey[100],
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: selectedIndex == i ? AppColor.green : Colors.grey[300]!),
//             ),
//             child: Column(children: [
//               Icon(options[i]["icon"], color: selectedIndex == i ? Colors.white : Colors.grey[600]),
//               const SizedBox(height: 5),
//               Text(options[i]["title"],
//                   style: TextStyle(color: selectedIndex == i ? Colors.white : Colors.black54, fontSize: 10, fontWeight: FontWeight.bold)),
//             ]),
//           ),
//         ),
//       )),
//     );
//   }
// }





import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:waste_food_management/app/app_routes.dart'; // AppRoutes ইম্পোর্ট করুন
import 'package:waste_food_management/core/constants/app_colors.dart';
import 'package:waste_food_management/features/auth/presentation/sections/show_aleart.dart';
import 'package:waste_food_management/features/auth/provider/generic_auth_provider.dart';
import 'package:waste_food_management/features/home/presentation/sections/base_screen.dart';
import '../widgets/get_information_form.dart';

// আপনার হোম স্ক্রিনগুলোর সঠিক রাউট নামগুলো এখানে নিশ্চিত করুন
import 'package:waste_food_management/features/home/presentation/screens/donor/presentation/screens/donor_screen.dart';
import 'package:waste_food_management/features/home/presentation/screens/receiver/presentation/screens/receiver_screen.dart';
import 'package:waste_food_management/features/home/presentation/screens/volunteer/presentation/screens/volunteer_screen.dart';

class EasyInformationForm extends StatefulWidget {
  const EasyInformationForm({super.key});

  @override
  State<EasyInformationForm> createState() => _EasyInformationFormState();
}

class _EasyInformationFormState extends State<EasyInformationForm> {
  int selectedIndex = 0;
  bool isLoading = false;
  final _formKey = GlobalKey<FormState>();

  final Map<String, TextEditingController> _controllers = {
    'name': TextEditingController(),
    'contact': TextEditingController(),
    'phone': TextEditingController(),
    'email': TextEditingController(),
    'address': TextEditingController(),
    'postCode': TextEditingController(),
    'city': TextEditingController(),
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controllers['email']!.text = context.read<GenericAuthProvider>().user?.email ?? '';
    });
  }

  @override
  void dispose() {
    for (var c in _controllers.values) { c.dispose(); }
    super.dispose();
  }

  List<Map<String, dynamic>> _getOptions(String role) {
    if (role == 'receiver') {
      return [{"title": "NGO", "icon": Icons.foundation}, {"title": "Orphanage", "icon": Icons.home_work}, {"title": "Individual", "icon": Icons.person}];
    }
    if (role == 'volunteer') {
      return [{"title": "Bicycle", "icon": Icons.directions_bike}, {"title": "Motorbike", "icon": Icons.motorcycle}, {"title": "Mini Truck", "icon": Icons.local_shipping}];
    }
    return [{"title": "Restaurant", "icon": Icons.store}, {"title": "Bakery", "icon": Icons.cake}, {"title": "Individual", "icon": Icons.person}];
  }

  // 🔹 ফিক্সড সাবমিট মেথড
  void _submit(GenericAuthProvider auth, List<Map<String, dynamic>> options) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isLoading = true);

    try {
      String? token = await FirebaseMessaging.instance.getToken();

      final profileData = {
        "businessOrFullName": _controllers['name']!.text.trim(),
        "phone": _controllers['phone']!.text.trim(),
        "accountType": options[selectedIndex]["title"],
        "contactPerson": _controllers['contact']!.text.trim(),
        "address": _controllers['address']!.text.trim(),
        "postCode": _controllers['postCode']!.text.trim(),
        "city": _controllers['city']!.text.trim(),
        "fcmToken": token ?? "",
        "completed": true,
      };

      // ১. প্রোফাইল সেভ করা
      await auth.saveUserProfile(profileData);

      // ২. ডাটা সেভ হওয়ার পর লোকাল ডাটা রিফ্রেশ করা নিশ্চিত করুন
      await auth.fetchUserData();

      if (!mounted) return;

      // ৩. সঠিক রাউট নির্ধারণ (স্ট্যাটিক স্ট্রিং এর বদলে ক্লাসের routeName ব্যবহার করুন)
      String targetRoute = DonorScreen.routeName; // ডিফল্ট

      final currentRole = auth.selectedRole?.toLowerCase();

      if (currentRole == 'receiver') {
        targetRoute = ReceiverScreen.routeName;
      } else if (currentRole == 'volunteer') {
        targetRoute = VolunteerScreen.routeName;
      }

      // ৪. নেভিগেশন (AppRoutes ব্যবহার করে)
      AppRoutes.pushAndRemoveUntil(context, targetRoute);

    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ShowAlertMessage(context: context, title: 'Error', message: 'Submission failed!', isSuccess: false, boldText: '');
    }
  }

  @override
  Widget build(BuildContext context) {
    // watch ব্যবহার করলে ডাটা চেঞ্জ হলে পুরো উইজেট রি-বিল্ড হবে
    final auth = context.watch<GenericAuthProvider>();
    final options = _getOptions(auth.selectedRole ?? 'donor');

    return Stack(
      children: [
        SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                const Text("Complete Your Profile",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const Text("Please fill in the details below",
                    style: TextStyle(fontSize: 14, color: Colors.grey)),
                const SizedBox(height: 25),
                _buildTabs(options),
                const SizedBox(height: 30),
                GetInformationForm(
                  consumerNameLabel: auth.selectedRole == 'volunteer' ? "Vehicle Details" : "Organization/Full Name",
                  controllers: _controllers,
                  onSubmit: () => _submit(auth, options),
                ),
              ],
            ),
          ),
        ),
        if (isLoading)
          Container(
            color: Colors.white.withOpacity(0.7),
            child: const Center(child: CircularProgressIndicator(color: AppColor.green)),
          ),
      ],
    );
  }

  Widget _buildTabs(List<Map<String, dynamic>> options) {
    return Row(
      children: List.generate(options.length, (i) => Expanded(
        child: GestureDetector(
          onTap: () => setState(() => selectedIndex = i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: selectedIndex == i ? AppColor.green : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: selectedIndex == i ? AppColor.green : Colors.grey[300]!),
            ),
            child: Column(children: [
              Icon(options[i]["icon"], color: selectedIndex == i ? Colors.white : Colors.grey[600]),
              const SizedBox(height: 5),
              Text(options[i]["title"],
                  style: TextStyle(color: selectedIndex == i ? Colors.white : Colors.black54, fontSize: 10, fontWeight: FontWeight.bold)),
            ]),
          ),
        ),
      )),
    );
  }
}